import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum DeviceLocationStatus { ok, denied, disabled, unavailable, timeout }

/// 原生系统定位返回结果。
class DeviceLocationResult {
  const DeviceLocationResult({
    required this.status,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    this.provider,
    this.reason,
  });

  final DeviceLocationStatus status;
  final double? latitude;
  final double? longitude;
  final double? accuracyMeters;
  final String? provider;
  final String? reason;

  bool get isOk =>
      status == DeviceLocationStatus.ok &&
      latitude != null &&
      longitude != null;
}

/// 跨平台原生系统定位桥接（通道 `me.huanmeng.lumenflow/device_location`）。
///
/// - Android：`LocationManager`（仅申请粗略定位 `ACCESS_COARSE_LOCATION`，不依赖 GMS）
/// - iOS / macOS：`CoreLocation`（`CLLocationManager` 千米级精度）
/// - Windows：Win32 COM `ILocation` / `ILatLongReport`
/// - Linux：D-Bus `org.freedesktop.GeoClue2`
class DeviceLocationService {
  DeviceLocationService._();

  static final DeviceLocationService instance = DeviceLocationService._();

  static const MethodChannel _channel = MethodChannel(
    'me.huanmeng.lumenflow/device_location',
  );

  Future<DeviceLocationResult> Function()? _testProvider;

  @visibleForTesting
  void setTestProvider(Future<DeviceLocationResult> Function()? provider) {
    _testProvider = provider;
  }

  /// 向操作系统请求当前大致位置（首次调用会触发系统原生定位权限弹窗）。
  Future<DeviceLocationResult> getCurrentPosition({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    if (_testProvider != null) {
      return _testProvider!();
    }

    try {
      final raw = await _channel
          .invokeMapMethod<String, Object?>('getCurrentPosition', <String, Object?>{
            'timeoutMs': timeout.inMilliseconds,
          })
          // 留足时间让用户在系统定位权限弹窗中点击授权，再等待定位超时
          .timeout(timeout + const Duration(seconds: 30));

      if (raw == null || raw.isEmpty) {
        return const DeviceLocationResult(
          status: DeviceLocationStatus.unavailable,
          reason: 'Empty response from native location service',
        );
      }

      final statusStr = (raw['status'] as String? ?? '').trim().toLowerCase();
      final status = switch (statusStr) {
        'ok' => DeviceLocationStatus.ok,
        'denied' => DeviceLocationStatus.denied,
        'disabled' => DeviceLocationStatus.disabled,
        'timeout' => DeviceLocationStatus.timeout,
        _ => DeviceLocationStatus.unavailable,
      };

      final lat = _asDouble(raw['latitude']);
      final lon = _asDouble(raw['longitude']);
      final accuracy = _asDouble(raw['accuracyMeters']);
      final provider = raw['provider'] as String?;
      final reason = raw['reason'] as String?;

      if (status == DeviceLocationStatus.ok && (lat == null || lon == null)) {
        return const DeviceLocationResult(
          status: DeviceLocationStatus.unavailable,
          reason: 'Native location service returned invalid coordinates',
        );
      }

      return DeviceLocationResult(
        status: status,
        latitude: lat,
        longitude: lon,
        accuracyMeters: accuracy,
        provider: provider,
        reason: reason,
      );
    } on MissingPluginException {
      return const DeviceLocationResult(
        status: DeviceLocationStatus.unavailable,
        reason: 'Native location plugin is not registered on this platform',
      );
    } on PlatformException catch (e) {
      return DeviceLocationResult(
        status: DeviceLocationStatus.unavailable,
        reason: e.message ?? e.code,
      );
    } catch (e) {
      return DeviceLocationResult(
        status: DeviceLocationStatus.timeout,
        reason: e.toString(),
      );
    }
  }

  static double? _asDouble(Object? value) {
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
}
