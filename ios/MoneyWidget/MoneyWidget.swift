import AppIntents
import SwiftUI
import WidgetKit

// Home-screen and Lock Screen widgets. The app writes everything already
// formatted (amounts, labels in the app language, category colours) as one
// JSON string into the shared App Group; the widget only draws it.

private let appGroup = "group.com.azentix.azix.shared"
private let dataKey = "widget_data"

// MARK: - Data

struct RecentTx: Decodable, Hashable {
  let title: String
  let sub: String
  let amount: String
  let color: String  // #RRGGBB
}

/// Monthly budget figures as of [day]; the widget works out what can be
/// spent on the day it is shown (also after midnight, without the app).
struct SafeData: Decodable {
  var label = "Safe to spend today"
  var overLabel = "Over today's budget"
  var budget = 0  // minor units of the main currency
  var spentMonth = 0  // this month up to and including [day]
  var spentToday = 0  // on [day]
  var day = ""  // yyyy-MM-dd
  var currency = "EUR"
  var locale = "en"

  /// What is left for [date] (minor units, below zero when over).
  func today(at date: Date) -> Int {
    let cal = Calendar.current
    let f = DateFormatter()
    f.calendar = cal
    f.dateFormat = "yyyy-MM-dd"
    let saved = f.date(from: day) ?? date
    var before = 0, onDay = 0
    if cal.isDate(saved, equalTo: date, toGranularity: .month) {
      if cal.isDate(saved, inSameDayAs: date) {
        before = spentMonth - spentToday
        onDay = spentToday
      } else {
        before = spentMonth  // a later day: nothing spent on it yet
      }
    }
    let daysInMonth = cal.range(of: .day, in: .month, for: date)?.count ?? 30
    let daysLeft = max(1, daysInMonth - cal.component(.day, from: date) + 1)
    let perDay = Int((Double(budget - before) / Double(daysLeft)).rounded(.down))
    return perDay - onDay
  }

  func format(_ minor: Int) -> String {
    let f = NumberFormatter()
    f.numberStyle = .currency
    f.locale = Locale(identifier: locale)
    f.currencyCode = currency
    f.maximumFractionDigits = 0
    let s = f.string(from: NSNumber(value: Double(abs(minor)) / 100)) ?? "\(abs(minor) / 100)"
    return minor < 0 ? "−" + s : s
  }
}

struct WidgetData: Decodable {
  var theme: String?  // "light" / "dark" chosen in the app; nil = phone
  var safe: SafeData?  // nil = no budget set
  var balanceLabel = "Total balance"
  var balance = "—"
  var month = ""
  var income = ""
  var expense = ""
  var incomeLabel = "Income"
  var expenseLabel = "Expense"
  var recentLabel = "History"
  var empty = "No transactions yet"
  var recent: [RecentTx] = []

  static func load() -> WidgetData {
    guard
      let json = UserDefaults(suiteName: appGroup)?.string(forKey: dataKey),
      let data = json.data(using: .utf8),
      let decoded = try? JSONDecoder().decode(WidgetData.self, from: data)
    else { return WidgetData() }
    return decoded
  }

  static let preview: WidgetData = {
    var d = WidgetData()
    d.balance = "₴12 480"
    d.month = "December"
    d.income = "+₴25 000"
    d.expense = "−₴8 320"
    d.recent = [
      RecentTx(title: "Food", sub: "Card · 4 Dec", amount: "−₴420", color: "#E57373"),
      RecentTx(title: "Salary", sub: "Card · 1 Dec", amount: "+₴25 000", color: "#81C784"),
    ]
    return d
  }()
}

// MARK: - Timeline

/// What a widget shows as its big figure; each placed widget picks its own
/// (long press → Edit Widget).
enum HeroKind: String, AppEnum {
  case budget, balance

  static let typeDisplayRepresentation: TypeDisplayRepresentation = "Show"
  static let caseDisplayRepresentations: [HeroKind: DisplayRepresentation] = [
    .budget: "Daily budget",
    .balance: "Total balance",
  ]
}

struct MoneyWidgetConfig: WidgetConfigurationIntent {
  static let title: LocalizedStringResource = "Azix"
  static let description = IntentDescription("Choose what the widget shows.")

  @Parameter(title: "Show", default: .budget)
  var show: HeroKind

  init() {}
}

struct Entry: TimelineEntry {
  let date: Date
  let data: WidgetData
  var show: HeroKind = .budget

  /// The budget is the big figure (chosen, and a budget is set).
  var showsBudget: Bool { show == .budget && data.safe != nil }

  /// The big figure: safe to spend today, or the balance.
  var hero: (label: String, value: String) {
    guard showsBudget, let s = data.safe else { return (data.balanceLabel, data.balance) }
    let left = s.today(at: date)
    return (left < 0 ? s.overLabel : s.label, s.format(left))
  }
}

struct Provider: AppIntentTimelineProvider {
  func placeholder(in context: Context) -> Entry { Entry(date: .now, data: .preview) }

