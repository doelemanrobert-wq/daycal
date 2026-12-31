// Draws the wallpaper of a day for the exact shape of a screen and keeps it in a small cache.
import AppKit

struct Shape: Hashable { let w: Int, h: Int }
/// everything that decides what the drawing looks like; the name of the file holds all of it
struct Look: Equatable { var dark = false, day = true, date = true, count = true, words = Words.quotes, font = 0, again = 0, mac: UInt64 = 1
  var name: String { "\(dark ? "dark" : "light")_\(day ? 1 : 0)\(date ? 1 : 0)\(count ? 1 : 0)_\(words.rawValue)_\(font)_\(again)_\(String(mac, radix: 16))" }
  init() {}
  init?(_ name: String) { let p = name.split(separator: "_").map(String.init); guard p.count == 6, p[1].count == 3, let w = Words(rawValue: p[2]), let f = Int(p[3]), faces.indices.contains(f), let n = Int(p[4]), let m = UInt64(p[5], radix: 16) else { return nil }
    let v = p[1].map { $0 == "1" }; dark = p[0] == "dark"; day = v[0]; date = v[1]; count = v[2]; words = w; font = f; again = n; mac = m }
  var other: Look { var l = self; l.dark.toggle(); return l } }
enum Painter {
  static let queue = DispatchQueue(label: "painter", qos: .userInitiated)   // the engine draws one image at a time
  static let folder = Spaces.folder.appendingPathComponent("Drawn")
  private static var years: [String: [Day]] = [:]   // only used where drawing happens, one at a time
  static func day(_ k: String, _ l: Look) -> Day? { let p = k.split(separator: "-").compactMap { Int($0) }; guard p.count == 3, known.contains(p[0]) else { return nil }
    let id = "\(p[0]) \(l.mac)"; if years[id] == nil { years[id] = plan(p[0], mac: l.mac) }; let y = years[id]!
    return y.firstIndex { $0.m == p[1] && $0.d == p[2] }.map { remake(y, $0, mac: l.mac, times: l.again) } }
  static let known = 2000...2999   // the seasons are calculated with a formula for these years
  static func key(_ date: Date) -> String { let d = cal.dateComponents([.year, .month, .day], from: date); return String(format: "%04d-%02d-%02d", d.year!, d.month!, d.day!) }
  static func exists(_ date: Date) -> Bool { known.contains(cal.component(.year, from: date)) }
  /// 5K wide for ultrawide screens, 4K wide for all others, always in the screen's own proportions
  static func shape(_ size: CGSize) -> Shape { let r = max(1.25, min(3.6, size.width/size.height)), w = r > 2 ? 5120 : 3840; return Shape(w: w, h: Int((CGFloat(w)/r/2).rounded())*2) }
  static func file(_ k: String, _ s: Shape, _ l: Look) -> URL { folder.appendingPathComponent("\(k)-\(l.name)-\(s.w)x\(s.h)-v\(version).heic") }
  static let version = 5   // raise when a design changes, so older drawings are not reused
  /// Draws what is missing; call on `queue`. Drawing needs a lot of memory for a moment, so a helper (this same program,
  /// started with --paint) does it and quits. All that memory then goes back to the system.
  static func draw(_ k: String, _ s: Shape, _ l: Look) -> URL? { let u = file(k, s, l); if FileManager.default.fileExists(atPath: u.path) { return u }
    guard let me = Bundle.main.executableURL else { return nil }
    let h = Process(); h.executableURL = me; h.arguments = ["--paint", k, "\(s.w)", "\(s.h)", l.name]; h.qualityOfService = .userInitiated
    guard (try? h.run()) != nil else { return paint(k, s, l) }   // no helper: draw here
    let late = DispatchWorkItem { h.terminate() }; DispatchQueue.global().asyncAfter(deadline: .now()+60, execute: late); h.waitUntilExit(); late.cancel()
    return FileManager.default.fileExists(atPath: u.path) ? u : nil }
  static func paint(_ k: String, _ s: Shape, _ l: Look) -> URL? { let u = file(k, s, l); guard let d = day(k, l) else { return nil }
    return autoreleasepool { try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true); dark = l.dark; showDay = l.day; showDate = l.date; showCount = l.count; words = l.words; face = faces[l.font]
      let t = folder.appendingPathComponent(".\(UUID().uuidString).heic"); guard save(compose(d, px: s.w, ratio: F(s.w)/F(s.h)), t) else { try? FileManager.default.removeItem(at: t); return nil }
      return (try? FileManager.default.moveItem(at: t, to: u)) != nil || FileManager.default.fileExists(atPath: u.path) ? u : nil } }
  /// removes drawings older than two days, except those a Space still shows
  static func tidy() { guard let root = Spaces.load(), let all = try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.contentModificationDateKey]) else { return }
    var used = Set<String>(); _ = Spaces.visit(root) { _, v in if let n = Spaces.image(v)?.lastPathComponent { used.insert(n) }; return v }
    for u in all where u.pathExtension == "heic" && !used.contains(u.lastPathComponent) { if let m = try? u.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate, m < Date().addingTimeInterval(-2*86400) { try? FileManager.default.removeItem(at: u) } } }
}
/// lossless enough for flat colors: the edges between them stay clean
func save(_ i: CGImage, _ u: URL) -> Bool { guard let d = CGImageDestinationCreateWithURL(u as CFURL, "public.heic" as CFString, 1, nil) else { return false }
  CGImageDestinationAddImage(d, i, [kCGImageDestinationLossyCompressionQuality: 0.94] as CFDictionary); return CGImageDestinationFinalize(d) }
extension NSScreen {
  var uuid: String? { guard let n = deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID, let u = CGDisplayCreateUUIDFromDisplayID(n)?.takeRetainedValue() else { return nil }; return CFUUIDCreateString(nil, u) as String }
  var shape: Shape { Painter.shape(frame.size) }
}
/// memory this program uses, as Activity Monitor counts it, in MB
func memoryMB() -> Int { var i = task_vm_info_data_t(), n = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size/MemoryLayout<natural_t>.size)
  let r = withUnsafeMutablePointer(to: &i) { $0.withMemoryRebound(to: integer_t.self, capacity: Int(n)) { task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &n) } }; return r == KERN_SUCCESS ? Int(i.phys_footprint/1_048_576) : -1 }
