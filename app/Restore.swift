// Remembers the wallpapers the user chose, per Space and display, and puts them back.
import AppKit

extension Spaces {
  static let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("DayCal")
  /// DayCal was called Daily Wallpaper 2027 up to version 2.3
  static let oldFolder = folder.deletingLastPathComponent().appendingPathComponent("Daily Wallpaper 2027"), oldID = "local.daisy.daily-wallpaper-2027"
  /// takes over the remembered wallpapers of the old app; nothing is removed or overwritten
  static func takeOver(from a: URL = oldFolder, to b: URL = folder) { let fm = FileManager.default; try? fm.createDirectory(at: b, withIntermediateDirectories: true)
    for n in ["your-wallpapers.plist", "wallpaper-settings-before.plist"] where !fm.fileExists(atPath: b.appendingPathComponent(n).path) { try? fm.copyItem(at: a.appendingPathComponent(n), to: b.appendingPathComponent(n)) } }
  static let savedFile = folder.appendingPathComponent("your-wallpapers.plist")

  static func image(_ part: Any?) -> URL? {
    let d = part as? Dict
    guard let b = (d?["Desktop"] ?? d?["Linked"]) as? Dict, let ch = (b["Content"] as? Dict)?["Choices"] as? [Dict], let raw = ch.first?["Configuration"] as? Data,
          let c = try? PropertyListSerialization.propertyList(from: raw, format: nil) as? Dict, let s = (c["url"] as? Dict)?["relative"] as? String else { return nil }
    return URL(string: s) }
  static func isOurs(_ u: URL?) -> Bool { guard let s = u?.path else { return false }; return s.contains("Application Support/DayCal/Drawn/") || s.contains("Daily Wallpaper 2027.app/Contents/Resources/Wallpapers") || s.contains("Application Support/Daily Wallpaper 2027/Drawn/") }
  static func hasDesktop(_ p: Any) -> Bool { let d = p as? Dict; return d?["Desktop"] != nil || d?["Linked"] != nil }

  /// Visits every wallpaper setting in the file: general, per display, per Space, and per display within a Space.
  static func visit(_ root: Dict, _ f: (String, Any) -> Any) -> Dict { var r = root
    func displays(_ d: Any?, _ pre: String) -> Dict? { guard let d = d as? Dict else { return nil }; var o = d; for (k, v) in d { o[k] = f(pre+k, v) }; return o }
    for k in ["AllSpacesAndDisplays", "SystemDefault"] { if let v = r[k] { r[k] = f(k, v) } }
    if let d = displays(r["Displays"], "display/") { r["Displays"] = d }
    if var all = r["Spaces"] as? Dict { for (id, v) in all { guard var s = v as? Dict else { continue }
        if let x = s["Default"] { s["Default"] = f("space/\(id)/default", x) }
        if let d = displays(s["Displays"], "space/\(id)/display/") { s["Displays"] = d }; all[id] = s }; r["Spaces"] = all }
    return r }

  /// everything that is the user's own choice in `root`, added to what was remembered earlier
  static func merged(_ root: Dict, into old: Dict) -> Dict { var o = old; _ = visit(root) { k, v in if hasDesktop(v) && !isOurs(image(v)) { o[k] = v }; return v }; return o }
  static func remember(_ root: Dict? = load()) -> Bool { guard let root else { return false }
    let new = merged(root, into: load(savedFile) ?? [:]); guard !new.isEmpty, let data = try? PropertyListSerialization.data(fromPropertyList: new, format: .binary, options: 0) else { return false }
    try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true); return (try? data.write(to: savedFile, options: .atomic)) != nil }

  static func lastSet(_ p: Any) -> Date { let d = p as? Dict; return ((d?["Desktop"] ?? d?["Linked"]) as? Dict)?["LastSet"] as? Date ?? .distantPast }
  /// Pure function: replaces only wallpapers that came from this app. A wallpaper the user picked since then stays.
  static func restored(_ root: Dict, _ saved: Dict) -> Dict? {
    let mine = merged(root, into: saved), newest = mine.max { lastSet($0.value) < lastSet($1.value) }?.value; var changed = false, missing = false
    let r = visit(root) { k, v in guard isOurs(image(v)) else { return v }
      guard let s = (saved[k] ?? newest) as? Dict else { missing = true; return v }; changed = true
      guard let desk = s["Desktop"], let now = v as? Dict, now["Linked"] == nil else { return s }
      var n = now; n["Desktop"] = desk; return n }   // leaves the screen saver as it is
    return changed && !missing ? r : nil }

  static func oursOnScreen() -> [NSScreen] { NSScreen.screens.filter { isOurs(NSWorkspace.shared.desktopImageURL(for: $0)) } }
  static func anythingToRestore() -> Bool { if !oursOnScreen().isEmpty { return true }; guard let root = load() else { return false }; var ours = false; _ = visit(root) { _, v in if isOurs(image(v)) { ours = true }; return v }; return ours }

  static func restore(_ done: @escaping (Bool) -> Void) { job += 1   // stops an update that is still waiting
    let saved = load(savedFile) ?? [:]; guard let root = load() else { return done(false) }
    let newest = merged(root, into: saved).max { lastSet($0.value) < lastSet($1.value) }.flatMap { image($0.value) }
    if let new = restored(root, saved) {
      guard let data = try? PropertyListSerialization.data(fromPropertyList: new, format: .binary, options: 0), (try? data.write(to: store, options: .atomic)) != nil else { return done(false) }
      let k = Process(); k.executableURL = URL(fileURLWithPath: "/usr/bin/killall"); k.arguments = ["-KILL", "WallpaperAgent"]; try? k.run(); k.waitUntilExit() }
    // check what is really on screen, and set it the official way if it did not change
    DispatchQueue.main.asyncAfter(deadline: .now()+2) {
      for s in oursOnScreen() { if let u = newest { try? NSWorkspace.shared.setDesktopImageURL(u, for: s, options: [.imageScaling: NSImageScaling.scaleProportionallyUpOrDown.rawValue, .allowClipping: true]) } }
      DispatchQueue.main.asyncAfter(deadline: .now()+0.5) { done(oursOnScreen().isEmpty) } } }
}
