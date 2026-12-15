import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var backgroundExecutionChannel: FlutterMethodChannel?
  private var backgroundTaskId: UIBackgroundTaskIdentifier = .invalid
  private var activeLeaseIds: Set<String> = []
  private var legacyActiveCount: Int = 0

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
