import CloudKit
import Flutter
import UIKit

/// Shared wallets kept in iCloud with CloudKit sharing: no server of our own.
///
/// Every wallet is one record zone. The person who creates it keeps the zone
/// in their private database and shares the whole zone with a link
/// (CKShare, anyone with the link may read and write); people who accept the
/// link see it in their shared database. A zone holds:
///   - "Wallet": one record named "wallet" (name, currency, start balance);
///   - "Member": one record per person, named by their iCloud user id;
///   - "Entry": one record per income / expense, named by the transaction id;
///   - "Settle": one record per "we settled up" (money handed over directly).
///
/// Flutter talks to it over the money_counter/shared_wallets channel
/// (lib/services/shared_wallets.dart). Records travel as plain maps; dates
/// as milliseconds since 1970.
final class SharedWalletsPlugin: NSObject, FlutterPlugin {
  static let containerId = "iCloud.com.azentix.azixapp"
  static let zonePrefix = "wallet-"
  static var channel: FlutterMethodChannel?

  static var container: CKContainer { CKContainer(identifier: containerId) }

  static func register(with registrar: FlutterPluginRegistrar) {
    let ch = FlutterMethodChannel(
      name: "money_counter/shared_wallets", binaryMessenger: registrar.messenger())
    channel = ch
    registrar.addMethodCallDelegate(SharedWalletsPlugin(), channel: ch)
  }

  /// Tells Flutter to sync now (a share was accepted, etc.).
  static func notifyChanged() { send("changed", nil) }

  /// Calls Flutter; while its Dart side is not listening yet (the app was
  /// launched by the link and is still starting), tries again a bit later.
  static func send(_ method: String, _ args: Any?, attempt: Int = 0) {
    DispatchQueue.main.async {
      guard let ch = channel else {
        if attempt < 30 { retry(method, args, attempt) }
        return
      }
      ch.invokeMethod(method, arguments: args) { r in
        if (r as? NSObject) === FlutterMethodNotImplemented, attempt < 30 {
          retry(method, args, attempt)
        }
      }
    }
  }

