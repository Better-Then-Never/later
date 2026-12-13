import Flutter
import UIKit
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
  // Shared links (later://profile/<uid>, later://capsule/<id>), handed to
  // AppLinkHandler over the channel Android uses too. A link that starts
  // the app is kept until the Dart side asks for it.
  private var linkChannel: FlutterMethodChannel?
  private var initialLink: String?
  private var dartListens = false

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // The key comes from ios/Flutter/Secrets.xcconfig (git-ignored) through
    // the GMSApiKey entry of Info.plist; it is never committed.
    if let key = Bundle.main.object(forInfoDictionaryKey: "GMSApiKey") as? String,
       !key.isEmpty {
      GMSServices.provideAPIKey(key)
    }
    GeneratedPluginRegistrant.register(with: self)
    if let url = launchOptions?[.url] as? URL, url.scheme == "later" {
      initialLink = url.absoluteString
    }
    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "later.app/deeplink",
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { [weak self] call, result in
        if call.method == "getInitialLink" {
          self?.dartListens = true
          result(self?.initialLink)
          self?.initialLink = nil
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
      linkChannel = channel
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    if url.scheme == "later" {
      if dartListens, let channel = linkChannel {
        channel.invokeMethod("handleDeepLink", arguments: url.absoluteString)
      } else {
        initialLink = url.absoluteString
      }
      return true
    }
    // Google sign-in and the other plugins.
    return super.application(app, open: url, options: options)
  }
}
