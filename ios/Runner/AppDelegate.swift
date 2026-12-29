import CFNetwork
import CoreLocation
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var backgroundExecutionChannel: FlutterMethodChannel?
  private var systemProxyChannel: FlutterMethodChannel?
  private var deviceLocationChannel: FlutterMethodChannel?
  private lazy var deviceLocationHelper = IosDeviceLocationHelper()
  private var backgroundTaskId: UIBackgroundTaskIdentifier = .invalid
  private var activeLeaseIds: Set<String> = []
  private var legacyActiveCount: Int = 0

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    /*
     * flutter_local_notifications: 注册通知中心 delegate，
     * 否则 App 在前台时不会展示通知，点击回调也无法触发。
     */
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BackgroundExecutionPlugin") {
      let channel = FlutterMethodChannel(
        name: "me.huanmeng.lumenflow/background_execution",
        binaryMessenger: registrar.messenger()
      )
      channel.setMethodCallHandler { [weak self] call, result in
        self?.handleBackgroundExecutionCall(call, result: result)
      }
      backgroundExecutionChannel = channel
    }

    if let proxyRegistrar = engineBridge.pluginRegistry.registrar(forPlugin: "SystemProxyPlugin") {
      let channel = FlutterMethodChannel(
        name: "me.huanmeng.lumenflow/system_proxy",
        binaryMessenger: proxyRegistrar.messenger()
      )
      channel.setMethodCallHandler { [weak self] call, result in
        if call.method == "getSystemProxy" {
          result(self?.readSystemProxy() ?? [:])
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
      systemProxyChannel = channel
    }

    if let locationRegistrar = engineBridge.pluginRegistry.registrar(forPlugin: "DeviceLocationPlugin") {
      let channel = FlutterMethodChannel(
        name: "me.huanmeng.lumenflow/device_location",
        binaryMessenger: locationRegistrar.messenger()
      )
      channel.setMethodCallHandler { [weak self] call, result in
        if call.method == "getCurrentPosition" {
          let args = call.arguments as? [String: Any]
          let timeoutMs = (args?["timeoutMs"] as? NSNumber)?.doubleValue ?? 10000.0
          self?.deviceLocationHelper.requestLocation(timeoutSeconds: max(2.0, min(20.0, timeoutMs / 1000.0)), completion: result)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
      deviceLocationChannel = channel
    }
  }

  private func readSystemProxy() -> [String: Any] {
    guard let settings = CFNetworkCopySystemProxySettings()?.takeRetainedValue() as? [String: Any] else {
      return [:]
    }

    var httpProxy = ""
    if let enabled = settings[kCFNetworkProxiesHTTPEnable as String] as? NSNumber,
       enabled.intValue == 1,
       let host = settings[kCFNetworkProxiesHTTPProxy as String] as? String,
       let port = settings[kCFNetworkProxiesHTTPPort as String] as? NSNumber,
       !host.isEmpty, port.intValue > 0 {
      httpProxy = formatHostPort(host: host, port: port.intValue)
    }

    var httpsProxy = ""
    if let enabled = settings["HTTPSEnable"] as? NSNumber,
       enabled.intValue == 1,
       let host = settings["HTTPSProxy"] as? String,
       let port = settings["HTTPSPort"] as? NSNumber,
       !host.isEmpty, port.intValue > 0 {
      httpsProxy = formatHostPort(host: host, port: port.intValue)
    }

    let exceptions = (settings["ExceptionsList"] as? [String]) ?? []
    return [
      "httpProxy": httpProxy,
      "httpsProxy": httpsProxy.isEmpty ? httpProxy : httpsProxy,
      "bypass": exceptions,
    ]
  }

  private func formatHostPort(host: String, port: Int) -> String {
    let trimmed = host.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.contains(":") && !trimmed.hasPrefix("[") {
      return "[\(trimmed)]:\(port)"
    }
    return "\(trimmed):\(port)"
  }

  private func handleBackgroundExecutionCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any]
    let leaseId = args?["leaseId"] as? String

    switch call.method {
    case "beginTask":
      DispatchQueue.main.async {
        if self.backgroundTaskId == .invalid {
          let taskId = UIApplication.shared.beginBackgroundTask(withName: "LumenFlowAIGeneration") { [weak self] in
            guard let self = self else { return }
            if self.backgroundTaskId != .invalid {
              let expiringId = self.backgroundTaskId
              self.backgroundTaskId = .invalid
              self.activeLeaseIds.removeAll()
              self.legacyActiveCount = 0
              UIApplication.shared.endBackgroundTask(expiringId)
            }
          }
          self.backgroundTaskId = taskId
        }
        guard self.backgroundTaskId != .invalid else {
          result(false)
          return
        }
        if let leaseId = leaseId, !leaseId.isEmpty {
          self.activeLeaseIds.insert(leaseId)
        } else {
          self.legacyActiveCount += 1
        }
        result(true)
      }
    case "endTask":
      DispatchQueue.main.async {
        if let leaseId = leaseId, !leaseId.isEmpty {
          guard self.activeLeaseIds.remove(leaseId) != nil else {
            result(true)
            return
          }
        } else {
          self.legacyActiveCount = max(0, self.legacyActiveCount - 1)
        }
        if self.activeLeaseIds.isEmpty && self.legacyActiveCount == 0 && self.backgroundTaskId != .invalid {
          let finishedId = self.backgroundTaskId
          self.backgroundTaskId = .invalid
          UIApplication.shared.endBackgroundTask(finishedId)
        }
        result(true)
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}

private final class IosDeviceLocationHelper: NSObject, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  private var pendingResult: FlutterResult?
  private var pendingTimeoutSeconds: TimeInterval = 10.0
  private var timeoutWorkItem: DispatchWorkItem?

  override init() {
    super.init()
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyKilometer
  }

  func requestLocation(timeoutSeconds: TimeInterval, completion: @escaping FlutterResult) {
    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      if self.pendingResult != nil {
        self.finish(["status": "unavailable", "reason": "Superseded by a newer location request"])
      }
      guard CLLocationManager.locationServicesEnabled() else {
        completion(["status": "disabled", "reason": "System location services are turned off"])
        return
      }

      self.pendingResult = completion
      self.pendingTimeoutSeconds = timeoutSeconds
      self.handleAuthorization(self.currentAuthorizationStatus())
    }
  }

  private func scheduleTimeout(seconds: TimeInterval, reason: String) {
    timeoutWorkItem?.cancel()
    let workItem = DispatchWorkItem { [weak self] in
      guard let self = self else { return }
      if let stale = self.manager.location,
         abs(stale.timestamp.timeIntervalSinceNow) < 86400,
         stale.horizontalAccuracy >= 0 {
        self.finishWithLocation(stale)
        return
      }
      self.finish(["status": "timeout", "reason": reason])
    }
    timeoutWorkItem = workItem
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: workItem)
  }

  private func currentAuthorizationStatus() -> CLAuthorizationStatus {
    if #available(iOS 14.0, *) {
      return manager.authorizationStatus
    }
    return CLLocationManager.authorizationStatus()
  }

  private func handleAuthorization(_ status: CLAuthorizationStatus) {
    switch status {
    case .notDetermined:
      // 留足 30 秒等待用户在系统定位弹窗中点击授权
      scheduleTimeout(seconds: 30.0, reason: "Timed out waiting for iOS location permission")
      manager.requestWhenInUseAuthorization()
    case .authorizedWhenInUse, .authorizedAlways:
      if let cached = manager.location,
         abs(cached.timestamp.timeIntervalSinceNow) < 900,
         cached.horizontalAccuracy >= 0 {
        finishWithLocation(cached)
        return
      }
      scheduleTimeout(seconds: pendingTimeoutSeconds, reason: "Timed out waiting for CoreLocation fix")
      manager.requestLocation()
    case .denied, .restricted:
      finish(["status": "denied", "reason": "User denied location permission"])
    @unknown default:
      finish(["status": "unavailable", "reason": "Unknown authorization status"])
    }
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    guard pendingResult != nil else { return }
    let status = currentAuthorizationStatus()
    if status != .notDetermined {
      handleAuthorization(status)
    }
  }

  func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
    guard pendingResult != nil else { return }
    if status != .notDetermined {
      handleAuthorization(status)
    }
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard let location = locations.last, location.horizontalAccuracy >= 0 else { return }
    finishWithLocation(location)
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    let clError = error as? CLError
    // locationUnknown 属于临时性未出点，忽略并等待后续定位结果或超时兜底
    if clError?.code == .locationUnknown {
      return
    }
    let status = (clError?.code == .denied) ? "denied" : "unavailable"
    finish(["status": status, "reason": error.localizedDescription])
  }

  private func finishWithLocation(_ location: CLLocation) {
    finish([
      "status": "ok",
      "latitude": location.coordinate.latitude,
      "longitude": location.coordinate.longitude,
      "accuracyMeters": max(0.0, location.horizontalAccuracy),
      "provider": "ios_core_location",
    ])
  }

  private func finish(_ payload: [String: Any]) {
    timeoutWorkItem?.cancel()
    timeoutWorkItem = nil
    guard let completion = pendingResult else { return }
    pendingResult = nil
    completion(payload)
  }
}