  private static func retry(_ method: String, _ args: Any?, _ attempt: Int) {
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
      send(method, args, attempt: attempt + 1)
    }
  }

  /// Joins the wallet behind an iCloud share link the user opened, then
  /// tells Flutter which zone it is ("joined") or why it failed
  /// ("joinFailed").
  static func accept(_ metadata: CKShare.Metadata) {
    let zone = metadata.share.recordID.zoneID
    // Our own link (opened on a phone with the creator's Apple ID): the
    // wallet is already in our private database, there is nothing to accept.
    var isOwner = metadata.share.owner == metadata.share.currentUserParticipant
    if #available(iOS 16.0, *) { isOwner = isOwner || metadata.participantRole == .owner }
    if isOwner {
      send("joined", ["zone": zone.zoneName, "owner": CKCurrentUserDefaultName])
      return
    }
    // Joined before: already in our shared database.
    if metadata.participantStatus == .accepted {
      send("joined", ["zone": zone.zoneName, "owner": zone.ownerName])
      return
    }
    let op = CKAcceptSharesOperation(shareMetadatas: [metadata])
    op.qualityOfService = .userInitiated
    op.perShareResultBlock = { _, result in
      switch result {
      case .success:
        send("joined", ["zone": zone.zoneName, "owner": zone.ownerName])
      case .failure(let error):
        send("joinFailed", ["code": errorCode(error), "message": describe(error)])
      }
    }
    CKContainer(identifier: metadata.containerIdentifier).add(op)
  }

  /// Short text for the user and for us: iOS's own description + code.
  static func describe(_ error: Error) -> String {
    if let ck = error as? CKError {
      return "\(ck.localizedDescription) (CKError \(ck.code.rawValue))"
    }
    return error.localizedDescription
  }

  static func errorCode(_ error: Error) -> String {
    guard let ck = error as? CKError else { return "cloud" }
    switch ck.code {
    case .notAuthenticated: return "noAccount"
    case .networkUnavailable, .networkFailure, .serviceUnavailable,
      .requestRateLimited, .zoneBusy:
      return "offline"
    case .zoneNotFound, .userDeletedZone, .unknownItem: return "gone"
    case .quotaExceeded: return "quota"
    default: return "cloud"
    }
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    Task {
      do {
        let value = try await self.run(call.method, args)
        await MainActor.run { result(value) }
      } catch PluginError.notImplemented {
        await MainActor.run { result(FlutterMethodNotImplemented) }
      } catch {
        let code = Self.errorCode(error)
        await MainActor.run {
          result(FlutterError(code: code, message: "\(call.method): \(Self.describe(error))", details: nil))
        }
      }
    }
  }

  enum PluginError: Error { case notImplemented, badArguments }

  private var container: CKContainer { Self.container }

  private func run(_ method: String, _ a: [String: Any]) async throws -> Any? {
    switch method {
    case "status": return try await status()
    case "list": return try await list()
    case "create": return try await create(a)
    case "fetch": return try await fetch(a)
    case "save": return try await save(a)
    case "delete": return try await delete(a)
    case "invite": return try await invite(a)
    case "leave": return try await leave(a)
    default: throw PluginError.notImplemented
    }
  }

  // MARK: - Account

  /// {available, userId}: whether iCloud is signed in, and who we are.
  private func status() async throws -> [String: Any] {
    let s = try await container.accountStatus()
    guard s == .available else { return ["available": false] }
    let id = try await container.userRecordID()
    return ["available": true, "userId": id.recordName]
  }

  // MARK: - Wallets

  /// Every wallet we can see: our own and the ones shared with us.
  private func list() async throws -> [[String: Any]] {
    var out: [[String: Any]] = []
    for db in [container.privateCloudDatabase, container.sharedCloudDatabase] {
      for zone in try await db.allRecordZones()
      where zone.zoneID.zoneName.hasPrefix(Self.zonePrefix) {
        out.append(["zone": zone.zoneID.zoneName, "owner": zone.zoneID.ownerName])
      }
    }
    return out
  }

  private func zoneID(_ a: [String: Any]) throws -> CKRecordZone.ID {
    guard let zone = a["zone"] as? String else { throw PluginError.badArguments }
    let owner = a["owner"] as? String ?? CKCurrentUserDefaultName
    return CKRecordZone.ID(zoneName: zone, ownerName: owner)
  }

  /// Own zones are in the private database, everyone else's in the shared.
  private func database(for zone: CKRecordZone.ID) -> CKDatabase {
    zone.ownerName == CKCurrentUserDefaultName
      ? container.privateCloudDatabase : container.sharedCloudDatabase
  }

  /// New zone with its Wallet record and our Member record.
  private func create(_ a: [String: Any]) async throws -> String {
    guard let zone = a["zone"] as? String,
      let wallet = a["wallet"] as? [String: Any],
      let member = a["member"] as? [String: Any],
      let memberId = member["id"] as? String
    else { throw PluginError.badArguments }
    let db = container.privateCloudDatabase
    let z = CKRecordZone(zoneName: zone)
    try Self.check(try await db.modifyRecordZones(saving: [z], deleting: []).saveResults)
    let records = [
      Self.record("Wallet", "wallet", wallet, z.zoneID),
      Self.record("Member", memberId, member, z.zoneID),
    ]
    try Self.check(
      try await db.modifyRecords(
        saving: records, deleting: [], savePolicy: .changedKeys, atomically: true
      ).saveResults)
    return CKCurrentUserDefaultName
  }

  /// Everything in one wallet's zone: {wallet, members, entries, settles}.
  private func fetch(_ a: [String: Any]) async throws -> [String: Any] {
    let id = try zoneID(a)
    let db = database(for: id)
    var token: CKServerChangeToken?
    var records: [CKRecord] = []
    while true {
      let page = try await db.recordZoneChanges(inZoneWith: id, since: token)
      for (_, r) in page.modificationResultsByID {
        if case .success(let m) = r { records.append(m.record) }
      }
      token = page.changeToken
      if !page.moreComing { break }
    }
    var out: [String: Any] = ["members": [], "entries": [], "settles": []]
    var members: [[String: Any]] = [], entries: [[String: Any]] = []
    var settles: [[String: Any]] = []
    for r in records {
      switch r.recordType {
      case "Wallet": out["wallet"] = Self.fields(r)
      case "Member": members.append(Self.fields(r))
      case "Entry": entries.append(Self.fields(r))
      case "Settle": settles.append(Self.fields(r))
      default: break
      }
    }
    out["members"] = members
    out["entries"] = entries
    out["settles"] = settles
    if let share = records.first(where: { $0 is CKShare }) as? CKShare {
      out["shareUrl"] = share.url?.absoluteString
    }
    return out
  }

  /// Creates or overwrites one record: {zone, owner, type, id, fields}.
  /// Only the fields sent are written (an empty string clears a text).
  private func save(_ a: [String: Any]) async throws -> Any? {
    let zone = try zoneID(a)
    guard let type = a["type"] as? String, let id = a["id"] as? String,
      let fields = a["fields"] as? [String: Any]
    else { throw PluginError.badArguments }
    try Self.check(
      try await database(for: zone).modifyRecords(
        saving: [Self.record(type, id, fields, zone)], deleting: [],
        savePolicy: .changedKeys
      ).saveResults)
    return nil
  }

  private func delete(_ a: [String: Any]) async throws -> Any? {
    let zone = try zoneID(a)
    guard let id = a["id"] as? String else { throw PluginError.badArguments }
    do {
      try Self.check(
        try await database(for: zone).modifyRecords(
          saving: [], deleting: [CKRecord.ID(recordName: Self.recordName(id), zoneID: zone)]
        ).deleteResults)
    } catch let e as CKError where e.code == .unknownItem {
      // Already gone.
    }
    return nil
  }

  /// Makes (once) the zone's share link and opens the iOS share sheet
  /// with it. Returns the link.
  private func invite(_ a: [String: Any]) async throws -> String? {
    let zone = try zoneID(a)
    let db = database(for: zone)
    let shareID = CKRecord.ID(recordName: CKRecordNameZoneWideShare, zoneID: zone)
    var share: CKShare
    do {
      guard let existing = try await db.record(for: shareID) as? CKShare else {
        throw CKError(.unknownItem)
      }
      share = existing
    } catch let e as CKError where e.code == .unknownItem {
      share = CKShare(recordZoneID: zone)
    }
    share[CKShare.SystemFieldKey.title] = (a["title"] as? String) ?? "Azix"
    share.publicPermission = .readWrite
    let saved = try await db.modifyRecords(
      saving: [share], deleting: [], savePolicy: .changedKeys)
    try Self.check(saved.saveResults)
    if case .success(let r)? = saved.saveResults[shareID], let s = r as? CKShare {
      share = s
    }
    guard let url = share.url else { return nil }
    let text = a["message"] as? String
    await MainActor.run { Self.presentShareSheet(text: text, url: url) }
    return url.absoluteString
  }

  /// Owner: deletes the wallet for everyone. Others: leave it.
  private func leave(_ a: [String: Any]) async throws -> Any? {
    let zone = try zoneID(a)
    do {
      if zone.ownerName == CKCurrentUserDefaultName {
        try Self.check(
          try await container.privateCloudDatabase.modifyRecordZones(
            saving: [], deleting: [zone]
          ).deleteResults)
      } else {
        // Deleting the share from the shared database removes us from it.
        let shareID = CKRecord.ID(recordName: CKRecordNameZoneWideShare, zoneID: zone)
        try Self.check(
          try await container.sharedCloudDatabase.modifyRecords(
            saving: [], deleting: [shareID]
          ).deleteResults)
      }
    } catch let e as CKError where e.code == .zoneNotFound || e.code == .unknownItem {
      // Already gone.
    }
    return nil
  }

  /// CloudKit reports a failed record or zone in the results, not by
  /// throwing: throws the first such error. (atomically: the others then
  /// fail with batchRequestFailed, so the real cause is preferred.)
  private static func check<K, V>(_ results: [K: Result<V, Error>]) throws {
    var first: Error?
    for (_, r) in results {
      guard case .failure(let e) = r else { continue }
      if (e as? CKError)?.code != .batchRequestFailed { throw e }
      first = first ?? e
    }
    if let first { throw first }
  }

  // MARK: - Records <-> maps

  /// CloudKit refuses record names that start with "_", and iCloud user ids
  /// (the names of Member records) do: such names get "uid" in front.
  /// Other ids are uuids and never start so.
  static func recordName(_ id: String) -> String { id.hasPrefix("_") ? "uid" + id : id }

  static func appId(_ name: String) -> String {
    name.hasPrefix("uid_") ? String(name.dropFirst(3)) : name
  }

  private static func record(
    _ type: String, _ id: String, _ fields: [String: Any], _ zone: CKRecordZone.ID
  ) -> CKRecord {
    let r = CKRecord(
      recordType: type, recordID: CKRecord.ID(recordName: recordName(id), zoneID: zone))
    for (k, v) in fields {
      switch v {
      case let s as String: r[k] = s as CKRecordValue
      case let b as Bool: r[k] = (b ? 1 : 0) as CKRecordValue
      case let n as NSNumber: r[k] = n.int64Value as CKRecordValue
      default: break
      }
    }
    // Dates come as milliseconds in fields ending with "At".
    for (k, v) in fields where k.hasSuffix("At") {
      if let n = v as? NSNumber {
        r[k] = Date(timeIntervalSince1970: n.doubleValue / 1000) as CKRecordValue
      }
    }
    return r
  }

  private static func fields(_ r: CKRecord) -> [String: Any] {
    var out: [String: Any] = ["id": appId(r.recordID.recordName)]
    for k in r.allKeys() where k != "id" {
      switch r[k] {
      case let s as String: out[k] = s
      case let d as Date: out[k] = Int64(d.timeIntervalSince1970 * 1000)
      case let n as NSNumber: out[k] = n.int64Value
      default: break
      }
    }
    return out
  }

  // MARK: - UI

  @MainActor private static func presentShareSheet(text: String?, url: URL) {
    let scene = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .first { $0.activationState == .foregroundActive }
    guard var top = scene?.windows.first(where: \.isKeyWindow)?.rootViewController else {
      return
    }
    while let next = top.presentedViewController { top = next }
    let items: [Any] = text.map { ["\($0)\n\(url.absoluteString)"] } ?? [url]
    let sheet = UIActivityViewController(activityItems: items, applicationActivities: nil)
    sheet.popoverPresentationController?.sourceView = top.view
    top.present(sheet, animated: true)
  }
}
