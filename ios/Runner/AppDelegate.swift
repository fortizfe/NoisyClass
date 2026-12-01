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
    // Interface rotation for tilting (HU-07), see TiltService.rotationChannel.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ScreenRotationStreamHandler") {
      FlutterEventChannel(
        name: ScreenRotationStreamHandler.channel,
        binaryMessenger: registrar.messenger()
      ).setStreamHandler(ScreenRotationStreamHandler())
    }
  }
}
