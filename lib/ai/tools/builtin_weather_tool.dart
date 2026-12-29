import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../../services/version_service.dart';
import '../contracts/ai_error.dart';
import '../contracts/ai_tool.dart';
import '../contracts/ai_tool_executor.dart';
import '../contracts/cancellation_token.dart';
import '../transport/http_stream_utils.dart';
import 'builtin_location_tool.dart';
import 'extra_root_ca_certs.dart';

class _CachedForecastEntry {
  const _CachedForecastEntry({
    required this.rawJson,
    required this.fetchedAt,
    required this.expiresAt,
    this.lastModified,
  });

  final Map<String, dynamic> rawJson;
  final DateTime fetchedAt;
  final DateTime expiresAt;
  final String? lastModified;
}

/// 基于 MET Norway（挪威气象研究所 `locationforecast/2.0/compact`）的内置天气工具。
///
/// 严格遵守 MET Norway API Terms of Service：
/// 1. 携带唯一可识别且包含仓库地址的 `User-Agent`；
/// 2. 请求经纬度截断至最多 4 位小数；
/// 3. 完整遵守响应头 `Expires` 缓存与 `Last-Modified` / `If-Modified-Since`（304 复用）；
/// 4. 结果标明数据来源 `MET Norway (api.met.no)` 及 `CC BY 4.0` 许可。
///
/// 地点解析自动联动 [BuiltInLocationTool]：
/// - 传 `latitude` + `longitude`：直接查询；
/// - 传 `location`（任意语言城市/地名）：内部先地理编码再查天气，一轮工具调用完成；
/// - 均未传：内部自动获取当前设备位置（系统权限优先，失败回退直连 IP）再查天气。
class BuiltInWeatherTool implements CancellableToolExecutor {
  BuiltInWeatherTool({
    this.enabled = true,
    this.client,
    BuiltInLocationTool? locationTool,
    this.timeout = const Duration(seconds: 12),
    DateTime Function()? clock,
  }) : _locationTool =
           locationTool ??
           BuiltInLocationTool(client: client, clock: clock),
       _clock = clock ?? DateTime.now;

  static const String toolName = 'builtin__weather';
  static const int _maxResponseBytes = 2 * 1024 * 1024;
  static const Duration _defaultCacheTtl = Duration(minutes: 30);
  static const Duration _minCacheTtl = Duration(minutes: 5);
  static const Duration _maxCacheTtl = Duration(hours: 6);

  static String get userAgent =>
      'LumenFlow/${VersionService.currentAppVersion} '
      '(https://github.com/HuanMeng-official/LumenFlow)';

  static final Map<String, _CachedForecastEntry> _forecastCache =
      <String, _CachedForecastEntry>{};

  @visibleForTesting
  static void clearSharedCache() => _forecastCache.clear();

  final bool enabled;
  final http.Client? client;
  final BuiltInLocationTool _locationTool;
  final Duration timeout;
  final DateTime Function() _clock;

