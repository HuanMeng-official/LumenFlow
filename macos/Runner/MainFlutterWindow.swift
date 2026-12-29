import CFNetwork
import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private var systemProxyChannel: FlutterMethodChannel?
  private var desktopTransferChannel: FlutterMethodChannel?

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
