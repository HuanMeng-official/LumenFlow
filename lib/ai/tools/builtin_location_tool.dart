import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../../services/device_location_service.dart';
import '../../services/version_service.dart';
import '../contracts/ai_error.dart';
import '../contracts/ai_tool.dart';
import '../contracts/ai_tool_executor.dart';
import '../contracts/cancellation_token.dart';
import '../transport/http_stream_utils.dart';

class _CachedLocationEntry {
  const _CachedLocationEntry({
    required this.payload,
    required this.fetchedAt,
  });

  final Map<String, Object?> payload;
  final DateTime fetchedAt;
}

/// 内置位置与地理编码工具（`builtin__location`）。
///
/// 支持三种动作：
/// 1. `current`：优先调用操作系统原生定位权限（自动触发系统授权框），若权限被拒或设备
///    不支持则回退到**强制直连（绕过 HTTP/HTTPS 系统代理）**的 IP 粗定位；
/// 2. `geocode`：地名 → 经纬度（Open-Meteo Geocoding 为主，OSM Nominatim 兜底）；
/// 3. `reverse`：经纬度 → 城市/地区名（OSM Nominatim 逆地理编码）。
class BuiltInLocationTool implements CancellableToolExecutor {
  BuiltInLocationTool({
    this.enabled = true,
    this.client,
    this.directIpClient,
    DeviceLocationService? deviceLocationService,
    this.timeout = const Duration(seconds: 12),
    this.currentLocationCacheTtl = const Duration(minutes: 5),
    this.geocodeCacheTtl = const Duration(hours: 24),
    DateTime Function()? clock,
  }) : _deviceLocationService =
           deviceLocationService ?? DeviceLocationService.instance,
       _clock = clock ?? DateTime.now;

  static const String toolName = 'builtin__location';
  static const int _maxResponseBytes = 512 * 1024;

  static String get userAgent =>
      'LumenFlow/${VersionService.currentAppVersion} '
      '(https://github.com/HuanMeng-official/LumenFlow)';

  static _CachedLocationEntry? _currentCache;
  static final Map<String, _CachedLocationEntry> _geocodeCache =
      <String, _CachedLocationEntry>{};
  static final Map<String, _CachedLocationEntry> _reverseCache =
      <String, _CachedLocationEntry>{};

  @visibleForTesting
  static void clearSharedCaches() {
    _currentCache = null;
    _geocodeCache.clear();
    _reverseCache.clear();
  }

  final bool enabled;
  final http.Client? client;
  final http.Client? directIpClient;
  final DeviceLocationService _deviceLocationService;
  final Duration timeout;
  final Duration currentLocationCacheTtl;
  final Duration geocodeCacheTtl;
  final DateTime Function() _clock;

  static const AIToolDefinition definition = AIToolDefinition(
    name: toolName,
    description:
        'Get the user\'s current location (latitude/longitude and city) via OS '
        'location permission with direct (no-proxy) IP fallback, geocode a '
        'place name to coordinates, or reverse-geocode coordinates to a place '
        'name. Useful before querying weather, local timezones, or nearby info.',
    inputSchema: <String, dynamic>{
      'type': 'object',
      'properties': <String, dynamic>{
        'action': <String, dynamic>{
          'type': 'string',
          'enum': <String>['current', 'geocode', 'reverse'],
          'description':
              'Operation to perform: "current" for device/user location, '
              '"geocode" for place name -> coordinates, "reverse" for '
              'coordinates -> place name. Defaults automatically based on '
              'provided parameters.',
        },
        'query': <String, dynamic>{
          'type': 'string',
          'description':
              'Place name to geocode (city, district, or landmark in any '
              'language), required when action is "geocode".',
        },
        'latitude': <String, dynamic>{
          'type': 'number',
          'description':
              'Latitude in decimal degrees (-90 to 90), required when action '
              'is "reverse".',
        },
        'longitude': <String, dynamic>{
          'type': 'number',
          'description':
              'Longitude in decimal degrees (-180 to 180), required when action '
              'is "reverse".',
        },
        'language': <String, dynamic>{
          'type': 'string',
          'description':
              'Optional preferred language code for place names (e.g. "zh", '
              '"en", "ja").',
        },
        'limit': <String, dynamic>{
          'type': 'integer',
          'description':
              'Optional maximum number of geocode candidates (1-5, default 3).',
        },
      },
      'additionalProperties': false,
    },
  );

