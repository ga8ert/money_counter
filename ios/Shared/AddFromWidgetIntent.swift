import AppIntents
import Foundation

#if canImport(app_links)
  import app_links
#endif

/// Small-widget buttons. A small widget can't use Link and OpenURLIntent
/// doesn't open a custom-scheme URL from there, so the button runs this
/// intent: it opens the app (openAppWhenRun) and, inside the app process,
/// hands the same moneycounter:// link to app_links as a tap on a Link would.
///
/// Compiled into both targets: the widget needs the type for the button, the
/// app needs it to perform it.
@available(iOS 17.0, *)
struct AddFromWidgetIntent: AppIntent {
  static let title: LocalizedStringResource = "Add transaction"
  static let openAppWhenRun = true
  static let isDiscoverable = false

  @Parameter(title: "Type")
  var type: String

  init() {}

  init(type: String) {
    self.type = type
  }

  @MainActor
  func perform() async throws -> some IntentResult {
    #if canImport(app_links)
      if let url = URL(string: "moneycounter://add?type=\(type)") {
        AppLinks.shared.handleLink(url: url)
      }
    #endif
    return .result()
  }
}
