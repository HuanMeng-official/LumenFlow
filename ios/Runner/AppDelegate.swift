import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var backgroundExecutionChannel: FlutterMethodChannel?
  private var backgroundTaskId: UIBackgroundTaskIdentifier = .invalid
  private var activeBackgroundTasks: Int = 0

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // flutter_local_notifications: 注册通知中心 delegate，
    // 否则 App 在前台时不会展示通知，点击回调也无法触发。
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
  }

  private func handleBackgroundExecutionCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "beginTask":
      DispatchQueue.main.async {
        self.activeBackgroundTasks += 1
        if self.backgroundTaskId == .invalid {
          var taskId: UIBackgroundTaskIdentifier = .invalid
          taskId = UIApplication.shared.beginBackgroundTask(withName: "LumenFlowAIGeneration") { [weak self] in
            guard let self = self else { return }
            if self.backgroundTaskId != .invalid {
              let expiringId = self.backgroundTaskId
              self.backgroundTaskId = .invalid
              self.activeBackgroundTasks = 0
              UIApplication.shared.endBackgroundTask(expiringId)
            }
          }
          self.backgroundTaskId = taskId
        }
        result(self.backgroundTaskId != .invalid)
      }
    case "endTask":
      DispatchQueue.main.async {
        self.activeBackgroundTasks = max(0, self.activeBackgroundTasks - 1)
        if self.activeBackgroundTasks == 0 && self.backgroundTaskId != .invalid {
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
