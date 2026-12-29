import CFNetwork
import Cocoa
import CoreLocation
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private var systemProxyChannel: FlutterMethodChannel?
  private var desktopTransferChannel: FlutterMethodChannel?
  private var deviceLocationChannel: FlutterMethodChannel?
  private lazy var deviceLocationHelper = MacDeviceLocationHelper()

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    let messenger = flutterViewController.engine.binaryMessenger
    let channel = FlutterMethodChannel(
      name: "me.huanmeng.lumenflow/system_proxy",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { call, result in
      if call.method == "getSystemProxy" {
        result(MainFlutterWindow.readSystemProxy())
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
    systemProxyChannel = channel

    let transferChannel = FlutterMethodChannel(
      name: "me.huanmeng.lumenflow/desktop_transfer",
      binaryMessenger: messenger
    )
    transferChannel.setMethodCallHandler { call, result in
      if call.method == "readClipboardAttachments" {
        result(MainFlutterWindow.readClipboardAttachments())
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
    desktopTransferChannel = transferChannel
    registerForDraggedTypes([.fileURL])

    let locationChannel = FlutterMethodChannel(
      name: "me.huanmeng.lumenflow/device_location",
      binaryMessenger: messenger
    )
    locationChannel.setMethodCallHandler { [weak self] call, result in
      if call.method == "getCurrentPosition" {
        let args = call.arguments as? [String: Any]
        let timeoutMs = (args?["timeoutMs"] as? NSNumber)?.doubleValue ?? 10000.0
        self?.deviceLocationHelper.requestLocation(
          timeoutSeconds: max(2.0, min(20.0, timeoutMs / 1000.0)),
          completion: result
        )
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
    deviceLocationChannel = locationChannel

    super.awakeFromNib()
  }

  override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
    let paths = MainFlutterWindow.extractFilePaths(from: sender.draggingPasteboard)
    guard !paths.isEmpty else { return [] }
    desktopTransferChannel?.invokeMethod("onDragEntered", arguments: nil)
    return .copy
  }

  override func draggingExited(_ sender: NSDraggingInfo?) {
    desktopTransferChannel?.invokeMethod("onDragExited", arguments: nil)
  }

  override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
    let paths = MainFlutterWindow.extractFilePaths(from: sender.draggingPasteboard)
    guard !paths.isEmpty else {
      desktopTransferChannel?.invokeMethod("onDragExited", arguments: nil)
      return false
    }
    desktopTransferChannel?.invokeMethod("onFilesDropped", arguments: paths)
    return true
  }

  private static func extractFilePaths(from pasteboard: NSPasteboard) -> [String] {
    let options: [NSPasteboard.ReadingOptionKey: Any] = [
      .urlReadingFileURLsOnly: true,
    ]
    guard let urls = pasteboard.readObjects(forClasses: [NSURL.self], options: options) as? [URL] else {
      return []
    }
    return urls.compactMap { $0.isFileURL ? $0.path : nil }
  }

  private static func readClipboardAttachments() -> [String: Any]? {
    let pb = NSPasteboard.general

    // 1. 优先读取 Finder 复制的文件路径，保留原始文件名与完整质量
    let files = extractFilePaths(from: pb)
    if !files.isEmpty {
      return ["files": files]
    }

    // 2. 读取原生 PNG 数据或将剪贴板图片（截图/预览/浏览器复制图）转为 PNG
    if let pngData = pb.data(forType: .png), !pngData.isEmpty {
      return [
        "imageBytes": FlutterStandardTypedData(bytes: pngData),
        "imageExtension": "png",
      ]
    }
    if let image = NSImage(pasteboard: pb),
       let tiffData = image.tiffRepresentation,
       let bitmap = NSBitmapImageRep(data: tiffData),
       let pngData = bitmap.representation(using: .png, properties: [:]),
       !pngData.isEmpty {
      return [
        "imageBytes": FlutterStandardTypedData(bytes: pngData),
        "imageExtension": "png",
      ]
    }

    return nil
  }

  private static func readSystemProxy() -> [String: Any] {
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
    if let enabled = settings[kCFNetworkProxiesHTTPSEnable as String] as? NSNumber,
       enabled.intValue == 1,
       let host = settings[kCFNetworkProxiesHTTPSProxy as String] as? String,
       let port = settings[kCFNetworkProxiesHTTPSPort as String] as? NSNumber,
       !host.isEmpty, port.intValue > 0 {
      httpsProxy = formatHostPort(host: host, port: port.intValue)
    }

    let exceptions = (settings[kCFNetworkProxiesExceptionsList as String] as? [String]) ?? []
    return [
      "httpProxy": httpProxy,
      "httpsProxy": httpsProxy.isEmpty ? httpProxy : httpsProxy,
      "bypass": exceptions,
    ]
  }

  private static func formatHostPort(host: String, port: Int) -> String {
    let trimmed = host.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.contains(":") && !trimmed.hasPrefix("[") {
      return "[\(trimmed)]:\(port)"
    }
    return "\(trimmed):\(port)"
  }
}

private final class MacDeviceLocationHelper: NSObject, CLLocationManagerDelegate {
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
      self.manager.stopUpdatingLocation()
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
    if #available(macOS 11.0, *) {
      return manager.authorizationStatus
    }
    return CLLocationManager.authorizationStatus()
  }

  private func handleAuthorization(_ status: CLAuthorizationStatus) {
    switch status {
    case .notDetermined:
      scheduleTimeout(seconds: 30.0, reason: "Timed out waiting for macOS location permission")
      if #available(macOS 10.15, *) {
        manager.requestWhenInUseAuthorization()
      } else {
        manager.startUpdatingLocation()
      }
    case .authorizedAlways, .authorized:
      if let cached = manager.location,
         abs(cached.timestamp.timeIntervalSinceNow) < 900,
         cached.horizontalAccuracy >= 0 {
        finishWithLocation(cached)
        return
      }
      scheduleTimeout(seconds: pendingTimeoutSeconds, reason: "Timed out waiting for macOS CoreLocation fix")
      // macOS 上 startUpdatingLocation 比单次 requestLocation 出点更快更稳
      manager.startUpdatingLocation()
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

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard let location = locations.last, location.horizontalAccuracy >= 0 else { return }
    manager.stopUpdatingLocation()
    finishWithLocation(location)
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    let clError = error as? CLError
    if clError?.code == .locationUnknown {
      return
    }
    manager.stopUpdatingLocation()
    let status = (clError?.code == .denied) ? "denied" : "unavailable"
    finish(["status": status, "reason": error.localizedDescription])
  }

  private func finishWithLocation(_ location: CLLocation) {
    finish([
      "status": "ok",
      "latitude": location.coordinate.latitude,
      "longitude": location.coordinate.longitude,
      "accuracyMeters": max(0.0, location.horizontalAccuracy),
      "provider": "macos_core_location",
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
