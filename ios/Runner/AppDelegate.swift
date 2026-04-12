import Flutter
import UIKit
import Firebase

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if FirebaseApp.app() == nil, shouldConfigureFirebase() {
      FirebaseApp.configure()
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }

  private func shouldConfigureFirebase() -> Bool {
    guard let plistPath = Bundle.main.path(
      forResource: "GoogleService-Info",
      ofType: "plist"
    ) else {
      return false
    }

    guard let config = NSDictionary(contentsOfFile: plistPath),
      let configuredBundleId = config["BUNDLE_ID"] as? String,
      let currentBundleId = Bundle.main.bundleIdentifier else {
      return false
    }

    return configuredBundleId == currentBundleId
  }
}
