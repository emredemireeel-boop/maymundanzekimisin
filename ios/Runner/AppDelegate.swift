import Flutter
import UIKit
import AppTrackingTransparency

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var trackingObserver: NSObjectProtocol?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if let flutter = window?.rootViewController as? FlutterViewController {
      let consent = FlutterMethodChannel(name: "maymun/tracking", binaryMessenger: flutter.binaryMessenger)
      consent.setMethodCallHandler { [weak self] call, reply in
        guard call.method == "request" else { reply(FlutterMethodNotImplemented); return }
        if #available(iOS 14, *) {
          self?.requestTrackingWhenActive(reply: reply)
        } else {
          reply(false)
        }
      }
    }
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  @available(iOS 14, *)
  private func requestTrackingWhenActive(reply: @escaping FlutterResult) {
    let current = ATTrackingManager.trackingAuthorizationStatus
    guard current == .notDetermined else {
      reply(current == .authorized)
      return
    }
    let prompt: () -> Void = {
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
        ATTrackingManager.requestTrackingAuthorization { status in
          DispatchQueue.main.async { reply(status == .authorized) }
        }
      }
    }
    if UIApplication.shared.applicationState == .active {
      prompt()
    } else {
      if let old = trackingObserver {
        NotificationCenter.default.removeObserver(old)
      }
      trackingObserver = NotificationCenter.default.addObserver(
        forName: UIApplication.didBecomeActiveNotification,
        object: nil,
        queue: .main
      ) { [weak self] _ in
        if let observer = self?.trackingObserver {
          NotificationCenter.default.removeObserver(observer)
          self?.trackingObserver = nil
        }
        prompt()
      }
    }
  }
}
