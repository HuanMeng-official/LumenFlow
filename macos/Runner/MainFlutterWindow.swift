import CFNetwork
import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private var systemProxyChannel: FlutterMethodChannel?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    let channel = FlutterMethodChannel(
      name: "me.huanmeng.lumenflow/system_proxy",
      binaryMessenger: flutterViewController.engine.binaryMessenger
    )
    channel.setMethodCallHandler { call, result in
      if call.method == "getSystemProxy" {
        result(MainFlutterWindow.readSystemProxy())
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
    systemProxyChannel = channel

    super.awakeFromNib()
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
