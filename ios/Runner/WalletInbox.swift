import AppIntents
import Flutter
import UIKit

/// Payments received from the Shortcuts automation, waiting for Flutter to
/// pick them up. Stored as JSON strings in UserDefaults so they survive the
/// app being killed between the payment and the next launch.
enum WalletInboxStore {
  private static let key = "wallet_inbox_v1"

  static func all() -> [String] {
    UserDefaults.standard.stringArray(forKey: key) ?? []
  }

  static func append(amount: String, merchant: String?, card: String?) {
    var item: [String: Any] = [
      "id": UUID().uuidString,
      "amount": amount,
      "receivedAt": ISO8601DateFormatter().string(from: Date()),
    ]
    if let merchant, !merchant.isEmpty { item["merchant"] = merchant }
    if let card, !card.isEmpty { item["card"] = card }
    guard
      let data = try? JSONSerialization.data(withJSONObject: item),
      let json = String(data: data, encoding: .utf8)
    else { return }
    var list = all()
    list.append(json)
    UserDefaults.standard.set(list, forKey: key)
  }

  /// Removes items Flutter has already saved, by id.
  static func remove(ids: Set<String>) {
    let kept = all().filter { json in
      guard
        let data = json.data(using: .utf8),
        let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
        let id = obj["id"] as? String
      else { return false }  // unreadable item: drop it
      return !ids.contains(id)
    }
    UserDefaults.standard.set(kept, forKey: key)
  }
}

/// Channel "money_counter/wallet_inbox":
///   peek -> [String]   all waiting items (JSON), nothing removed
///   ack(ids: [String]) remove items Flutter has stored
///   changed (native -> Flutter) a new item arrived while the app runs
class WalletInboxPlugin: NSObject, FlutterPlugin {
  private static var channel: FlutterMethodChannel?

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "money_counter/wallet_inbox",
      binaryMessenger: registrar.messenger()
    )
    registrar.addMethodCallDelegate(WalletInboxPlugin(), channel: channel)
    Self.channel = channel
  }

  static func notifyChanged() {
    channel?.invokeMethod("changed", arguments: nil)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "peek":
      result(WalletInboxStore.all())
    case "ack":
      let ids = (call.arguments as? [String: Any])?["ids"] as? [String] ?? []
      WalletInboxStore.remove(ids: Set(ids))
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}

/// Action shown in the Shortcuts app. The Wallet "Transaction" automation
/// runs it after each card payment; it works in the background, without
/// opening the app.
@available(iOS 16.0, *)
struct AddWalletPaymentIntent: AppIntent {
  static let title: LocalizedStringResource = "Add Wallet payment"
  static let description = IntentDescription(
    "Saves a card payment to Azix."
  )
  static let openAppWhenRun = false

  @Parameter(title: "Amount")
  var amount: String

  @Parameter(title: "Merchant")
  var merchant: String?

  @Parameter(title: "Card")
  var card: String?

  @MainActor
  func perform() async throws -> some IntentResult {
    WalletInboxStore.append(amount: amount, merchant: merchant, card: card)
    WalletInboxPlugin.notifyChanged()
    return .result()
  }
}
