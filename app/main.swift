// DayCal, a calendar daily wallpaper app: sets the wallpaper of the day from the menu bar.
import AppKit
import ServiceManagement
import UserNotifications

let cal: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = .autoupdatingCurrent; return c }()
func nextMidnight(after d: Date) -> Date { cal.nextDate(after: d, matching: DateComponents(hour: 0, minute: 0, second: 0), matchingPolicy: .nextTime)! }

here = Bundle.main.resourceURL!

/// the clock, and a dry run for the tests: nothing is set and no preference is saved
var now: () -> Date = { Date() }
var dry: (on: Bool, set: [String])? = nil
/// the user's choices; during a dry run they only live in memory
enum Settings { static var memory: [String: Any] = [:]
  static func get(_ k: String) -> Any? { dry != nil ? memory[k] : UserDefaults.standard.object(forKey: k) }
  static func set(_ k: String, _ v: Any?) { if dry != nil { memory[k] = v } else { UserDefaults.standard.set(v, forKey: k) } } }

final class App: NSObject, NSApplicationDelegate, NSMenuDelegate {
  let item = NSStatusBar.system.statusItem(withLength: dry == nil ? NSStatusItem.squareLength : 0), updates = Updates()
  var timer: Timer?, watch: NSKeyValueObservation?, problem: String?
  /// 0 follows the Mac, 1 always light, 2 always dark
  var style: Int { get { Settings.get("style") as? Int ?? 0 } set { Settings.set("style", newValue) } }
  /// parts of the wallpaper the user can hide
  func visible(_ key: String) -> Bool { Settings.get(key) as? Bool ?? true }
  var chosen: Words { get { (Settings.get("words") as? String).flatMap(Words.init) ?? .quotes } set { if newValue == .none, chosen != .none { Settings.set("lastWords", chosen.rawValue) }; Settings.set("words", newValue.rawValue) } }
  var fontIndex: Int { faces.firstIndex { $0.name == Settings.get("font") as? String } ?? 0 }
  /// the random number of this Mac, made once: it decides what every day looks like
  var mac: UInt64 { if let m = (Settings.get("mac") as? String).flatMap({ UInt64($0, radix: 16) }) { return m }; let m = UInt64.random(in: 1...UInt64.max); Settings.set("mac", String(m, radix: 16)); return m }
  /// how often today was made anew; starts at 0 every day
  var again: Int { get { let v = Settings.get("again") as? [String: Int]; return v?[Painter.key(now())] ?? 0 } set { Settings.set("again", [Painter.key(now()): max(0, newValue)]) } }
  var look: Look { var l = Look(); l.dark = night; l.day = visible("showDay"); l.date = visible("showDate"); l.count = visible("showCount"); l.words = chosen; l.font = fontIndex; l.again = again; l.mac = mac; return l }
  var night: Bool { style == 0 ? NSApp.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua : style == 2 }
  var on: Bool { get { dry?.on ?? UserDefaults.standard.bool(forKey: "enabled") } set { if dry != nil { dry!.on = newValue } else { UserDefaults.standard.set(newValue, forKey: "enabled") } } }

