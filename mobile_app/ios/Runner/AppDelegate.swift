import CoreLocation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate, CLLocationManagerDelegate {
  private var locationManager: CLLocationManager?
  private var pendingLocationResult: FlutterResult?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let controller = window?.rootViewController as? FlutterViewController
    if let messenger = controller?.binaryMessenger {
      let channel = FlutterMethodChannel(name: "com.goldenhour/platform", binaryMessenger: messenger)
      channel.setMethodCallHandler { [weak self] call, result in
        switch call.method {
        case "launchUrl":
          if let args = call.arguments as? [String: Any],
             let urlStr = args["url"] as? String,
             let url = URL(string: urlStr) {
            UIApplication.shared.open(url, options: [:]) { success in
              result(success)
            }
          } else {
            result(false)
          }
        case "getAppDataDir":
          let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
          result(docs?.path)
        case "getCurrentLocation":
          self?.handleGetLocation(result: result)
        case "startVoiceRecognition":
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }

  private func handleGetLocation(result: @escaping FlutterResult) {
    let manager = CLLocationManager()
    locationManager = manager
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyBest

    let status = manager.authorizationStatus
    if status == .notDetermined {
      pendingLocationResult = result
      manager.requestWhenInUseAuthorization()
    } else if status == .authorizedWhenInUse || status == .authorizedAlways {
      if let loc = manager.location {
        result(["lat": loc.coordinate.latitude, "lng": loc.coordinate.longitude])
      } else {
        pendingLocationResult = result
        manager.requestLocation()
      }
    } else {
      result(nil)
    }
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    guard let pending = pendingLocationResult else { return }
    let status = manager.authorizationStatus
    if status == .authorizedWhenInUse || status == .authorizedAlways {
      manager.requestLocation()
    } else if status != .notDetermined {
      pendingLocationResult = nil
      pending(nil)
    }
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard let pending = pendingLocationResult else { return }
    pendingLocationResult = nil
    if let loc = locations.last {
      pending(["lat": loc.coordinate.latitude, "lng": loc.coordinate.longitude])
    } else {
      pending(nil)
    }
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    guard let pending = pendingLocationResult else { return }
    pendingLocationResult = nil
    pending(nil)
  }
}