  func snapshot(for configuration: MoneyWidgetConfig, in context: Context) async -> Entry {
    Entry(date: .now, data: context.isPreview ? .preview : .load(), show: configuration.show)
  }

  // The app asks WidgetKit to reload whenever its data changes. With the
  // budget shown the figure also changes at midnight, so there is an entry
  // for it.
  func timeline(for configuration: MoneyWidgetConfig, in context: Context) async -> Timeline<Entry> {
    let now = Entry(date: .now, data: .load(), show: configuration.show)
    if now.showsBudget,
      let midnight = Calendar.current.nextDate(
        after: .now, matching: DateComponents(hour: 0, minute: 0), matchingPolicy: .nextTime)
    {
      return Timeline(
        entries: [now, Entry(date: midnight, data: now.data, show: now.show)], policy: .atEnd)
    }
    return Timeline(entries: [now], policy: .never)
  }
}

// MARK: - Look

private enum Links {
  static let home = URL(string: "moneycounter://home")!
  static let income = URL(string: "moneycounter://add?type=income")!
  static let expense = URL(string: "moneycounter://add?type=expense")!
}

/// Same black & white palette as the app.
struct Palette {
  let bg: Color
  let fg: Color
  let muted: Color
  let line: Color

  init(dark: Bool) {
    bg = dark ? Color(hex: "#0E0E0E") : .white
    fg = dark ? Color(hex: "#F2F2F2") : Color(hex: "#111111")
    muted = fg.opacity(0.55)
    line = fg.opacity(0.14)
  }
}

extension Color {
  init(hex: String) {
    let v = UInt64(hex.trimmingCharacters(in: CharacterSet(charactersIn: "#")), radix: 16) ?? 0x888888
    self.init(
      red: Double((v >> 16) & 0xFF) / 255,
      green: Double((v >> 8) & 0xFF) / 255,
      blue: Double(v & 0xFF) / 255
    )
  }
}

/// A pill that opens the app's add sheet. Medium/large use Link. A small
/// widget ignores Links, so there it is a button running AddFromWidgetIntent.
struct ActionPill: View {
  let title: String
  let symbol: String
  let url: URL
  let filled: Bool
  let p: Palette
  var compact = false  // small widget

  var body: some View {
    let label = HStack(spacing: 6) {
      Image(systemName: symbol).font(.system(size: compact ? 12 : 13, weight: .bold))
      Text(title).font(.system(size: compact ? 13 : 14, weight: .semibold)).lineLimit(1)
        .minimumScaleFactor(0.7)
    }
    .frame(maxWidth: .infinity)
    .frame(height: compact ? 34 : 38)
    .foregroundStyle(filled ? p.bg : p.fg)
    .background(Capsule().fill(filled ? p.fg : Color.clear))
    .overlay(Capsule().stroke(filled ? Color.clear : p.fg, lineWidth: 1.2))

    if compact {
      Button(intent: AddFromWidgetIntent(type: url.query?.contains("income") == true ? "income" : "expense")) {
        label
      }
      .buttonStyle(.plain)
    } else {
      Link(destination: url) { label }
    }
  }
}

struct BalanceBlock: View {
  let e: Entry
  let p: Palette
  var size: CGFloat = 26

  var body: some View {
    let hero = e.hero
    VStack(alignment: .leading, spacing: 2) {
      Text(hero.label).font(.system(size: 12)).foregroundStyle(p.muted).lineLimit(1)
      Text(hero.value)
        .font(.system(size: size, weight: .semibold, design: .rounded))
        .foregroundStyle(p.fg)
        .lineLimit(1)
        .minimumScaleFactor(0.45)
    }
  }
}

struct MonthLine: View {
  let e: Entry
  let p: Palette
  private var d: WidgetData { e.data }

  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      // The balance moves here when the big figure is the budget.
      if e.showsBudget {
        Text("\(d.balanceLabel): \(d.balance)").font(.system(size: 11))
          .foregroundStyle(p.muted).lineLimit(1).minimumScaleFactor(0.6)
      } else if !d.month.isEmpty {
        Text(d.month).font(.system(size: 11)).foregroundStyle(p.muted)
      }
      HStack(spacing: 10) {
        Text(d.income).foregroundStyle(p.muted)
        Text(d.expense).foregroundStyle(p.fg)
      }
      .font(.system(size: 13, weight: .medium))
      .lineLimit(1)
      .minimumScaleFactor(0.6)
    }
  }
}

// MARK: - Sizes

struct SmallView: View {
  let e: Entry
  let p: Palette
  private var d: WidgetData { e.data }

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      BalanceBlock(e: e, p: p, size: 24)
      Spacer(minLength: 6)
      VStack(spacing: 6) {
        ActionPill(title: d.incomeLabel, symbol: "plus", url: Links.income, filled: true, p: p, compact: true)
        ActionPill(title: d.expenseLabel, symbol: "minus", url: Links.expense, filled: false, p: p, compact: true)
      }
    }
  }
}