  func applicationDidFinishLaunching(_ n: Notification) {
    if dry == nil { let u = UserDefaults.standard
      // the app this one replaces: stop it, so they do not both set the wallpaper, and take over its settings
      for a in NSRunningApplication.runningApplications(withBundleIdentifier: Spaces.oldID) { a.forceTerminate() }
      if !u.bool(forKey: "tookOver") { Spaces.takeOver(); let old = UserDefaults(suiteName: Spaces.oldID)
        for k in ["enabled", "style", "showCount", "showQuote"] where u.object(forKey: k) == nil { if let v = old?.object(forKey: k) { u.set(v, forKey: k) } }; u.set(true, forKey: "tookOver") }
      u.register(defaults: ["enabled": true]); UNUserNotificationCenter.current().delegate = updates }
    App.modernize()
    let menu = NSMenu(); menu.delegate = self; menu.autoenablesItems = false; item.menu = menu
    let ws = NSWorkspace.shared.notificationCenter
    for name in [NSWorkspace.didWakeNotification, NSWorkspace.screensDidWakeNotification, NSWorkspace.sessionDidBecomeActiveNotification] { ws.addObserver(self, selector: #selector(refresh), name: name, object: nil) }
    ws.addObserver(self, selector: #selector(spaceChanged), name: NSWorkspace.activeSpaceDidChangeNotification, object: nil)
    NotificationCenter.default.addObserver(self, selector: #selector(refresh), name: NSApplication.didChangeScreenParametersNotification, object: nil)
    for name in [Notification.Name.NSCalendarDayChanged, .NSSystemClockDidChange] { NotificationCenter.default.addObserver(self, selector: #selector(newDay), name: name, object: nil) }
    watch = NSApp.observe(\.effectiveAppearance) { [weak self] _, _ in DispatchQueue.main.async { self?.refresh() } }
    newDay() }
  /// version 3 only had a switch for the quote
  static func modernize() { if Settings.get("words") == nil, Settings.get("showQuote") as? Bool == false { Settings.set("words", Words.none.rawValue) } }

  @objc func newDay() { DispatchQueue.main.async { self.refresh() } }
  @objc func refresh() {
    if on { show() }
    icon(); timer?.invalidate()
    let left = max(1, nextMidnight(after: now()).timeIntervalSince(now())+1), t = Timer(fire: Date().addingTimeInterval(left), interval: 0, repeats: false) { [weak self] _ in self?.newDay() }
    RunLoop.main.add(t, forMode: .common); timer = t
    if dry == nil { DispatchQueue.main.asyncAfter(deadline: .now()+Double.random(in: 10...300)) { [weak self] in self?.updates.checkIfDue() } } }   // not everyone at midnight exactly
  /// safety net: a Space that was missed, or is new, is corrected when it comes into view
  @objc func spaceChanged() { if on { show(allSpaces: false) } }
  var wish = 0, shown = ""
  /// Draws today for every connected screen (in the background), then sets each screen's own image.
  func show(allSpaces: Bool = true) { let date = now(); guard !leaving, Painter.exists(date) else { return }
    let k = Painter.key(date), l = look, shapes = Set(NSScreen.screens.map { $0.shape }); if shapes.isEmpty { return }
    let same = "\(k) \(l.name)"; if !allSpaces && same != shown { return }   // a full update is already on its way
    wish += 1; let mine = wish, all = allSpaces || pendingAll; pendingAll = all
    func late() -> Bool { DispatchQueue.main.sync { mine != self.wish } }   // clicked again in the meantime: skip this one
    Painter.queue.async { if late() { return }; var files: [Shape: URL] = [:]; for s in shapes { files[s] = Painter.draw(k, s, l) }
      DispatchQueue.main.async { guard mine == self.wish, !self.leaving else { return }; self.pendingAll = false
        guard files.count == shapes.count else { self.problem = "the drawing could not be saved"; return }
        self.problem = nil; self.shown = same; self.set(files, all, mine) }
      if allSpaces { for s in shapes where !late() { _ = Painter.draw(k, s, l.other) }; Painter.tidy() } } }   // the other mode is then ready when the Mac switches
  var pendingAll = false
  func set(_ files: [Shape: URL], _ allSpaces: Bool, _ mine: Int) { if dry != nil { dry!.set.append(files.values.first!.lastPathComponent); return }; let ws = NSWorkspace.shared, screens = NSScreen.screens.filter { files[$0.shape] != nil }
    if screens.contains(where: { ws.desktopImageURL(for: $0) != files[$0.shape] }) { _ = Spaces.remember() }
    for s in screens where ws.desktopImageURL(for: s) != files[s.shape] {
      do { try ws.setDesktopImageURL(files[s.shape]!, for: s, options: [.imageScaling: NSImageScaling.scaleProportionallyUpOrDown.rawValue, .allowClipping: true]) }
      catch { problem = error.localizedDescription } }
    guard allSpaces, problem == nil, let main = screens.first?.uuid else { return }
    var images: [String: URL] = [:]; for s in screens { if let u = s.uuid { images[u] = files[s.shape]! } }
    Spaces.update(images, main: main) { [weak self] in self?.wish == mine } }
  var leaving = false
  @objc func restore() { on = false; wish += 1; refresh()
    Spaces.restore { ok in if !ok { self.restoreFailed() } } }
  func restoreFailed() { NSApp.activate(); let a = NSAlert(); a.messageText = "Your previous wallpaper could not be restored"; a.informativeText = "You can choose it again in System Settings > Wallpaper."; a.runModal() }
  func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
    // never hold up a restart, shutdown or log out
    if NSAppleEventManager.shared().currentAppleEvent?.attributeDescriptor(forKeyword: AEKeyword(0x7768793F)) != nil { return .terminateNow }
    if leaving || !Spaces.anythingToRestore() { return .terminateNow }
    NSApp.activate(); let a = NSAlert(); a.messageText = "Restore your previous wallpaper?"
    a.informativeText = "Your own wallpaper comes back in every Space. If you keep the current one, it stays but no longer changes each day."
    a.addButton(withTitle: "Restore and Quit"); a.addButton(withTitle: "Keep and Quit"); a.addButton(withTitle: "Cancel").keyEquivalent = "\u{1b}"
    switch a.runModal() {
    case .alertFirstButtonReturn: leaving = true; Spaces.restore { ok in if !ok { self.restoreFailed() }; NSApp.reply(toApplicationShouldTerminate: true) }; return .terminateLater
    case .alertSecondButtonReturn: return .terminateNow
    default: return .terminateCancel } }

  func icon() { let i = Mark.menuBar; i.accessibilityDescription = on ? "DayCal is on" : "DayCal is off"
    item.button?.image = i; item.button?.appearsDisabled = !on; item.button?.toolTip = on ? "DayCal: on" : "DayCal: off" }

  static let menuFonts: [NSFont] = faces.map { f in guard let file = f.file, let d = (CTFontManagerCreateFontDescriptorsFromURL(here.appendingPathComponent("fonts/"+file) as CFURL) as? [CTFontDescriptor])?.first else { return NSFont(name: "HelveticaNeue", size: 14)! }; return CTFontCreateWithFontDescriptor(d, f.name == "Poiret One" ? 16 : 14, nil) as NSFont }
  func menuNeedsUpdate(_ m: NSMenu) { m.removeAllItems()
    func row(_ t: String, _ a: Selector?, _ check: Bool? = nil, enabled: Bool = true, tag: Int = 0, target: AnyObject? = nil) -> NSMenuItem { let i = NSMenuItem(title: t, action: a, keyEquivalent: ""); i.target = target ?? self; i.tag = tag; i.isEnabled = enabled && a != nil; if let c = check { i.state = c ? .on : .off }; return i }
    func add(_ t: String, _ a: Selector?, _ check: Bool? = nil, enabled: Bool = true) { m.addItem(row(t, a, check, enabled: enabled)) }
    func group(_ t: String, _ rows: [NSMenuItem]) { let s = NSMenu(); s.autoenablesItems = false; rows.forEach(s.addItem); let i = NSMenuItem(title: t, action: nil, keyEquivalent: ""); i.submenu = s; m.addItem(i) }
    let f = DateFormatter(); f.locale = Locale(identifier: "en_GB"); f.dateFormat = "EEEE d MMMM yyyy"; add(f.string(from: now()), nil)
    if let p = problem { add("Could not set the wallpaper: \(p)", nil) } else if !Painter.exists(now()) { add("No wallpaper for this year", nil) }
    if let v = Updates.newer { m.addItem(row("Download DayCal \(v)…", #selector(Updates.open), target: updates)) }
    m.addItem(.separator()); add("Change wallpaper every day", #selector(toggle), on)
    add("Shuffle today's wallpaper", #selector(another), enabled: on && Painter.exists(now())); add("Previous wallpaper", #selector(previous), enabled: on && again > 0)
    m.addItem(.separator())
    group("Font", faces.indices.map { n in let i = row(faces[n].name, #selector(setFont(_:)), n == fontIndex, tag: n); i.attributedTitle = NSAttributedString(string: faces[n].name, attributes: [.font: App.menuFonts[n]]); return i })
    group("Quotes and facts", Words.allCases.enumerated().map { n, w in row([Words.quotes: "Quotes", .facts: "Facts", .both: "Both", .none: "None"][w]!, #selector(setWords(_:)), w == chosen, tag: n) })
    let parts = App.parts.map { visible($0.key) }, text = chosen != .none
    group("Show on wallpaper", [row("Full, with everything", #selector(showFull), text && !parts.contains(false)), row("Clean, without text", #selector(showClean), !text && !parts.contains(true)), .separator()] + App.parts.enumerated().map { n, p in row(p.title, #selector(togglePart(_:)), parts[n], tag: n) })
    group("Light or dark", ["Follow the Mac", "Always light", "Always dark"].enumerated().map { n, t in row(t, #selector(setStyle(_:)), style == n, tag: n) })
    m.addItem(.separator()); add("Restore my own wallpaper", #selector(restore), enabled: Spaces.anythingToRestore())
    m.addItem(.separator()); add("Open at login", #selector(login), SMAppService.mainApp.status == .enabled); add("Check for updates", #selector(toggleUpdates), Updates.on)
    let q = NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"); m.addItem(q) }
  static let parts = [(title: "Day", key: "showDay"), (title: "Date", key: "showDate"), (title: "Day count and days to go", key: "showCount")]
  @objc func toggle() { on.toggle(); wish += 1; refresh() }
  @objc func another() { again += 1; refresh() }
  @objc func previous() { again -= 1; refresh() }
  @objc func setFont(_ i: NSMenuItem) { Settings.set("font", faces[i.tag].name); refresh() }
  @objc func setWords(_ i: NSMenuItem) { chosen = Words.allCases[i.tag]; refresh() }
  @objc func togglePart(_ i: NSMenuItem) { let k = App.parts[i.tag].key; Settings.set(k, !visible(k)); refresh() }
  /// both at once: all parts and the text. Full brings back the kind of text that was used last
  @objc func showFull() { for p in App.parts { Settings.set(p.key, true) }; if chosen == .none { chosen = (Settings.get("lastWords") as? String).flatMap(Words.init) ?? .quotes }; refresh() }
  @objc func showClean() { for p in App.parts { Settings.set(p.key, false) }; chosen = .none; refresh() }
  @objc func setStyle(_ i: NSMenuItem) { style = i.tag; refresh() }
  @objc func toggleUpdates() { Updates.on.toggle(); if Updates.on { updates.checkIfDue() } }
  @objc func login() { let s = SMAppService.mainApp
    do { if s.status == .enabled { try s.unregister() } else { try s.register(); if s.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() } } }
    catch { NSApp.activate(); let a = NSAlert(); a.messageText = "Could not change Open at login"; a.informativeText = "Move the app to your Applications folder and try again. (\(error.localizedDescription))"; a.runModal() } }
}

// --paint <yyyy-mm-dd> <width> <height> <look>: the drawing helper. It always stops here, so it can never become a second app
if CommandLine.arguments.dropFirst().first == "--paint" { let a = CommandLine.arguments
  guard a.count == 6, let w = Int(a[3]), let h = Int(a[4]), let l = Look(a[5]) else { exit(1) }; exit(Painter.paint(a[2], Shape(w: w, h: h), l) != nil ? 0 : 1) }
// --spaces-test <settings copy> <image A> <image B>: tries the all-Spaces change for two displays on a copy, changes nothing
if let i = CommandLine.arguments.firstIndex(of: "--spaces-test") { let a = CommandLine.arguments
  let root = Spaces.load(URL(fileURLWithPath: a[i+1]))!, u = URL(fileURLWithPath: a[i+2]), v = URL(fileURLWithPath: a[i+3]), all = root["Spaces"] as! [String: Any], old = all.keys.sorted()
  func has(_ k: String, _ x: URL) -> Bool { Spaces.parts(all[k]).contains { Spaces.shows($0, x) } }
  let s1 = old.first { has($0, u) }!, s2 = old.first { has($0, v) && $0 != s1 }!, more = old.filter { $0 != s1 && $0 != s2 && !has($0, u) && !has($0, v) }.prefix(6)
  var open = [s1: "AAAA", s2: "BBBB", "NEW-SPACE-1": "AAAA", "NEW-SPACE-2": "BBBB"]; for (n, k) in more.enumerated() { open[k] = n % 2 == 0 ? "AAAA" : "BBBB" }
  let new = Spaces.spread(root, ["AAAA": u, "BBBB": v], main: "AAAA", to: open)!, now = new["Spaces"] as! [String: Any]
  let ok = open.allSatisfy { id, d in let p = Spaces.parts(now[id]); return !p.isEmpty && p.allSatisfy { Spaces.shows($0, d == "AAAA" ? u : v) } }
  let rest = old.filter { open[$0] == nil }.allSatisfy { (all[$0] as! NSDictionary).isEqual(to: now[$0] as! [AnyHashable: Any]) }
  let top = ["AllSpacesAndDisplays", "SystemDefault", "Displays"].allSatisfy { (root[$0] as! NSDictionary).isEqual(to: new[$0] as! [AnyHashable: Any]) }
  let again = Spaces.spread(new, ["AAAA": u, "BBBB": v], main: "AAAA", to: open) == nil
  print("open Spaces now: \(Spaces.open()); \(open.count) test Spaces on two displays each show their own image: \(ok); other Spaces untouched: \(rest); display settings untouched: \(top); second run changes nothing: \(again)"); exit(ok && rest && top && again ? 0 : 1) }
// --restore-test <settings copy> <app image>: puts the app image everywhere in a copy, restores, and compares
if let i = CommandLine.arguments.firstIndex(of: "--restore-test") { let a = CommandLine.arguments
  let root = Spaces.load(URL(fileURLWithPath: a[i+1]))!, u = URL(fileURLWithPath: a[i+2])
  func pics(_ r: Spaces.Dict) -> [String: String] { var o: [String: String] = [:]; _ = Spaces.visit(r) { k, v in o[k] = Spaces.image(v)?.path ?? "-"; return v }; return o }
  func ours(_ r: Spaces.Dict) -> Int { pics(r).values.filter { Spaces.isOurs(URL(fileURLWithPath: $0)) }.count }
  let conf = try! PropertyListSerialization.data(fromPropertyList: ["type": "imageFile", "url": ["relative": u.absoluteString]], format: .binary, options: 0)
  func paint(_ r: Spaces.Dict) -> Spaces.Dict { Spaces.visit(r) { _, v in guard var d = v as? Spaces.Dict, var k = d["Desktop"] as? Spaces.Dict, var c = k["Content"] as? Spaces.Dict else { return v }
      c["Choices"] = [["Provider": "com.apple.wallpaper.choice.image", "Files": [Any](), "Configuration": conf] as Spaces.Dict]; k["Content"] = c; d["Desktop"] = k; return d } }
  let before = ours(root), now = Spaces.restored(root, [:]) ?? root
  print("app wallpapers in your settings now: \(before); after a restore: \(ours(now))")
  for (k, v) in pics(root) where Spaces.isOurs(URL(fileURLWithPath: v)) { print("  would become: \(URL(fileURLWithPath: pics(now)[k]!).lastPathComponent)") }
  let saved = Spaces.merged(now, into: [:]), all = paint(now), again = Spaces.merged(all, into: saved), back = Spaces.restored(all, again)!
  let exact = pics(back) == pics(now), kept = NSDictionary(dictionary: again).isEqual(to: saved)
  let own = Spaces.merged(all, into: saved); var mixed = all; mixed["SystemDefault"] = now["SystemDefault"]; let leaves = pics(Spaces.restored(mixed, own)!)["SystemDefault"] == pics(now)["SystemDefault"]
  print("painted: \(ours(all)); every original back exactly: \(exact); app wallpapers never remembered as yours: \(kept); your own newer choice stays: \(leaves); nothing to do afterwards: \(Spaces.restored(back, again) == nil)")
  exit(ours(now) == 0 && exact && kept && leaves ? 0 : 1) }
// --draw <yyyy-mm-dd>: draws a day into the cache for a MacBook and an ultrawide screen, twice, to test drawing and reuse
if let i = CommandLine.arguments.firstIndex(of: "--draw") { let k = CommandLine.arguments[i+1]
  for z in [CGSize(width: 1512, height: 982), CGSize(width: 3840, height: 1620)] { for dk in [false, true] { for _ in 0..<2 { var l = Look(); l.dark = dk; let t = Date(), u = Painter.draw(k, Painter.shape(z), l)
    print(u?.lastPathComponent ?? "FAILED", Spaces.isOurs(u), String(format: "%.2f s", Date().timeIntervalSince(t))) } } }; Painter.tidy(); exit(0) }
// --day-test: plays a few days with a simulated clock, without touching the desktop or the preferences
if CommandLine.arguments.contains("--day-test") { dry = (false, []); _ = NSApplication.shared
  var finished = false; let stopped = NotificationCenter.default.addObserver(forName: NSApplication.willTerminateNotification, object: nil, queue: nil) { _ in if !finished { print("STOPPED: something quit the test before it was done"); exit(2) } }; _ = stopped
  func at(_ m: Int, _ d: Int, _ h: Int, _ min: Int = 0, _ y: Int? = nil) { let t = cal.date(from: DateComponents(year: y ?? (m == 12 ? 2026 : 2027), month: m, day: d, hour: h, minute: min))!; now = { t } }
  func wake(_ n: Notification.Name) { NSWorkspace.shared.notificationCenter.post(name: n, object: nil) }
  var fails = 0
  func expect(_ what: String, _ k: String?) { let end = Date().addingTimeInterval(k == nil ? 1 : 12); while Date() < end && (k == nil || dry!.set.last?.hasPrefix(k!) != true) { RunLoop.main.run(until: Date().addingTimeInterval(0.05)) }
    RunLoop.main.run(until: Date().addingTimeInterval(0.4)); let got = dry!.set.last, ok = k == nil ? got == nil : got?.hasPrefix(k!) == true; if !ok { fails += 1 }; print(ok ? "ok  " : "FAIL", what, "->", got ?? "nothing set"); dry!.set = [] }
  let t = App(); at(12, 30, 22); t.applicationDidFinishLaunching(Notification(name: .init("x"))); expect("start with the switch off", nil)
  t.toggle(); expect("switch turned on", "2026-12-30")
  at(12, 31, 9, 43); wake(NSWorkspace.didWakeNotification); expect("asleep at midnight, Mac wakes at 09:43", "2026-12-31"); let first = t.shown, mac = t.mac
  func say(_ what: String, _ ok: Bool) { if !ok { fails += 1 }; print(ok ? "ok  " : "FAIL", what) }
  t.another(); expect("shuffle today's wallpaper", "2026-12-31"); say("it is another one", t.shown != first && t.look.again == 1); t.another(); t.another(); expect("two quick clicks", "2026-12-31"); say("both count", t.look.again == 3)
  t.previous(); t.previous(); t.previous(); expect("previous wallpaper, three times", "2026-12-31"); say("back at the first one", t.shown == first); t.previous(); say("not further than the first one", t.look.again == 0)
  t.another(); expect("shuffle again", "2026-12-31"); let kept = App(); say("remembered after a restart", kept.look == t.look)
  at(1, 1, 8); wake(NSWorkspace.screensDidWakeNotification); expect("next day, only the screen wakes", "2027-01-01"); say("the new day starts normally", t.look.again == 0 && t.mac == mac)
  let menu = NSMenuItem(); for n in faces.indices { menu.tag = n; t.setFont(menu); say("font \(faces[n].name)", t.look.font == n) }; expect("last font", "2027-01-01")
  for (n, p) in App.parts.enumerated() { menu.tag = n; let was = t.look; t.togglePart(menu); say("\(p.title) off", t.look != was); t.togglePart(menu); say("\(p.title) on", t.look == was) }
  for n in Words.allCases.indices { menu.tag = n; t.setWords(menu); say("text: \(Words.allCases[n])", t.look.words == Words.allCases[n]) }; expect("without text", "2027-01-01")
  func ticks() -> [String] { let m = NSMenu(); t.menuNeedsUpdate(m); return m.item(withTitle: "Show on wallpaper")!.submenu!.items.filter { $0.state == .on }.map(\.title) }
  t.chosen = .facts; t.showClean(); expect("clean", "2027-01-01"); say("clean hides everything", !t.look.day && !t.look.date && !t.look.count && t.look.words == .none && ticks() == ["Clean, without text"])
  t.showClean(); t.showFull(); expect("full", "2027-01-01"); say("full shows everything, with the text used before", t.look.day && t.look.date && t.look.count && t.look.words == .facts && ticks().count == 4 && ticks()[0] == "Full, with everything")
  menu.tag = 0; t.togglePart(menu); say("one part off: neither full nor clean", ticks() == ["Date", "Day count and days to go"]); t.togglePart(menu)
  Settings.set("words", nil); Settings.set("lastWords", nil); t.showClean(); t.showFull(); say("full gives quotes by default", t.look.words == .quotes)
  Settings.set("words", nil); Settings.set("showQuote", false); App.modernize(); say("a hidden quote from version 3 stays hidden", t.look.words == .none); say("a look survives its file name", Look(t.look.name) == t.look)
  let items = NSMenu(); t.menuNeedsUpdate(items); let titles = items.items.map { $0.isSeparatorItem ? "-" : $0.title }; say("menu: "+titles.joined(separator: " | "), titles.contains("Shuffle today's wallpaper") && !titles.contains { $0.contains("year") })
  t.another(); expect("shuffle today", "2027-01-01"); say("only today changed, the year stays", t.look.again == 1 && t.mac == mac)
  at(1, 2, 0); NotificationCenter.default.post(name: .NSCalendarDayChanged, object: nil); expect("awake at midnight", "2027-01-02")
  at(12, 31, 12, 0, 2027); wake(NSWorkspace.didWakeNotification); expect("last day of 2027", "2027-12-31"); at(1, 1, 0, 0, 2028); NotificationCenter.default.post(name: .NSCalendarDayChanged, object: nil); expect("into 2028", "2028-01-01")
  at(2, 29, 8, 0, 2028); wake(NSWorkspace.didWakeNotification); expect("leap day", "2028-02-29"); at(7, 4, 8, 0, 2041); wake(NSWorkspace.didWakeNotification); expect("some day in 2041", "2041-07-04")
  t.toggle(); expect("switch turned off", nil); menu.tag = 3; t.setFont(menu); expect("choosing a font with the switch off", nil); at(1, 3, 9); wake(NSWorkspace.didWakeNotification); expect("next day with the switch off", nil)
  print("memory in use after drawing: \(memoryMB()) MB"); finished = true; print(fails == 0 ? "day change works" : "\(fails) failed"); exit(fails == 0 ? 0 : 1) }
// --selftest <folder>: checks every date and draws some days for several screens into a folder, without touching the desktop
if let i = CommandLine.arguments.firstIndex(of: "--selftest") { let out = URL(fileURLWithPath: CommandLine.arguments[i+1])
  var bad = 0, n = 0, d = cal.date(from: DateComponents(year: 2026, month: 1, day: 1))!
  while cal.component(.year, from: d) < 2041 { n += 1; if !Painter.exists(d) || Painter.day(Painter.key(d), Look()) == nil || Painter.key(nextMidnight(after: d).addingTimeInterval(-1)) != Painter.key(d) { bad += 1 }; d = nextMidnight(after: d) }
  print("days 2026-2040: \(n), missing: \(bad)")
  for (name, z) in [("ultrawide", CGSize(width: 3840, height: 1620)), ("32x9", CGSize(width: 5120, height: 1440)), ("16x9", CGSize(width: 1920, height: 1080)), ("16x10", CGSize(width: 1440, height: 900)), ("macbook14", CGSize(width: 1512, height: 982)), ("macbook16", CGSize(width: 1728, height: 1117))] {
    let s = Painter.shape(z), t = Date(); dark = name == "macbook14"; let ok = save(compose(Painter.day("2027-06-21", Look())!, px: s.w, ratio: F(s.w)/F(s.h)), out.appendingPathComponent("\(name).heic"))
    print("\(name): \(s.w) x \(s.h), saved: \(ok), \(String(format: "%.2f", Date().timeIntervalSince(t))) s") }
  exit(bad == 0 && n == 5479 ? 0 : 1) }
// --update-test: the rules of the version check, without going online; add "live" to really ask GitHub once
if let i = CommandLine.arguments.firstIndex(of: "--update-test") { dry = (false, []); var fails = 0; func say(_ what: String, _ ok: Bool) { if !ok { fails += 1 }; print(ok ? "ok  " : "FAIL", what) }
  func answer(_ s: String) -> String? { Updates.version(in: Data(s.utf8)) }; let t = Date()
  say("reads a version", answer(#"{"tag_name":"v4.1"}"#) == "4.1"); say("ignores nonsense", answer(#"{"tag_name":"v4.1; open x"}"#) == nil && answer("<html>") == nil && answer("{}") == nil && answer(#"{"tag_name":"v."}"#) == nil)
  say("compares", Updates.isNewer("4.1", than: "4.0") && Updates.isNewer("4.10", than: "4.9") && Updates.isNewer("4.0.1", than: "4.0") && !Updates.isNewer("4.0", than: "4.0") && !Updates.isNewer("4.0", than: "4") && !Updates.isNewer("3.2", than: "4.0"))
  say("once a day", Updates.due(t, tried: nil, worked: nil) && !Updates.due(t, tried: t-90000, worked: t-80000) && Updates.due(t, tried: t-90000, worked: t-90000)); say("an hour after a failed try", !Updates.due(t, tried: t-600, worked: t-90000) && Updates.due(t, tried: t-4000, worked: t-90000))
  Settings.set("latestVersion", "99.0"); say("shows a newer version", Updates.newer == "99.0"); Updates.on = false; say("switched off: shows nothing", Updates.newer == nil)
  if CommandLine.arguments.dropFirst(i+1).first == "live" { let wait = DispatchSemaphore(value: 0); dry = nil; Updates.ask { v in print("GitHub says: \(v ?? "no answer"); this is \(Updates.current)"); if v == nil { fails += 1 }; wait.signal() }; wait.wait() }
  exit(fails == 0 ? 0 : 1) }
// --takeover-test <empty folder>: takes over from an older version in a test folder
if let i = CommandLine.arguments.firstIndex(of: "--takeover-test") { let r = URL(fileURLWithPath: CommandLine.arguments[i+1]), a = r.appendingPathComponent("old"), b = r.appendingPathComponent("new"), n = "your-wallpapers.plist"
  try! FileManager.default.createDirectory(at: a, withIntermediateDirectories: true); try! Data("mine".utf8).write(to: a.appendingPathComponent(n)); Spaces.takeOver(from: a, to: b)
  func read(_ f: URL) -> String { (try? String(contentsOf: f.appendingPathComponent(n), encoding: .utf8)) ?? "-" }
  let copied = read(b) == "mine"; try! Data("newer".utf8).write(to: b.appendingPathComponent(n)); Spaces.takeOver(from: a, to: b); let kept = read(b) == "newer" && read(a) == "mine"
  let known = [Spaces.oldFolder, Spaces.folder].allSatisfy { Spaces.isOurs($0.appendingPathComponent("Drawn/x.heic")) }
  print("copied: \(copied); newer list kept: \(kept); drawings of both versions recognised: \(known); old settings readable: \(UserDefaults(suiteName: Spaces.oldID)?.object(forKey: "enabled") != nil)"); exit(copied && kept && known ? 0 : 1) }
// only one DayCal at a time: the one that is already running stays
let me = NSRunningApplication.current
if !CommandLine.arguments.contains("--which"), NSRunningApplication.runningApplications(withBundleIdentifier: "local.daisy.daycal").contains(where: { $0.processIdentifier != me.processIdentifier && !$0.isTerminated && $0.bundleURL != nil }) { print("DayCal is already running"); exit(0) }
NSApplication.shared.setActivationPolicy(.accessory)
let app = NSApplication.shared, delegate = App(); app.delegate = delegate; app.setActivationPolicy(.accessory)
if CommandLine.arguments.contains("--which") { print("Mac is in \(delegate.night ? "dark" : "light") mode; today: \(Painter.key(Date())), known: \(Painter.exists(Date()))"); for s in NSScreen.screens { print("screen \(s.localizedName), \(s.shape)") }; exit(0) }
app.run()
