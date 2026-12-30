// macOS can only set the wallpaper of the Space in view. This copies that setting to every other open Space.
// It uses macOS's own wallpaper settings file, which is undocumented: if anything looks unfamiliar it changes nothing,
// and the other Spaces are then updated when you switch to them.
import AppKit

enum Spaces {
  static let store = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/com.apple.wallpaper/Store/Index.plist")
  typealias Dict = [String: Any]

  /// all normal (not full-screen) Spaces that are open right now: Space id -> display id ("Main" when displays share Spaces)
  static func open() -> [String: String] {
    guard let h = dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight", RTLD_LAZY), let a = dlsym(h, "CGSMainConnectionID"), let b = dlsym(h, "CGSCopyManagedDisplaySpaces") else { return [:] }
    typealias Conn = @convention(c) () -> Int32; typealias Copy = @convention(c) (Int32) -> Unmanaged<CFArray>?
    let list = unsafeBitCast(b, to: Copy.self)(unsafeBitCast(a, to: Conn.self)())?.takeRetainedValue() as? [Dict] ?? []; var o: [String: String] = [:]
    for m in list { for s in m["Spaces"] as? [Dict] ?? [] where (s["type"] as? Int) == 0 { if let u = s["uuid"] as? String { o[u] = m["Display Identifier"] as? String ?? "Main" } } }
    return o }

  static func shows(_ part: Any?, _ url: URL) -> Bool {
    guard let d = (part as? Dict)?["Desktop"] as? Dict, let ch = (d["Content"] as? Dict)?["Choices"] as? [Dict], let raw = ch.first?["Configuration"] as? Data,
          let c = try? PropertyListSerialization.propertyList(from: raw, format: nil) as? Dict, let s = (c["url"] as? Dict)?["relative"] as? String else { return false }
    return URL(string: s)?.standardizedFileURL.path == url.standardizedFileURL.path }
  static func parts(_ space: Any?) -> [Any] { guard let s = space as? Dict else { return [] }; return [s["Default"]].compactMap { $0 } + Array((s["Displays"] as? Dict ?? [:]).values) }

  /// Pure function: returns the new settings, or nil if nothing has to change or not every image is in use yet.
  /// `images` holds one image per display, `main` is the display used where macOS names none.
  static func spread(_ root: Dict, _ images: [String: URL], main: String, to open: [String: String]) -> Dict? {
    guard var all = root["Spaces"] as? Dict, images[main] != nil else { return nil }
    var from: [URL: Dict] = [:]; for u in Set(images.values) { guard let f = open.keys.lazy.flatMap({ parts(all[$0]) }).first(where: { shows($0, u) }) as? Dict, f["Desktop"] != nil else { return nil }; from[u] = f }
    var changed = false
    func apply(_ old: Any?, _ u: URL) -> Any { if let o = old, shows(o, u) { return o }; changed = true; let f = from[u]!
      var n = old as? Dict ?? [:]; n["Desktop"] = f["Desktop"]; if n["Idle"] == nil { n["Idle"] = n["Linked"] ?? f["Idle"] }; n["Linked"] = nil; n["Type"] = "individual"; return n }
    for (id, display) in open { let own = images[display] ?? images[main]!; var s = all[id] as? Dict ?? [:]; s["Default"] = apply(s["Default"], own)
      var d = s["Displays"] as? Dict ?? [:]; for (k, v) in d { d[k] = apply(v, images[k] ?? own) }; s["Displays"] = d; all[id] = s }
    if !changed { return nil }; var r = root; r["Spaces"] = all; return r }

  static func load(_ u: URL = store) -> Dict? { (try? Data(contentsOf: u)).flatMap { try? PropertyListSerialization.propertyList(from: $0, format: nil) as? Dict } }

  static var job = 0
  static func update(_ images: [String: URL], main: String, wanted: @escaping () -> Bool) { job += 1; attempt(images, main, job, 12, wanted) }
  private static func attempt(_ images: [String: URL], _ main: String, _ mine: Int, _ left: Int, _ wanted: @escaping () -> Bool) {
    // macOS saves the setting a moment after it is made, so wait for it (at most 6 seconds)
    DispatchQueue.main.asyncAfter(deadline: .now()+0.5) { guard mine == job, wanted() else { return }; let ids = open(); guard ids.count > 1, let root = load() else { return }
      let seen = ids.keys.flatMap { parts((root["Spaces"] as? Dict)?[$0]) }
      guard Set(images.values).allSatisfy({ u in seen.contains { shows($0, u) } }) else { if left > 0 { attempt(images, main, mine, left-1, wanted) }; return }
      guard let new = spread(root, images, main: main, to: ids), let data = try? PropertyListSerialization.data(fromPropertyList: new, format: .binary, options: 0) else { return }
      guard remember(root) else { return }   // never replace a wallpaper that was not remembered
      let safe = folder
      try? FileManager.default.createDirectory(at: safe, withIntermediateDirectories: true); let copy = safe.appendingPathComponent("wallpaper-settings-before.plist")
      if !FileManager.default.fileExists(atPath: copy.path) { do { try FileManager.default.copyItem(at: store, to: copy) } catch { return } }   // no backup, no change
      guard (try? data.write(to: store, options: .atomic)) != nil else { return }
      let k = Process(); k.executableURL = URL(fileURLWithPath: "/usr/bin/killall"); k.arguments = ["-KILL", "WallpaperAgent"]; try? k.run() } }   // macOS restarts it at once with the new settings
}