  static const AIToolDefinition definition = AIToolDefinition(
    name: toolName,
    description:
        'Get current weather conditions and up to 9-day forecasts worldwide '
        'from MET Norway (api.met.no). Accepts a place/city name via '
        '"location" (automatically geocoded), explicit "latitude"/"longitude", '
        'or no location parameters to check weather at the user\'s current '
        'location. Set "include_hourly": true when the user asks about '
        'hour-by-hour weather or rain timing today.',
    inputSchema: <String, dynamic>{
      'type': 'object',
      'properties': <String, dynamic>{
        'location': <String, dynamic>{
          'type': 'string',
          'description':
              'City, district, or place name in any language (e.g. "杭州", '
              '"Tokyo", "London"). Optional if latitude/longitude are given '
              'or when querying the user\'s current location.',
        },
        'latitude': <String, dynamic>{
          'type': 'number',
          'description': 'Latitude in decimal degrees (-90 to 90).',
        },
        'longitude': <String, dynamic>{
          'type': 'number',
          'description': 'Longitude in decimal degrees (-180 to 180).',
        },
        'altitude': <String, dynamic>{
          'type': 'integer',
          'description':
              'Optional elevation in whole meters above sea level (improves '
              'temperature accuracy in mountainous areas).',
        },
        'days': <String, dynamic>{
          'type': 'integer',
          'description':
              'Number of forecast days to return (1-9, default 3).',
        },
        'include_hourly': <String, dynamic>{
          'type': 'boolean',
          'description':
              'Whether to include up to 24 upcoming hourly forecast points '
              '(default false).',
        },
        'language': <String, dynamic>{
          'type': 'string',
          'description':
              'Optional preferred language code for resolving place names '
              '(e.g. "zh", "en", "ja").',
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
    final locationQuery = _stringArg(args, 'location');
    final explicitLat = _doubleArg(args, 'latitude');
    final explicitLon = _doubleArg(args, 'longitude');
    final explicitAltitude = _intArg(args, 'altitude');
    final days = (_intArg(args, 'days') ?? 3).clamp(1, 9);
    final includeHourly = _boolArg(args, 'include_hourly') ?? false;
    final language = _stringArg(args, 'language');

    try {
      final resolved = await _resolveTargetLocation(
        locationQuery: locationQuery,
        explicitLat: explicitLat,
        explicitLon: explicitLon,
        explicitAltitude: explicitAltitude,
        language: language,
        cancellationToken: cancellationToken,
      );

      final forecast = await _fetchForecast(
        latitude: resolved.latitude,
        longitude: resolved.longitude,
        altitude: resolved.altitudeMeters,
        cancellationToken: cancellationToken,
      );

      final formatted = _formatForecastResponse(
        rawJson: forecast.rawJson,
        cached: forecast.fromCache,
        resolved: resolved,
        days: days,
        includeHourly: includeHourly,
      );

      return AIToolResult(
        toolCallId: call.id,
        name: call.name,
        content: jsonEncode(formatted),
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

  Future<_ResolvedWeatherLocation> _resolveTargetLocation({
    required String? locationQuery,
    required double? explicitLat,
    required double? explicitLon,
    required int? explicitAltitude,
    required String? language,
    required CancellationToken? cancellationToken,
  }) async {
    if (explicitLat != null || explicitLon != null) {
      if (explicitLat == null ||
          explicitLon == null ||
          !_isValidCoords(explicitLat, explicitLon)) {
        throw const AIError(
          type: AIErrorType.invalidResponse,
          message:
              'Invalid coordinates: latitude (-90..90) and longitude (-180..180) must both be valid numbers.',
        );
      }
      return _ResolvedWeatherLocation(
        latitude: _roundCoord(explicitLat),
        longitude: _roundCoord(explicitLon),
        altitudeMeters: explicitAltitude,
        displayName: locationQuery,
        source: 'explicit_coordinates',
      );
    }

    if (locationQuery != null && locationQuery.isNotEmpty) {
      final geoResult = await _locationTool.executeCancellable(
        AIToolCall(
          id: 'weather_geocode',
          name: BuiltInLocationTool.toolName,
          argumentsJson: jsonEncode(<String, Object?>{
            'action': 'geocode',
            'query': locationQuery,
            'language': ?language,
            'limit': 1,
          }),
        ),
        cancellationToken: cancellationToken,
      );
      if (geoResult.isError) {
        throw AIError(
          type: AIErrorType.network,
          message: 'Failed to resolve location "$locationQuery": ${geoResult.content}',
        );
      }
      final decoded = jsonDecode(geoResult.content);
      if (decoded is! Map) {
        throw const AIError(
          type: AIErrorType.invalidResponse,
          message: 'Unexpected geocoding response format.',
        );
      }
      final primary = decoded['primary'];
      if (primary is! Map) {
        throw AIError(
          type: AIErrorType.invalidResponse,
          message: 'No coordinates found for "$locationQuery".',
        );
      }
      final lat = _parseLooseDouble(primary['latitude']);
      final lon = _parseLooseDouble(primary['longitude']);
      if (lat == null || lon == null || !_isValidCoords(lat, lon)) {
        throw AIError(
          type: AIErrorType.invalidResponse,
          message: 'Invalid coordinates resolved for "$locationQuery".',
        );
      }
      final elev = _parseLooseInt(primary['elevation_meters']);
      return _ResolvedWeatherLocation(
        latitude: _roundCoord(lat),
        longitude: _roundCoord(lon),
        altitudeMeters: explicitAltitude ?? elev,
        name: _nonEmptyString(primary['name']),
        city: _nonEmptyString(primary['city']),
        region: _nonEmptyString(primary['region']),
        country: _nonEmptyString(primary['country']),
        timezone: _nonEmptyString(primary['timezone']),
        displayName: _nonEmptyString(primary['display_name']) ?? locationQuery,
        source: _nonEmptyString(decoded['provider']) ?? 'geocode',
      );
    }

    // 未提供地名和坐标时，自动获取当前位置（OS 权限优先，回退直连 IP）
    final currentResult = await _locationTool.executeCancellable(
      AIToolCall(
        id: 'weather_current_loc',
        name: BuiltInLocationTool.toolName,
        argumentsJson: jsonEncode(<String, Object?>{
          'action': 'current',
          'language': ?language,
        }),
      ),
      cancellationToken: cancellationToken,
    );
    if (currentResult.isError) {
      throw AIError(
        type: AIErrorType.network,
        message:
            'Unable to determine your current location automatically. Please '
            'specify a city or location name. (${currentResult.content})',
      );
    }
    final decoded = jsonDecode(currentResult.content);
    if (decoded is! Map) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Unexpected current location response format.',
      );
    }
    final lat = _parseLooseDouble(decoded['latitude']);
    final lon = _parseLooseDouble(decoded['longitude']);
    if (lat == null || lon == null || !_isValidCoords(lat, lon)) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Current location lookup returned invalid coordinates.',
      );
    }
    return _ResolvedWeatherLocation(
      latitude: _roundCoord(lat),
      longitude: _roundCoord(lon),
      altitudeMeters: explicitAltitude,
      city: _nonEmptyString(decoded['city']),
      region: _nonEmptyString(decoded['region']),
      country: _nonEmptyString(decoded['country']),
      timezone: _nonEmptyString(decoded['timezone']),
      displayName: _nonEmptyString(decoded['display_name']),
      source: _nonEmptyString(decoded['source']) ?? 'current',
      note: _nonEmptyString(decoded['note']),
    );
  }

  http.Client _createWeatherHttpClient() {
    final raw = HttpClient(context: buildWebFetchSecurityContext());
    raw.connectionTimeout = timeout;
    return IOClient(raw);
  }

  Future<({Map<String, dynamic> rawJson, bool fromCache})> _fetchForecast({
    required double latitude,
    required double longitude,
    required int? altitude,
    required CancellationToken? cancellationToken,
  }) async {
    cancellationToken?.throwIfCancelled();

    final latStr = _formatCoord(latitude);
    final lonStr = _formatCoord(longitude);
    final cacheKey = '$latStr,$lonStr|${altitude ?? ""}';
    final now = _clock();
    final cached = _forecastCache[cacheKey];

    // 严格遵守 MET Norway Expires 头：未过期前直接复用缓存，不发网络请求
    if (cached != null && now.isBefore(cached.expiresAt)) {
      return (rawJson: cached.rawJson, fromCache: true);
    }

    final queryParams = <String, String>{
      'lat': latStr,
      'lon': lonStr,
      if (altitude != null && altitude >= -500 && altitude <= 9000)
        'altitude': '$altitude',
    };
    final uri = Uri.https(
      'api.met.no',
      '/weatherapi/locationforecast/2.0/compact',
      queryParams,
    );

    final effectiveClient = client ?? _createWeatherHttpClient();
    final ownsClient = client == null;
    try {
      final request = http.Request('GET', uri)
        ..followRedirects = false
        ..headers['Accept'] = 'application/json'
        ..headers['User-Agent'] = userAgent;
      if (cached?.lastModified != null && cached!.lastModified!.isNotEmpty) {
        request.headers[HttpHeaders.ifModifiedSinceHeader] =
            cached.lastModified!;
      }

      final response = await raceWithCancellation(
        effectiveClient.send(request).timeout(timeout),
        cancellationToken,
      );

      final nextExpiresAt = _resolveExpiresAt(
        response.headers['expires'],
        now: _clock(),
      );
      final nextLastModified =
          response.headers['last-modified'] ?? cached?.lastModified;

      // 304 Not Modified：刷新过期时间并直接复用本地缓存数据
      if (response.statusCode == HttpStatus.notModified && cached != null) {
        drainAndIgnore(response.stream);
        _forecastCache[cacheKey] = _CachedForecastEntry(
          rawJson: cached.rawJson,
          fetchedAt: _clock(),
          expiresAt: nextExpiresAt,
          lastModified: nextLastModified,
        );
        return (rawJson: cached.rawJson, fromCache: true);
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        drainAndIgnore(response.stream);
        throw AIError(
          type: response.statusCode == 429
              ? AIErrorType.rateLimit
              : AIErrorType.network,
          statusCode: response.statusCode,
          message: 'MET Norway API returned HTTP ${response.statusCode}.',
        );
      }

      final bodyText = await readBoundedUtf8Stream(
        response.stream,
        timeout: timeout,
        token: cancellationToken,
        maxBytes: _maxResponseBytes,
      );
      final decoded = jsonDecode(bodyText);
      if (decoded is! Map) {
        throw const AIError(
          type: AIErrorType.invalidResponse,
          message: 'MET Norway API returned non-object JSON.',
        );
      }
      final rawJson = Map<String, dynamic>.from(decoded);
      _forecastCache[cacheKey] = _CachedForecastEntry(
        rawJson: rawJson,
        fetchedAt: _clock(),
        expiresAt: nextExpiresAt,
        lastModified: nextLastModified,
      );
      return (rawJson: rawJson, fromCache: false);
    } finally {
      if (ownsClient) {
        effectiveClient.close();
      }
    }
  }

  Map<String, Object?> _formatForecastResponse({
    required Map<String, dynamic> rawJson,
    required bool cached,
    required _ResolvedWeatherLocation resolved,
    required int days,
    required bool includeHourly,
  }) {
    final properties = rawJson['properties'];
    if (properties is! Map) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'MET Norway response missing properties.',
      );
    }
    final meta = properties['meta'];
    final updatedAt = meta is Map ? _nonEmptyString(meta['updated_at']) : null;
    final rawSeries = properties['timeseries'];
    if (rawSeries is! List || rawSeries.isEmpty) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'MET Norway response contains no timeseries entries.',
      );
    }

    final series = rawSeries
        .whereType<Map<dynamic, dynamic>>()
        .map(_parseTimeseriesPoint)
        .whereType<_ForecastPoint>()
        .toList(growable: false);
    if (series.isEmpty) {
      throw const AIError(
        type: AIErrorType.invalidResponse,
        message: 'Unable to parse any MET Norway forecast points.',
      );
    }

    final nowUtc = _clock().toUtc();
    // 选取最接近当前时刻的条目作为实时实况
    var currentIndex = 0;
    for (var i = 0; i < series.length; i++) {
      if (!series[i].timeUtc.isAfter(nowUtc)) {
        currentIndex = i;
      } else {
        break;
      }
    }
    final current = series[currentIndex];

    // 按 UTC 日期聚合每日预报（最多 days 天）
    final dailyBuckets = <String, List<_ForecastPoint>>{};
    for (var i = currentIndex; i < series.length; i++) {
      final pt = series[i];
      final dateKey = _formatUtcDate(pt.timeUtc);
      if (!dailyBuckets.containsKey(dateKey) && dailyBuckets.length >= days) {
        break;
      }
      dailyBuckets.putIfAbsent(dateKey, () => <_ForecastPoint>[]).add(pt);
    }

    final dailyForecast = <Map<String, Object?>>[];
    dailyBuckets.forEach((dateKey, points) {
      double? minTemp;
      double? maxTemp;
      double? maxWind;
      var precipTotal = 0.0;
      var hasPrecip = false;

      // 优先挑选靠近当地白天/正午或 6h/12h 周期的天气符号作为当日主概况
      String? representativeSymbol;
      var bestHourDistance = 99;

      for (final pt in points) {
        final t = pt.temperatureC;
        if (t != null) {
          minTemp = minTemp == null ? t : (t < minTemp ? t : minTemp);
          maxTemp = maxTemp == null ? t : (t > maxTemp ? t : maxTemp);
        }
        final w = pt.windSpeedMs;
        if (w != null) {
          maxWind = maxWind == null ? w : (w > maxWind ? w : maxWind);
        }
        final p1 = pt.next1hPrecipMm;
        final p6 = pt.next6hPrecipMm;
        if (p1 != null) {
          precipTotal += p1;
          hasPrecip = true;
        } else if (p6 != null && pt.timeUtc.hour % 6 == 0) {
          precipTotal += p6;
          hasPrecip = true;
        }

        final sym = pt.next6hSymbol ?? pt.next12hSymbol ?? pt.next1hSymbol;
        if (sym != null) {
          final dist = (pt.timeUtc.hour - 12).abs();
          if (representativeSymbol == null || dist < bestHourDistance) {
            representativeSymbol = sym;
            bestHourDistance = dist;
          }
        }
      }

      dailyForecast.add(<String, Object?>{
        'date_utc': dateKey,
        if (minTemp != null) 'temp_min_c': _round1(minTemp),
        if (maxTemp != null) 'temp_max_c': _round1(maxTemp),
        if (hasPrecip) 'precipitation_total_mm': _round1(precipTotal),
        if (maxWind != null) 'wind_max_ms': _round1(maxWind),
        'symbol_code': ?representativeSymbol,
        if (representativeSymbol != null)
          'condition': describeSymbolCode(representativeSymbol),
      });
    });

    List<Map<String, Object?>>? hourlyForecast;
    if (includeHourly) {
      hourlyForecast = <Map<String, Object?>>[];
      final endIndex = (currentIndex + 24).clamp(0, series.length);
      for (var i = currentIndex; i < endIndex; i++) {
        final pt = series[i];
        final sym = pt.next1hSymbol ?? pt.next6hSymbol;
        final precip = pt.next1hPrecipMm ?? pt.next6hPrecipMm;
        hourlyForecast.add(<String, Object?>{
          'time_utc': pt.timeIso,
          if (pt.temperatureC != null)
            'temperature_c': _round1(pt.temperatureC!),
          if (pt.humidityPct != null)
            'relative_humidity_pct': _round1(pt.humidityPct!),
          if (pt.windSpeedMs != null)
            'wind_speed_ms': _round1(pt.windSpeedMs!),
          if (precip != null) 'precipitation_mm': _round1(precip),
          'symbol_code': ?sym,
          if (sym != null) 'condition': describeSymbolCode(sym),
        });
      }
    }

    final currentSymbol =
        current.next1hSymbol ?? current.next6hSymbol ?? current.next12hSymbol;
    final next6hSym = current.next6hSymbol;

    return <String, Object?>{
      'source': 'MET Norway (api.met.no)',
      'license': 'CC BY 4.0',
      'updated_at_utc': ?updatedAt,
      'cached': cached,
      'location': <String, Object?>{
        'latitude': resolved.latitude,
        'longitude': resolved.longitude,
        'altitude_meters': ?resolved.altitudeMeters,
        'name': ?resolved.name,
        'city': ?resolved.city,
        'region': ?resolved.region,
        'country': ?resolved.country,
        'timezone': ?resolved.timezone,
        'display_name': ?resolved.displayName,
        'resolution_source': resolved.source,
        'note': ?resolved.note,
      },
      'current': <String, Object?>{
        'time_utc': current.timeIso,
        'symbol_code': ?currentSymbol,
        if (currentSymbol != null)
          'condition': describeSymbolCode(currentSymbol),
        if (current.temperatureC != null)
          'temperature_c': _round1(current.temperatureC!),
        if (current.humidityPct != null)
          'relative_humidity_pct': _round1(current.humidityPct!),
        if (current.windSpeedMs != null)
          'wind_speed_ms': _round1(current.windSpeedMs!),
        if (current.windDirectionDeg != null) ...<String, Object?>{
          'wind_direction_deg': current.windDirectionDeg!.round(),
          'wind_direction_compass': _degreesToCompass(
            current.windDirectionDeg!,
          ),
        },
        if (current.cloudCoverPct != null)
          'cloud_cover_pct': _round1(current.cloudCoverPct!),
        if (current.pressureHpa != null)
          'pressure_hpa': _round1(current.pressureHpa!),
        if (current.next1hPrecipMm != null)
          'next_1h_precipitation_mm': _round1(current.next1hPrecipMm!),
        if (current.next6hPrecipMm != null)
          'next_6h_precipitation_mm': _round1(current.next6hPrecipMm!),
        if (next6hSym != null)
          'next_6h_condition': describeSymbolCode(next6hSym),
      },
      'daily_forecast': dailyForecast,
      'hourly_forecast': ?hourlyForecast,
    };
  }

  static _ForecastPoint? _parseTimeseriesPoint(Map<dynamic, dynamic> raw) {
    final timeIso = _nonEmptyString(raw['time']);
    if (timeIso == null) return null;
    final parsedTime = DateTime.tryParse(timeIso)?.toUtc();
    if (parsedTime == null) return null;

    final data = raw['data'];
    if (data is! Map) return null;

    double? temp;
    double? humidity;
    double? windSpeed;
    double? windDir;
    double? cloud;
    double? pressure;

    final instant = data['instant'];
    if (instant is Map) {
      final details = instant['details'];
      if (details is Map) {
        temp = _parseLooseDouble(details['air_temperature']);
        humidity = _parseLooseDouble(details['relative_humidity']);
        windSpeed = _parseLooseDouble(details['wind_speed']);
        windDir = _parseLooseDouble(details['wind_from_direction']);
        cloud = _parseLooseDouble(details['cloud_area_fraction']);
        pressure = _parseLooseDouble(details['air_pressure_at_sea_level']);
      }
    }

    String? extractSymbol(Object? periodObj) {
      if (periodObj is! Map) return null;
      final summary = periodObj['summary'];
      if (summary is! Map) return null;
      return _nonEmptyString(summary['symbol_code']);
    }

    double? extractPrecip(Object? periodObj) {
      if (periodObj is! Map) return null;
      final details = periodObj['details'];
      if (details is! Map) return null;
      return _parseLooseDouble(details['precipitation_amount']);
    }

    return _ForecastPoint(
      timeIso: timeIso,
      timeUtc: parsedTime,
      temperatureC: temp,
      humidityPct: humidity,
      windSpeedMs: windSpeed,
      windDirectionDeg: windDir,
      cloudCoverPct: cloud,
      pressureHpa: pressure,
      next1hSymbol: extractSymbol(data['next_1_hours']),
      next1hPrecipMm: extractPrecip(data['next_1_hours']),
      next6hSymbol: extractSymbol(data['next_6_hours']),
      next6hPrecipMm: extractPrecip(data['next_6_hours']),
      next12hSymbol: extractSymbol(data['next_12_hours']),
    );
  }

  static DateTime _resolveExpiresAt(String? header, {required DateTime now}) {
    if (header != null && header.trim().isNotEmpty) {
      try {
        final parsed = HttpDate.parse(header.trim()).toUtc();
        final delta = parsed.difference(now.toUtc());
        if (delta >= _minCacheTtl && delta <= _maxCacheTtl) {
          return now.add(delta);
        }
        if (delta > _maxCacheTtl) {
          return now.add(_maxCacheTtl);
        }
      } catch (_) {
        // 回退至默认 TTL
      }
    }
    return now.add(_defaultCacheTtl);
  }

  /// 将 MET Norway `symbol_code`（如 `partlycloudy_day`, `lightrainshowers_night`）
  /// 转换为模型易读的标准英文天气描述。
  static String describeSymbolCode(String symbolCode) {
    final base = symbolCode
        .trim()
        .toLowerCase()
        .replaceFirst(RegExp(r'_(day|night|polartwilight)$'), '');
    return _symbolDescriptions[base] ?? base.replaceAll('_', ' ');
  }

  static const Map<String, String> _symbolDescriptions = <String, String>{
    'clearsky': 'Clear sky',
    'fair': 'Fair',
    'partlycloudy': 'Partly cloudy',
    'cloudy': 'Cloudy',
    'fog': 'Fog',
    'lightrain': 'Light rain',
    'rain': 'Rain',
    'heavyrain': 'Heavy rain',
    'lightrainshowers': 'Light rain showers',
    'rainshowers': 'Rain showers',
    'heavyrainshowers': 'Heavy rain showers',
    'lightrainandthunder': 'Light rain and thunder',
    'rainandthunder': 'Rain and thunder',
    'heavyrainandthunder': 'Heavy rain and thunder',
    'lightrainshowersandthunder': 'Light rain showers and thunder',
    'rainshowersandthunder': 'Rain showers and thunder',
    'heavyrainshowersandthunder': 'Heavy rain showers and thunder',
    'lightsleet': 'Light sleet',
    'sleet': 'Sleet',
    'heavysleet': 'Heavy sleet',
    'lightsleetshowers': 'Light sleet showers',
    'sleetshowers': 'Sleet showers',
    'heavysleetshowers': 'Heavy sleet showers',
    'lightsleetandthunder': 'Light sleet and thunder',
    'sleetandthunder': 'Sleet and thunder',
    'heavysleetandthunder': 'Heavy sleet and thunder',
    'lightsnow': 'Light snow',
    'snow': 'Snow',
    'heavysnow': 'Heavy snow',
    'lightsnowshowers': 'Light snow showers',
    'snowshowers': 'Snow showers',
    'heavysnowshowers': 'Heavy snow showers',
    'lightsnowandthunder': 'Light snow and thunder',
    'snowandthunder': 'Snow and thunder',
    'heavysnowandthunder': 'Heavy snow and thunder',
  };

  static String _degreesToCompass(double deg) {
    const dirs = <String>['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final normalized = ((deg % 360) + 360) % 360;
    final idx = ((normalized + 22.5) / 45.0).floor() % 8;
    return dirs[idx];
  }

  static String _formatUtcDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static bool _isValidCoords(double lat, double lon) =>
      lat.isFinite &&
      lon.isFinite &&
      lat >= -90.0 &&
      lat <= 90.0 &&
      lon >= -180.0 &&
      lon <= 180.0;

  static double _roundCoord(double value) => (value * 10000).round() / 10000.0;

  static String _formatCoord(double value) {
    final rounded = _roundCoord(value);
    var s = rounded.toStringAsFixed(4);
    s = s.replaceFirst(RegExp(r'\.?0+$'), '');
    return s == '-0' ? '0' : s;
  }

  static double _round1(double value) => (value * 10).round() / 10.0;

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

  static int? _intArg(Map<String, dynamic> args, String key) =>
      _parseLooseInt(args[key]);

  static bool? _boolArg(Map<String, dynamic> args, String key) {
    final value = args[key];
    if (value is bool) return value;
    if (value is String) {
      final lower = value.trim().toLowerCase();
      if (lower == 'true') return true;
      if (lower == 'false') return false;
    }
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

  static int? _parseLooseInt(Object? value) {
    if (value is int) return value;
    if (value is num && value.isFinite) return value.round();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  static String? _nonEmptyString(Object? value) {
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }
    return null;
  }
}

class _ResolvedWeatherLocation {
  const _ResolvedWeatherLocation({
    required this.latitude,
    required this.longitude,
    required this.source,
    this.altitudeMeters,
    this.name,
    this.city,
    this.region,
    this.country,
    this.timezone,
    this.displayName,
    this.note,
  });

  final double latitude;
  final double longitude;
  final String source;
  final int? altitudeMeters;
  final String? name;
  final String? city;
  final String? region;
  final String? country;
  final String? timezone;
  final String? displayName;
  final String? note;
}

class _ForecastPoint {
  const _ForecastPoint({
    required this.timeIso,
    required this.timeUtc,
    this.temperatureC,
    this.humidityPct,
    this.windSpeedMs,
    this.windDirectionDeg,
    this.cloudCoverPct,
    this.pressureHpa,
    this.next1hSymbol,
    this.next1hPrecipMm,
    this.next6hSymbol,
    this.next6hPrecipMm,
    this.next12hSymbol,
  });

  final String timeIso;
  final DateTime timeUtc;
  final double? temperatureC;
  final double? humidityPct;
  final double? windSpeedMs;
  final double? windDirectionDeg;
  final double? cloudCoverPct;
  final double? pressureHpa;
  final String? next1hSymbol;
  final double? next1hPrecipMm;
  final String? next6hSymbol;
  final double? next6hPrecipMm;
  final String? next12hSymbol;
}
