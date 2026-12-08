import Flutter
import UIKit

/// Sends the quarter turns (0–3) of the interface from portrait on listen
/// and after every interface rotation (HU-07 tilting, see
/// TiltService.rotationChannel): portrait 0, landscapeRight 1,
/// portraitUpsideDown 2, landscapeLeft 3. No permission needed.
final class ScreenRotationStreamHandler: NSObject, FlutterStreamHandler {
  static let channel = "io.github.fortizfe.noisyclass/screen_rotation"

  private var sink: FlutterEventSink?
  private var lastTurns: Int?
  private var geometryObservation: NSKeyValueObservation?
  private var deviceObserver: NSObjectProtocol?

  func onListen(
    withArguments arguments: Any?,
    eventSink events: @escaping FlutterEventSink
  ) -> FlutterError? {
    sink = events
    lastTurns = nil
    emitIfChanged()
    if #available(iOS 16.0, *), let scene = Self.windowScene() {
      geometryObservation = scene.observe(\.effectiveGeometry) { [weak self] _, _ in
        DispatchQueue.main.async { self?.emitIfChanged() }
      }
    } else {
      UIDevice.current.beginGeneratingDeviceOrientationNotifications()
      deviceObserver = NotificationCenter.default.addObserver(
        forName: UIDevice.orientationDidChangeNotification,
        object: nil,
        queue: .main
      ) { [weak self] _ in
        // iOS 15: the interface follows the device (if allowed) after this
        // notification, at the end of its rotation animation (~0.3–0.4 s),
        // and nothing tells us when. Check now and again once it is over;
        // emitIfChanged sends only real changes.
        for delay in [0.0, 0.5, 1.0] {
          DispatchQueue.main.asyncAfter(deadline: .now() + delay) { self?.emitIfChanged() }
        }
      }
    }
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    geometryObservation?.invalidate()
    geometryObservation = nil
    if let observer = deviceObserver {
      NotificationCenter.default.removeObserver(observer)
      UIDevice.current.endGeneratingDeviceOrientationNotifications()
      deviceObserver = nil
    }
    sink = nil
    return nil
  }

  private func emitIfChanged() {
    guard let sink = sink, let turns = Self.quarterTurns(), turns != lastTurns else { return }
    lastTurns = turns
    sink(turns)
  }

  private static func windowScene() -> UIWindowScene? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    return scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
  }

  private static func quarterTurns() -> Int? {
    guard let scene = windowScene() else { return nil }
    let orientation: UIInterfaceOrientation
    if #available(iOS 16.0, *) {
      orientation = scene.effectiveGeometry.interfaceOrientation
    } else {
      orientation = scene.interfaceOrientation
    }
    switch orientation {
    case .portrait: return 0
    case .landscapeRight: return 1
    case .portraitUpsideDown: return 2
    case .landscapeLeft: return 3
    default: return nil
    }
  }
}