struct MediumView: View {
  let e: Entry
  let p: Palette
  private var d: WidgetData { e.data }

  var body: some View {
    HStack(spacing: 16) {
      VStack(alignment: .leading, spacing: 0) {
        BalanceBlock(e: e, p: p, size: 30)
        Spacer(minLength: 4)
        MonthLine(e: e, p: p)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      VStack(spacing: 8) {
        ActionPill(title: d.incomeLabel, symbol: "plus", url: Links.income, filled: true, p: p)
        ActionPill(title: d.expenseLabel, symbol: "minus", url: Links.expense, filled: false, p: p)
      }
      .frame(width: 132)
    }
  }
}

struct LargeView: View {
  let e: Entry
  let p: Palette
  private var d: WidgetData { e.data }

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack(alignment: .bottom) {
        BalanceBlock(e: e, p: p, size: 32)
        Spacer(minLength: 8)
        MonthLine(e: e, p: p).fixedSize()
      }
      HStack(spacing: 8) {
        ActionPill(title: d.incomeLabel, symbol: "plus", url: Links.income, filled: true, p: p)
        ActionPill(title: d.expenseLabel, symbol: "minus", url: Links.expense, filled: false, p: p)
      }
      Rectangle().fill(p.line).frame(height: 1)
      Text(d.recentLabel).font(.system(size: 12)).foregroundStyle(p.muted)
      if d.recent.isEmpty {
        Text(d.empty).font(.system(size: 13)).foregroundStyle(p.muted)
      }
      ForEach(d.recent.prefix(4), id: \.self) { t in
        HStack(spacing: 10) {
          Circle().fill(Color(hex: t.color)).frame(width: 8, height: 8)
          VStack(alignment: .leading, spacing: 1) {
            Text(t.title).font(.system(size: 14)).foregroundStyle(p.fg).lineLimit(1)
            Text(t.sub).font(.system(size: 11)).foregroundStyle(p.muted).lineLimit(1)
          }
          Spacer(minLength: 8)
          Text(t.amount).font(.system(size: 14, weight: .medium)).foregroundStyle(p.fg)
            .lineLimit(1)
        }
      }
      Spacer(minLength: 0)
    }
  }
}

// Lock Screen: system-tinted, so no own colours.
struct RectangularView: View {
  let e: Entry
  private var d: WidgetData { e.data }

  var body: some View {
    let hero = e.hero
    VStack(alignment: .leading, spacing: 1) {
      Text(hero.label).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
      Text(hero.value).font(.system(.title3, design: .rounded).weight(.semibold))
        .lineLimit(1).minimumScaleFactor(0.5)
      Text(e.showsBudget ? "\(d.balanceLabel): \(d.balance)" : "\(d.income)  \(d.expense)")
        .font(.caption2).lineLimit(1).minimumScaleFactor(0.6)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

struct CircularView: View {
  var body: some View {
    ZStack {
      AccessoryWidgetBackground()
      Image(systemName: "minus").font(.system(size: 22, weight: .semibold))
    }
  }
}

// MARK: - Widget

struct MoneyWidgetView: View {
  @Environment(\.widgetFamily) private var family
  @Environment(\.colorScheme) private var scheme
  let entry: Entry

  var body: some View {
    let d = entry.data
    let dark = d.theme == "dark" || (d.theme == nil && scheme == .dark)
    let p = Palette(dark: dark)

    Group {
      switch family {
      case .systemSmall: SmallView(e: entry, p: p)
      case .systemMedium: MediumView(e: entry, p: p)
      case .systemLarge, .systemExtraLarge: LargeView(e: entry, p: p)
      case .accessoryRectangular: RectangularView(e: entry)
      case .accessoryInline: Text(entry.hero.value)
      case .accessoryCircular: CircularView()
      @unknown default: SmallView(e: entry, p: p)
      }
    }
    .widgetURL(family == .accessoryCircular ? Links.expense : Links.home)
    .containerBackground(for: .widget) {
      if family.isLockScreen { Color.clear } else { p.bg }
    }
  }
}

private extension WidgetFamily {
  var isLockScreen: Bool {
    self == .accessoryRectangular || self == .accessoryInline || self == .accessoryCircular
  }
}

struct MoneyWidget: Widget {
  var body: some WidgetConfiguration {
    AppIntentConfiguration(kind: "MoneyWidget", intent: MoneyWidgetConfig.self, provider: Provider()) {
      entry in
      MoneyWidgetView(entry: entry)
    }
    .configurationDisplayName("Azix")
    .description("Balance, safe to spend today and quick add.")
    .supportedFamilies([
      .systemSmall, .systemMedium, .systemLarge,
      .accessoryRectangular, .accessoryInline, .accessoryCircular,
    ])
  }
}

@main
struct MoneyWidgetBundle: WidgetBundle {
  var body: some Widget { MoneyWidget() }
}
