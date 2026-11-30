import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let channelName = "com.example.rice_weight_manager/share"
  private var shareChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SharePlugin") else {
      return
    }

    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: registrar.messenger())
    shareChannel = channel

    channel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
      DispatchQueue.main.async {
        guard let self else {
          result(FlutterError(code: "DEALLOCATED", message: "AppDelegate unavailable", details: nil))
          return
        }

        switch call.method {
        case "shareText":
          guard let args = call.arguments as? [String: Any],
                let text = args["text"] as? String else {
            result(FlutterError(code: "INVALID_ARGS", message: "text is required", details: nil))
            return
          }
          let subject = args["subject"] as? String
          self.presentShareSheet(text: text, subject: subject, result: result)

        case "shareApp":
          let appMessage = "Rice Weight Manager App - 100% Offline Rice Harvest & Sack Weighing. Developed by Roeurn Rors. Visit https://roeurn-rors.vercel.app/"
          self.presentShareSheet(text: appMessage, subject: "Rice Weight Manager", result: result)

        case "openUrl":
          guard let args = call.arguments as? [String: Any],
                let urlString = args["url"] as? String,
                let url = URL(string: urlString) else {
            result(FlutterError(code: "INVALID_URL", message: "Invalid URL string", details: nil))
            return
          }
          UIApplication.shared.open(url, options: [:]) { success in
            result(success)
          }

        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }

  private func presentShareSheet(text: String, subject: String?, result: @escaping FlutterResult) {
    guard let presenter = topViewController() else {
      result(FlutterError(code: "NO_WINDOW", message: "Cannot find root view controller", details: nil))
      return
    }

    let itemSource = ShareTextItemSource(text: text, subject: subject)
    let activityVC = UIActivityViewController(activityItems: [itemSource], applicationActivities: nil)

    if let popover = activityVC.popoverPresentationController {
      popover.sourceView = presenter.view
      popover.sourceRect = CGRect(
        x: presenter.view.bounds.midX,
        y: presenter.view.bounds.midY,
        width: 0,
        height: 0
      )
      popover.permittedArrowDirections = []
    }

    presenter.present(activityVC, animated: true) {
      result(true)
    }
  }

  private func topViewController() -> UIViewController? {
    let windowScenes = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .filter { $0.activationState == .foregroundActive || $0.activationState == .foregroundInactive }

    let keyWindow = windowScenes
      .flatMap { $0.windows }
      .first(where: { $0.isKeyWindow }) ?? windowScenes.flatMap { $0.windows }.first

    var top = keyWindow?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }
}

private final class ShareTextItemSource: NSObject, UIActivityItemSource {
  private let text: String
  private let subject: String?

  init(text: String, subject: String?) {
    self.text = text
    self.subject = subject
  }

  func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any {
    return text
  }

  func activityViewController(
    _ activityViewController: UIActivityViewController,
    itemForActivityType activityType: UIActivity.ActivityType?
  ) -> Any? {
    return text
  }

  func activityViewController(
    _ activityViewController: UIActivityViewController,
    subjectForActivityType activityType: UIActivity.ActivityType?
  ) -> String {
    return subject ?? ""
  }
}
