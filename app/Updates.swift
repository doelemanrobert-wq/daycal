// The only part of DayCal that goes online: once a day it asks GitHub for the number of the latest version.
// It sends nothing about you or your Mac, and never downloads or installs anything. build.sh checks that no other file goes online.
import AppKit
import UserNotifications

final class Updates: NSObject, UNUserNotificationCenterDelegate {
  static let question = URL(string: "https://api.github.com/repos/doelemanrobert-wq/daycal/releases/latest")!, page = URL(string: "https://github.com/doelemanrobert-wq/daycal/releases/latest")!
  static let current = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
  static var on: Bool { get { Settings.get("checkUpdates") as? Bool ?? true } set { Settings.set("checkUpdates", newValue) } }
  /// the newer version, if there is one
  static var newer: String? { guard on, let v = Settings.get("latestVersion") as? String, isNewer(v, than: current) else { return nil }; return v }

  /// "v4.1" -> "4.1"; anything that is not a plain version number is ignored
  static func number(_ tag: String) -> String? { let v = tag.hasPrefix("v") ? String(tag.dropFirst()) : tag, p = v.split(separator: ".", omittingEmptySubsequences: false)
    return v.count < 16 && (1...4).contains(p.count) && p.allSatisfy { !$0.isEmpty && $0.allSatisfy { $0.isASCII && $0.isNumber } } ? v : nil }
  static func isNewer(_ a: String, than b: String) -> Bool { a.compare(b, options: .numeric) == .orderedDescending && !(b+".0").hasPrefix(a) }
  static func version(in data: Data) -> String? { ((try? JSONSerialization.jsonObject(with: data)) as? [String: Any])?["tag_name"].flatMap { $0 as? String }.flatMap(number) }

  /// due once a day; after a failed try, for instance without internet, again after an hour
  static func due(_ now: Date, tried: Date?, worked: Date?) -> Bool { func ago(_ d: Date?) -> Double { d.map { abs(now.timeIntervalSince($0)) } ?? .infinity }; return ago(worked) >= 86400 && ago(tried) >= 3600 }
  func checkIfDue() { guard dry == nil, Updates.on, Updates.due(Date(), tried: Settings.get("updateTried") as? Date, worked: Settings.get("updateChecked") as? Date) else { return }
    Settings.set("updateTried", Date()); Updates.ask { v in guard let v else { return }; Settings.set("updateChecked", Date()); Settings.set("latestVersion", v); self.tell() } }
  /// the one question; `done` gets the version number, or nil without internet or without a usable answer
  static func ask(_ done: @escaping (String?) -> Void) { let c = URLSessionConfiguration.ephemeral; c.timeoutIntervalForRequest = 20; c.httpShouldSetCookies = false; let s = URLSession(configuration: c)
    var q = URLRequest(url: question); q.setValue("DayCal", forHTTPHeaderField: "User-Agent"); q.setValue("en", forHTTPHeaderField: "Accept-Language")
    s.dataTask(with: q) { data, answer, _ in s.finishTasksAndInvalidate(); let v = (answer as? HTTPURLResponse)?.statusCode == 200 ? data.flatMap(version) : nil
      if CommandLine.arguments.contains("--update-test") { done(v) } else { DispatchQueue.main.async { done(v) } } }.resume() }
  /// one notification per version; the link stays in the menu
  func tell() { guard let v = Updates.newer, Settings.get("toldVersion") as? String != v else { return }; let n = UNUserNotificationCenter.current(); n.delegate = self
    n.requestAuthorization(options: [.alert]) { ok, _ in DispatchQueue.main.async { Settings.set("toldVersion", v); guard ok else { return }
      let m = UNMutableNotificationContent(); m.title = "DayCal \(v) is available"; m.body = "Click to open the download page."; n.add(UNNotificationRequest(identifier: "update", content: m, trigger: nil)) } } }
  func userNotificationCenter(_ c: UNUserNotificationCenter, didReceive r: UNNotificationResponse, withCompletionHandler done: @escaping () -> Void) { if r.actionIdentifier == UNNotificationDefaultActionIdentifier { open() }; done() }
  func userNotificationCenter(_ c: UNUserNotificationCenter, willPresent n: UNNotification, withCompletionHandler show: @escaping (UNNotificationPresentationOptions) -> Void) { show([.banner, .list]) }
  @objc func open() { NSWorkspace.shared.open(Updates.page) }
}