  @override
  List<AIToolDefinition> get tools => enabled ? const [definition] : const [];

  @override
  Future<AIToolResult> execute(AIToolCall call) {
    return executeCancellable(call);
  }

  @override
  Future<AIToolResult> executeCancellable(
    AIToolCall call, {
    CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();
    if (!enabled || call.name != toolName) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: 'Unsupported tool: ${call.name}',
        isError: true,
      );
    }

    final args = call.arguments;
    final rawAction = _stringArg(args, 'action')?.toLowerCase();
    final query = _stringArg(args, 'query');
    final lat = _doubleArg(args, 'latitude');
    final lon = _doubleArg(args, 'longitude');
    final language = _resolveLanguage(
      _stringArg(args, 'language'),
      query,
    );
    final limit = (_intArg(args, 'limit') ?? 3).clamp(1, 5);

    final action =
        rawAction ??
        (query != null && query.isNotEmpty
            ? 'geocode'
            : (lat != null && lon != null ? 'reverse' : 'current'));

    try {
      final Map<String, Object?> payload;
      switch (action) {
        case 'current':
          payload = await _handleCurrentLocation(
            language: language,
            cancellationToken: cancellationToken,
          );
        case 'geocode':
          if (query == null || query.isEmpty) {
            return AIToolResult(
              toolCallId: call.id,
              name: call.name,
              content: jsonEncode(const <String, Object?>{
                'error': 'Missing required parameter: query',
              }),
              isError: true,
            );
          }
          payload = await _handleGeocode(
            query: query,
            language: language,
            limit: limit,
            cancellationToken: cancellationToken,
          );
        case 'reverse':
          if (lat == null || lon == null || !_isValidCoords(lat, lon)) {
            return AIToolResult(
              toolCallId: call.id,
              name: call.name,
              content: jsonEncode(const <String, Object?>{
                'error':
                    'Invalid or missing coordinates: latitude (-90..90) and longitude (-180..180) are required',
              }),
              isError: true,
            );
          }
          payload = await _handleReverseGeocode(
            latitude: lat,
            longitude: lon,
            language: language,
            cancellationToken: cancellationToken,
          );
        default:
          return AIToolResult(
            toolCallId: call.id,
            name: call.name,
            content: jsonEncode(<String, Object?>{
              'error': 'Unsupported action: $action',
            }),
            isError: true,
          );
      }

      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: jsonEncode(payload),
      );
    } on AIError catch (e) {
      if (e.type == AIErrorType.cancelled) rethrow;
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: jsonEncode(<String, Object?>{'error': e.message}),
        isError: true,
      );
    } catch (e) {
      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: jsonEncode(<String, Object?>{'error': e.toString()}),
        isError: true,
      );
    }
  }

  Future<Map<String, Object?>> _handleCurrentLocation({
    required String language,
    required CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();

    final now = _clock();
    final cached = _currentCache;
    if (cached != null &&
        now.difference(cached.fetchedAt) < currentLocationCacheTtl) {
      return <String, Object?>{
        ...cached.payload,
        'cached': true,
      };
    }

    // 1. 优先调用操作系统原生定位权限（触发系统授权框）
    final osResult = await raceWithCancellation(
      _deviceLocationService.getCurrentPosition(
        timeout: const Duration(seconds: 10),
      ),
      cancellationToken,
    );
    cancellationToken?.throwIfCancelled();

    if (osResult.isOk &&
        _isValidCoords(osResult.latitude!, osResult.longitude!)) {
      final roundedLat = _roundCoord(osResult.latitude!);
      final roundedLon = _roundCoord(osResult.longitude!);

      Map<String, Object?>? placeInfo;
      try {
        placeInfo = await _handleReverseGeocode(
          latitude: roundedLat,
          longitude: roundedLon,
          language: language,
          cancellationToken: cancellationToken,
        );
      } on AIError catch (e) {
        if (e.type == AIErrorType.cancelled) rethrow;
      } catch (_) {
        // 逆地理编码失败不影响返回精确经纬度
      }

      final payload = <String, Object?>{
        'action': 'current',
        'source': 'device_os',
        'provider': ?osResult.provider,
        'latitude': roundedLat,
        'longitude': roundedLon,
        if (osResult.accuracyMeters != null)
          'accuracy_meters': _roundMetric(osResult.accuracyMeters!),
        if (placeInfo != null) ...<String, Object?>{
          'city': ?placeInfo['city'],
          'region': ?placeInfo['region'],
          'country': ?placeInfo['country'],
          'country_code': ?placeInfo['country_code'],
          'display_name': ?placeInfo['display_name'],
        },
        'cached': false,
      };
      _currentCache = _CachedLocationEntry(payload: payload, fetchedAt: _clock());
      return payload;
    }

    // 2. 系统定位被拒绝或设备不可用时，回退至强制直连（绕过 HTTP/HTTPS 代理）的 IP 定位
    final ipResult = await _lookupDirectIpLocation(
      cancellationToken: cancellationToken,
    );
    if (ipResult != null) {
      final osReason = osResult.reason;
      final payload = <String, Object?>{
        'action': 'current',
        'source': 'ip_direct',
        'proxy_bypassed': true,
        'os_location_status': osResult.status.name,
        if (osReason != null && osReason.isNotEmpty)
          'os_location_reason': osReason,
        ...ipResult,
        'note':
            'Estimated via direct (no-proxy) IP geolocation because OS '
            'location was unavailable (${osResult.status.name}). System-wide '
            'TUN/VPN routing may still affect IP accuracy.',
        'cached': false,
      };
      // 不缓存 IP 回退结果，确保用户刚授予系统定位权限或开启 GPS 后重试立刻重新尝试系统定位。
      return payload;
    }

    throw AIError(
      type: AIErrorType.network,
      message:
          'Unable to determine current location: OS location failed '
          '(${osResult.status.name}) and direct IP geolocation fallback failed.',
    );
  }

  /// 创建强制 `DIRECT`（绕过 `SystemProxyService` / `HttpOverrides` 系统代理）的直连 HTTP 客户端。
  http.Client _createDirectNoProxyClient() {
    final raw = HttpClient();
    raw.findProxy = (_) => 'DIRECT';
    raw.connectionTimeout = timeout;
    return IOClient(raw);
  }

  Future<Map<String, Object?>?> _lookupDirectIpLocation({
    required CancellationToken? cancellationToken,
  }) async {
    final effectiveDirectClient = directIpClient ?? _createDirectNoProxyClient();
    final ownsClient = directIpClient == null;

    final providers = <({
      String name,
      Uri uri,
      Map<String, Object?>? Function(Map<String, dynamic> json) parser,
    })>[
      (
        name: 'geojs',
        uri: Uri.parse('https://get.geojs.io/v1/ip/geo.json'),
        parser: _parseGeoJsResponse,
      ),
      (
        name: 'ipwho.is',
        uri: Uri.parse('https://ipwho.is/'),
        parser: _parseIpWhoIsResponse,
      ),
      (
        name: 'ipinfo',
        uri: Uri.parse('https://ipinfo.io/json'),
        parser: _parseIpInfoResponse,
      ),
    ];

    try {
      for (final provider in providers) {
        cancellationToken?.throwIfCancelled();
        try {
          final jsonMap = await _getJsonObject(
            httpClient: effectiveDirectClient,
            uri: provider.uri,
            cancellationToken: cancellationToken,
          );
          final parsed = provider.parser(jsonMap);
          if (parsed != null) {
            return <String, Object?>{
              'provider': provider.name,
              ...parsed,
            };
          }
        } on AIError catch (e) {
          if (e.type == AIErrorType.cancelled) rethrow;
        } catch (_) {
          // 尝试下一个直连 IP 定位源
        }
      }
      return null;
    } finally {
      if (ownsClient) {
        effectiveDirectClient.close();
      }
    }
  }

  static Map<String, Object?>? _parseGeoJsResponse(Map<String, dynamic> json) {
    final lat = _parseLooseDouble(json['latitude']);
    final lon = _parseLooseDouble(json['longitude']);
    if (lat == null || lon == null || !_isValidCoords(lat, lon)) return null;
    final city = _nonEmptyString(json['city']);
    final region = _nonEmptyString(json['region']);
    final country = _nonEmptyString(json['country']);
    final countryCode = _nonEmptyString(json['country_code'])?.toUpperCase();
    final timezone = _nonEmptyString(json['timezone']);
    final displayName = _joinPlaceParts([city, region, country]);
    return <String, Object?>{
      'latitude': _roundCoord(lat),
      'longitude': _roundCoord(lon),
      'city': ?city,
      'region': ?region,
      'country': ?country,
      'country_code': ?countryCode,
      'timezone': ?timezone,
      'display_name': ?displayName,
    };
  }

  static Map<String, Object?>? _parseIpWhoIsResponse(
    Map<String, dynamic> json,
  ) {
    if (json['success'] == false) return null;
    final lat = _parseLooseDouble(json['latitude']);
    final lon = _parseLooseDouble(json['longitude']);
    if (lat == null || lon == null || !_isValidCoords(lat, lon)) return null;
    final city = _nonEmptyString(json['city']);
    final region = _nonEmptyString(json['region']);
    final country = _nonEmptyString(json['country']);
    final countryCode = _nonEmptyString(json['country_code'])?.toUpperCase();
    String? timezone;
    final tzObj = json['timezone'];
    if (tzObj is Map) {
      timezone = _nonEmptyString(tzObj['id']);
    }
    final displayName = _joinPlaceParts([city, region, country]);
    return <String, Object?>{
      'latitude': _roundCoord(lat),
      'longitude': _roundCoord(lon),
      'city': ?city,
      'region': ?region,
      'country': ?country,
      'country_code': ?countryCode,
      'timezone': ?timezone,
      'display_name': ?displayName,
    };
  }

  static Map<String, Object?>? _parseIpInfoResponse(Map<String, dynamic> json) {
    final loc = _nonEmptyString(json['loc']);
    if (loc == null) return null;
    final parts = loc.split(',');
    if (parts.length != 2) return null;
    final lat = double.tryParse(parts[0].trim());
    final lon = double.tryParse(parts[1].trim());
    if (lat == null || lon == null || !_isValidCoords(lat, lon)) return null;
    final city = _nonEmptyString(json['city']);
    final region = _nonEmptyString(json['region']);
    final countryCode = _nonEmptyString(json['country'])?.toUpperCase();
    final timezone = _nonEmptyString(json['timezone']);
    final displayName = _joinPlaceParts([city, region, countryCode]);
    return <String, Object?>{
      'latitude': _roundCoord(lat),
      'longitude': _roundCoord(lon),
      'city': ?city,
      'region': ?region,
      'country_code': ?countryCode,
      'timezone': ?timezone,
      'display_name': ?displayName,
    };
  }

  Future<Map<String, Object?>> _handleGeocode({
    required String query,
    required String language,
    required int limit,
    required CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();

    final cacheKey = '${query.trim().toLowerCase()}|$language|$limit';
    final cached = _geocodeCache[cacheKey];
    if (cached != null &&
        _clock().difference(cached.fetchedAt) < geocodeCacheTtl) {
      return <String, Object?>{
        ...cached.payload,
        'cached': true,
      };
    }

    final effectiveClient = client ?? http.Client();
    final ownsClient = client == null;
    try {
      // 1. Open-Meteo Geocoding API（免 Key、速度快、多语种支持好）
      List<Map<String, Object?>> results = const [];
      String provider = 'open_meteo_geocoding';
      try {
        final uri = Uri.https(
          'geocoding-api.open-meteo.com',
          '/v1/search',
          <String, String>{
            'name': query,
            'count': '$limit',
            'language': language,
            'format': 'json',
          },
        );
        final jsonMap = await _getJsonObject(
          httpClient: effectiveClient,
          uri: uri,
          cancellationToken: cancellationToken,
        );
        final rawResults = jsonMap['results'];
        if (rawResults is List) {
          results = rawResults
              .whereType<Map<dynamic, dynamic>>()
              .map(_parseOpenMeteoGeocodeItem)
              .whereType<Map<String, Object?>>()
              .toList(growable: false);
        }
      } on AIError catch (e) {
        if (e.type == AIErrorType.cancelled) rethrow;
      } catch (_) {
        // 回退至 OSM Nominatim
      }

      // 2. OSM Nominatim 兜底（覆盖更细颗粒度地标/街道/区县）
      if (results.isEmpty) {
        provider = 'osm_nominatim';
        final uri = Uri.https(
          'nominatim.openstreetmap.org',
          '/search',
          <String, String>{
            'q': query,
            'format': 'jsonv2',
            'addressdetails': '1',
            'limit': '$limit',
            'accept-language': language,
          },
        );
        final decoded = await _getJsonAny(
          httpClient: effectiveClient,
          uri: uri,
          cancellationToken: cancellationToken,
        );
        if (decoded is List) {
          results = decoded
              .whereType<Map<dynamic, dynamic>>()
              .map(_parseNominatimItem)
              .whereType<Map<String, Object?>>()
              .toList(growable: false);
        }
      }

      if (results.isEmpty) {
        throw AIError(
          type: AIErrorType.invalidResponse,
          message: 'No location found matching "$query".',
        );
      }

      final payload = <String, Object?>{
        'action': 'geocode',
        'query': query,
        'provider': provider,
        'primary': results.first,
        'results': results,
        'cached': false,
      };
      _geocodeCache[cacheKey] = _CachedLocationEntry(
        payload: payload,
        fetchedAt: _clock(),
      );
      return payload;
    } finally {
      if (ownsClient) {
        effectiveClient.close();
      }
    }
  }

  Future<Map<String, Object?>> _handleReverseGeocode({
    required double latitude,
    required double longitude,
    required String language,
    required CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();

    final roundedLat = _roundCoord(latitude);
    final roundedLon = _roundCoord(longitude);
    final cacheKey = '$roundedLat,$roundedLon|$language';
    final cached = _reverseCache[cacheKey];
    if (cached != null &&
        _clock().difference(cached.fetchedAt) < geocodeCacheTtl) {
      return <String, Object?>{
        ...cached.payload,
        'cached': true,
      };
    }

    final effectiveClient = client ?? http.Client();
    final ownsClient = client == null;
    try {
      // 逆地理编码三源自动回退：BigDataCloud（CDN 免 Key）→ OSM Nominatim → Photon (Komoot)
      final providers = <({
        String name,
        Uri uri,
        Map<String, Object?>? Function(Object? decoded) parser,
      })>[
        (
          name: 'bigdatacloud',
          uri: Uri.https(
            'api.bigdatacloud.net',
            '/data/reverse-geocode-client',
            <String, String>{
              'latitude': roundedLat.toString(),
              'longitude': roundedLon.toString(),
              'localityLanguage': language,
            },
          ),
          parser: (decoded) =>
              decoded is Map ? _parseBigDataCloudItem(decoded) : null,
        ),
        (
          name: 'osm_nominatim',
          uri: Uri.https(
            'nominatim.openstreetmap.org',
            '/reverse',
            <String, String>{
              'lat': roundedLat.toString(),
              'lon': roundedLon.toString(),
              'format': 'jsonv2',
              'addressdetails': '1',
              'accept-language': language,
            },
          ),
          parser: (decoded) =>
              decoded is Map ? _parseNominatimItem(decoded) : null,
        ),
        (
          name: 'photon_komoot',
          uri: Uri.https(
            'photon.komoot.io',
            '/reverse',
            <String, String>{
              'lat': roundedLat.toString(),
              'lon': roundedLon.toString(),
            },
          ),
          parser: (decoded) =>
              decoded is Map ? _parsePhotonReverseItem(decoded) : null,
        ),
      ];

      final errors = <String>[];
      for (final provider in providers) {
        cancellationToken?.throwIfCancelled();
        try {
          final decoded = await _getJsonAny(
            httpClient: effectiveClient,
            uri: provider.uri,
            cancellationToken: cancellationToken,
          );
          final parsed = provider.parser(decoded);
          if (parsed != null) {
            final payload = <String, Object?>{
              'action': 'reverse',
              'provider': provider.name,
              ...parsed,
              'latitude': roundedLat,
              'longitude': roundedLon,
              'cached': false,
            };
            _reverseCache[cacheKey] = _CachedLocationEntry(
              payload: payload,
              fetchedAt: _clock(),
            );
            return payload;
          }
          errors.add('${provider.name}: empty result');
        } on AIError catch (e) {
          if (e.type == AIErrorType.cancelled) rethrow;
          errors.add('${provider.name}: ${e.message}');
        } catch (e) {
          errors.add('${provider.name}: $e');
        }
      }

      throw AIError(
        type: AIErrorType.network,
        message:
            'Reverse geocoding failed across all providers (${errors.join('; ')})',
      );
    } finally {
      if (ownsClient) {
        effectiveClient.close();
      }
    }
  }

  static Map<String, Object?>? _parseOpenMeteoGeocodeItem(
    Map<dynamic, dynamic> raw,
  ) {
    final lat = _parseLooseDouble(raw['latitude']);
    final lon = _parseLooseDouble(raw['longitude']);
    if (lat == null || lon == null || !_isValidCoords(lat, lon)) return null;
    final name = _nonEmptyString(raw['name']);
    final region = _nonEmptyString(raw['admin1']);
    final country = _nonEmptyString(raw['country']);
    final countryCode = _nonEmptyString(raw['country_code'])?.toUpperCase();
    final timezone = _nonEmptyString(raw['timezone']);
    final elevation = _parseLooseDouble(raw['elevation']);
    final displayName = _joinPlaceParts([name, region, country]);
    return <String, Object?>{
      'name': ?name,
      'city': ?name,
      'region': ?region,
      'country': ?country,
      'country_code': ?countryCode,
      'timezone': ?timezone,
      'latitude': _roundCoord(lat),
      'longitude': _roundCoord(lon),
      if (elevation != null) 'elevation_meters': elevation.round(),
      'display_name': ?displayName,
    };
  }

  static Map<String, Object?>? _parseNominatimItem(Map<dynamic, dynamic> raw) {
    final lat = _parseLooseDouble(raw['lat']);
    final lon = _parseLooseDouble(raw['lon']);
    if (lat == null || lon == null || !_isValidCoords(lat, lon)) return null;

    final address = raw['address'];
    String? city;
    String? region;
    String? country;
    String? countryCode;
    if (address is Map) {
      city =
          _nonEmptyString(address['city']) ??
          _nonEmptyString(address['town']) ??
          _nonEmptyString(address['municipality']) ??
          _nonEmptyString(address['county']) ??
          _nonEmptyString(address['district']) ??
          _nonEmptyString(address['village']);
      region =
          _nonEmptyString(address['state']) ??
          _nonEmptyString(address['province']) ??
          _nonEmptyString(address['region']);
      country = _nonEmptyString(address['country']);
      countryCode = _nonEmptyString(address['country_code'])?.toUpperCase();
    }

    final displayName =
        _nonEmptyString(raw['display_name']) ??
        _joinPlaceParts([city, region, country]);
    final name = _nonEmptyString(raw['name']) ?? city ?? displayName;

    return <String, Object?>{
      'name': ?name,
      'city': ?city,
      'region': ?region,
      'country': ?country,
      'country_code': ?countryCode,
      'latitude': _roundCoord(lat),
      'longitude': _roundCoord(lon),
      'display_name': ?displayName,
    };
  }

  static Map<String, Object?>? _parseBigDataCloudItem(
    Map<dynamic, dynamic> raw,
  ) {
    final city = _nonEmptyString(raw['city']) ?? _nonEmptyString(raw['locality']);
    final district = _nonEmptyString(raw['locality']);
    final region = _nonEmptyString(raw['principalSubdivision']);
    final country = _nonEmptyString(raw['countryName']);
    final countryCode = _nonEmptyString(raw['countryCode'])?.toUpperCase();
    if (city == null && region == null && country == null) {
      return null;
    }
    final displayName = _joinPlaceParts([
      if (district != null && district != city) district,
      city,
      region,
      country,
    ]);
    final name = city ?? region ?? country;
    return <String, Object?>{
      'name': ?name,
      'city': ?city,
      if (district != null && district != city) 'district': district,
      'region': ?region,
      'country': ?country,
      'country_code': ?countryCode,
      'display_name': ?displayName,
    };
  }

  static Map<String, Object?>? _parsePhotonReverseItem(
    Map<dynamic, dynamic> raw,
  ) {
    final features = raw['features'];
    if (features is! List || features.isEmpty) return null;
    final first = features.first;
    if (first is! Map) return null;
    final props = first['properties'];
    if (props is! Map) return null;

    final city =
        _nonEmptyString(props['city']) ??
        _nonEmptyString(props['county']) ??
        _nonEmptyString(props['locality']);
    final district = _nonEmptyString(props['district']);
    final region = _nonEmptyString(props['state']);
    final country = _nonEmptyString(props['country']);
    final countryCode = _nonEmptyString(props['countrycode'])?.toUpperCase();
    final name = _nonEmptyString(props['name']) ?? city ?? region ?? country;
    if (city == null && region == null && country == null && name == null) {
      return null;
    }
    final displayName = _joinPlaceParts([district, city, region, country]);
    return <String, Object?>{
      'name': ?name,
      'city': ?city,
      'district': ?district,
      'region': ?region,
      'country': ?country,
      'country_code': ?countryCode,
      'display_name': ?displayName,
    };
  }

  Future<Map<String, dynamic>> _getJsonObject({
    required http.Client httpClient,
    required Uri uri,
    required CancellationToken? cancellationToken,
  }) async {
    final decoded = await _getJsonAny(
      httpClient: httpClient,
      uri: uri,
      cancellationToken: cancellationToken,
    );
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
    throw FormatException('Expected JSON object from ${uri.host}');
  }

  Future<Object?> _getJsonAny({
    required http.Client httpClient,
    required Uri uri,
    required CancellationToken? cancellationToken,
  }) async {
    final request = http.Request('GET', uri)
      ..followRedirects = false
      ..headers['Accept'] = 'application/json'
      ..headers['User-Agent'] = userAgent;

    final response = await raceWithCancellation(
      httpClient.send(request).timeout(timeout),
      cancellationToken,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      drainAndIgnore(response.stream);
      throw HttpException(
        'HTTP ${response.statusCode} from ${uri.host}',
        uri: uri,
      );
    }
    final body = await readBoundedUtf8Stream(
      response.stream,
      timeout: timeout,
      token: cancellationToken,
      maxBytes: _maxResponseBytes,
    );
    return jsonDecode(body);
  }

  static bool _isValidCoords(double lat, double lon) =>
      lat.isFinite &&
      lon.isFinite &&
      lat >= -90.0 &&
      lat <= 90.0 &&
      lon >= -180.0 &&
      lon <= 180.0;

  /// 按 MET Norway 推荐截断至 4 位小数（约 11 米精度，既精准又利于缓存命中）。
  static double _roundCoord(double value) => (value * 10000).round() / 10000.0;

  static double _roundMetric(double value) => (value * 10).round() / 10.0;

  static String? _stringArg(Map<String, dynamic> args, String key) {
    final value = args[key];
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }
    return null;
  }

  static double? _doubleArg(Map<String, dynamic> args, String key) =>
      _parseLooseDouble(args[key]);

  static int? _intArg(Map<String, dynamic> args, String key) {
    final value = args[key];
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  static double? _parseLooseDouble(Object? value) {
    if (value is num) {
      final d = value.toDouble();
      return d.isFinite ? d : null;
    }
    if (value is String) {
      final parsed = double.tryParse(value.trim());
      return (parsed != null && parsed.isFinite) ? parsed : null;
    }
    return null;
  }

  static String? _nonEmptyString(Object? value) {
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }
    return null;
  }

  static String _resolveLanguage(String? explicit, String? query) {
    if (explicit != null && explicit.isNotEmpty) {
      final code = explicit.split(RegExp(r'[-_]')).first.toLowerCase();
      if (RegExp(r'^[a-z]{2,3}$').hasMatch(code)) {
        return code;
      }
    }
    if (query != null && query.isNotEmpty) {
      for (final rune in query.runes) {
        if ((rune >= 0x3040 && rune <= 0x30FF) ||
            (rune >= 0x31F0 && rune <= 0x31FF)) {
          return 'ja';
        }
        if (rune >= 0xAC00 && rune <= 0xD7AF) {
          return 'ko';
        }
        if (rune >= 0x4E00 && rune <= 0x9FFF) {
          return 'zh';
        }
      }
    }
    final sysLocale = Platform.localeName.split(RegExp(r'[-_]')).first.toLowerCase();
    if (RegExp(r'^[a-z]{2,3}$').hasMatch(sysLocale)) {
      return sysLocale == 'lzh' ? 'zh' : sysLocale;
    }
    return 'en';
  }

  static String? _joinPlaceParts(List<String?> parts) {
    final unique = <String>[];
    for (final part in parts) {
      if (part == null || part.isEmpty) continue;
      if (!unique.contains(part)) {
        unique.add(part);
      }
    }
    return unique.isEmpty ? null : unique.join(', ');
  }

  /// 计算两点间大圆距离（km），供后续工具或测试按需复用。
  static double haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _toRad(double deg) => deg * math.pi / 180.0;
}
