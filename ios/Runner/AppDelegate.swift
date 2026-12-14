import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "WalletInboxPlugin") {
      WalletInboxPlugin.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SharedWalletsPlugin") {
      SharedWalletsPlugin.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "AppIconPlugin") {
      AppIconPlugin.register(with: registrar)
    }
  }
}

/// Switches the home-screen icon to match the theme picked in the app.
/// nil = the primary icon, which follows the phone's light/dark mode itself.
class AppIconPlugin: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "money_counter/app_icon", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(AppIconPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "setIcon" else {
      result(FlutterMethodNotImplemented)
      return
    }
    // 'light' / 'dark' from the app's settings; nil = follow the phone.
    let name: String?
    switch call.arguments as? String {
    case "light": name = "AppIconLight"
    case "dark": name = "AppIconDark"
    default: name = nil
    }
    let app = UIApplication.shared
    guard app.supportsAlternateIcons, app.alternateIconName != name else {
      result(nil)
      return
    }
    app.setAlternateIconName(name) { error in
      result(error.map { FlutterError(code: "icon", message: $0.localizedDescription, details: nil) })
    }
  }
}
