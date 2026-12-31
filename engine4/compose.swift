// Chooses and lays out every day: one smaller image (half), a pattern (a third) or one large image (the rest).
import AppKit
enum Kind { case small, pattern, large }
struct Day { let y: Int, m: Int, d: Int, doy: Int, total: Int, wd: String, mon: String; var kind = Kind.small, scene = "", pal = 0, turn = 0, label = "", quote = "", layout = 0, flip = false, seed: UInt64 = 0 }
var here = URL(fileURLWithPath: ProcessInfo.processInfo.environment["ENGINE"] ?? ".")
func lines(_ f: String) -> [String] { try! String(contentsOf: here.appendingPathComponent(f), encoding: .utf8).split(separator: "\n").map(String.init) }
/// The year for one Mac. `mac` is the random number that this Mac made for itself; the same number always gives the same year.
func plan(_ year: Int, mac: UInt64) -> [Day] {
  let info = Year(y: year); var g = RNG(mac &* 1_000_003 &+ UInt64(year)), bank: [String: [String]] = [:], cur = ""
  for l in lines("quotes.txt")+lines("quotes-new.txt") { if l.hasPrefix("#") { cur = String(l.dropFirst()) } else { bank[cur, default: []].append(l) } }; let full = bank
  let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.timeZone = TimeZone(identifier: "UTC")
  let small = figures.keys.sorted().filter { $0 != "owl" }, large = figures.filter { $0.value.big }.keys.sorted(), pats = patterns.keys.sorted()
  var o: [Day] = [], last: [String: Int] = [:], palLast: [Int: Int] = [:]; let special = ["2027-01-01": ("sunrise", "New Year's Day", "Day one. Nothing has gone wrong yet.", -1), "01-01": ("sunrise", "New Year's Day", "Day one. Nothing has gone wrong yet.", -1), "bluemonday": ("window", "Blue Monday", "It is only blue. And blue is a great color.", 1)]
  for i in 0..<info.total { let t = info.start.addingTimeInterval(Double(i)*86400), k = Year.cal.dateComponents([.month, .day], from: t); f.dateFormat = "EEEE"; let wd = f.string(from: t); f.dateFormat = "MMMM"
    var x = Day(y: year, m: k.month!, d: k.day!, doy: i+1, total: info.total, wd: wd, mon: f.string(from: t))
    let n = g.i(20); x.kind = n < 10 ? .small : n < 17 ? .pattern : .large; let two = i > 1 && o[i-1].kind == o[i-2].kind
    if two && x.kind == o[i-1].kind { x.kind = x.kind == .small ? .pattern : .small }; if x.kind == .large && o.suffix(3).contains(where: { $0.kind == .large }) { x.kind = i > 0 && o[i-1].kind == .small ? .pattern : .small }
    let sp = info.specials[info.key(x.m, x.d)].flatMap { special[$0] }; if sp != nil { x.kind = .small }
    // the subject (and its quotes) stays away for three weeks, whichever form it takes
    func subject(_ s: String) -> String { patterns[s]?.quotes ?? s }
    if let sp { x.scene = sp.0; x.label = sp.1; x.quote = sp.2 } else { let all = x.kind == .small ? small : x.kind == .pattern ? pats : large; var gap = 21, ok: [String] = []; while ok.isEmpty { ok = all.filter { i-(last[subject($0)] ?? -99) > gap }; gap -= 3 }; x.scene = g.pick(ok)
      let q = subject(x.scene); if bank[q, default: []].isEmpty { bank[q] = full[q]! }; x.quote = bank[q]!.remove(at: g.i(bank[q]!.count)) }
    last[subject(x.scene)] = i; let light = i > 0 ? lum(pals[o[i-1].pal].bg) > 0.3 : false
    let soon = (1...5).compactMap { q -> Int? in let u = Year.cal.dateComponents([.month, .day], from: t.addingTimeInterval(Double(q)*86400)); return info.specials[info.key(u.month!, u.day!)].flatMap { special[$0]?.3 } }
    let free = pals.indices.filter { i-(palLast[$0] ?? -99) > 6 && !soon.contains($0) }, want = free.filter { (lum(pals[$0].bg) > 0.3) != light }; x.pal = sp.map { $0.3 >= 0 ? $0.3 : g.pick(free) } ?? g.pick(want.isEmpty || g.i(4) == 0 ? free : want); palLast[x.pal] = i
    x.turn = g.i(6); x.layout = g.i(4); if i > 0, o[i-1].layout == x.layout { x.layout = (x.layout+1+g.i(3)) % 4 }; x.flip = g.i(5) < 2; x.seed = g.next(); o.append(x) }
  return o }

var showDay = true, showDate = true, showCount = true, showQuote = true
func ctline(_ s: String, _ size: F, _ h: Int, _ track: F) -> CTLine { let small = size < 60, f = font(size)
  var at: [NSAttributedString.Key: Any] = [.font: f, .kern: size*(small ? face.smallTrack : track), .foregroundColor: NSColor(cgColor: col(h))!]
  if small && face.bolder > 0 { at[.strokeWidth] = -face.bolder; at[.strokeColor] = NSColor(cgColor: col(h))! }; let o = NSMutableAttributedString(string: s, attributes: at)
  if face.space > 0 { for (i, k) in s.utf16.enumerated() where k == 32 { o.addAttribute(.kern, value: size*((small ? face.smallTrack : track)+face.space*(small ? 0.4 : 1)), range: NSRange(location: i, length: 1)) } }; return CTLineCreateWithAttributedString(o) }
/// large text; `track` counts from the spacing that belongs to the font
func text(_ s: String, _ x: F, _ y: F, _ size: F, track: F = 0) { let l = ctline(s, size, K, track), ink = CTLineGetBoundsWithOptions(l, .useGlyphPathBounds); c.saveGState(); c.translateBy(x: x-(size > 60 ? ink.minX : 0), y: y); c.scaleBy(x: 1, y: -1); c.textMatrix = .identity; c.textPosition = .zero; CTLineDraw(l, c); c.restoreGState() }
func width(_ s: String, _ size: F, _ track: F) -> F { CTLineGetBoundsWithOptions(ctline(s, size, 0, track), .useGlyphPathBounds).width }
/// two balanced lines when a quote is long; a full stop is the best place to break
func wrap(_ s: String) -> [String] { if s.count <= 30 { return [s] }; let w = s.split(separator: " ").map(String.init); var best = [s], score = 1e9
  for k in 1..<w.count { let a = w[..<k].joined(separator: " "), b = w[k...].joined(separator: " "); let v = Double(max(a.count, b.count))-(a.hasSuffix(".") || a.hasSuffix("?") ? 7 : a.hasSuffix(",") ? 7 : 0); if v < score { score = v; best = [a, b] } }; return best }

func compose(_ t: Day, px: Int, ratio: F) -> CGImage {
  if ratio >= 2 { H = 1080; W = (H*ratio).rounded() } else { W = 2160; H = (W/ratio).rounded() }   // wide screens get more room, not bigger type
  let S = F(px)/W, ph = Int((H*S).rounded()); c = CGContext(data: nil, width: px, height: ph, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
  c.translateBy(x: 0, y: F(ph)); c.scaleBy(x: S, y: -F(ph)/H); var g = RNG(t.seed); use(pals[t.pal], turn: t.turn); fill(box(-2, -2, W+4, H+4), G)
  let M: F = 120, day = "\(t.d)", big = face.track; var tx = M
  func top(_ x: F) { var q = x, items: [String] = showDay ? [t.wd] : []; if showCount { items += ["Day \(t.doy)", t.doy == t.total ? "Last day" : "\(t.total-t.doy) to go"] }
    for (i, l) in items.enumerated() { text(l, q, 108, 21); q += max(i == 0 && showDay ? 250 : 180, width(l, 21, 0)+50) }; if showDay && !t.label.isEmpty { text(t.label, x, 138, 21) } }
  func quote(_ x: F, _ last: F) { if !showQuote { return }; let q = wrap(t.quote), step: F = 36*max(1, face.smallScale*0.95); for (i, l) in q.enumerated() { text(l, x, last-F(q.count-1-i)*step, 27) } }
  if !showDate { return undated(t, g, top: top, quote: quote) }
  // a band pattern runs along the lower edge, with the whole date on one line above it
  if t.kind == .pattern && t.layout == 3 { let p = patterns[t.scene]!, s = p.sizes.contains(180) ? 180 : p.sizes[0] > 300 ? 360 : p.sizes[0]; let rows = s >= 270 ? 1 : 2, h = F(rows)*s, n = Int((W/s).rounded(.up)); let r2 = s == 360 ? 1 : rows
    inside(box(0, H-h, W, h)) { at((W-F(n)*s)/2, H-h) { p.draw(n, max(r2, 1), s, &g) } }; top(M); let d = "\(day) \(t.mon) \(t.y)"; var z: F = 210; while width(d, z, big) > W-2*M { z -= 5 }
    text(d, M, H-h-230, z, track: big); quote(M, H-h-84); return c.makeImage()! }
  let right = t.flip, colW: F = 860   // `right`: the text stands on the right
  var artL: F = M+colW+60, artR = W
  if t.kind == .pattern { let p = patterns[t.scene]!, s0 = g.pick(p.sizes), rows = max(1, Int((H/s0).rounded())), s = H/F(rows); let room = W-(M+colW+100); var n = max(1, Int(room/s)); if t.layout == 1 && s < 300 { n = max(2, n/2) }   // a narrow strip now and then
    let bw = F(n)*s; if t.layout == 2 && rows > 3 { let r = rows-2, k = max(2, min(n-1, r+1)), w = F(k)*s; let x = right ? M : W-M-w; at(x, s) { inside(box(0, 0, w, F(r)*s)) { p.draw(k, r, s, &g) } } }   // a framed panel
    else { at(right ? 0 : W-bw, 0) { inside(box(0, 0, bw, H)) { p.draw(n, rows, s, &g) } } }; if right { tx = max(bw+110, W-M-colW) } }
  else { let fg = figures[t.scene]!; if right { artL = 0; artR = W-M-colW-60; tx = W-M-colW }
    let mid = (artL+artR)/2+(right ? 20 : -30)
    if t.kind == .large { let k: F = min(0.98, (artR-artL)/1040)*(H > 1200 ? 1.1 : 0.95); if fg.ground { at(mid, H-448*k, k, flip: false) { fg.draw(&g) } } else { at(mid+(right ? -40 : 40), H*0.5, k*0.94) { fg.draw(&g) } } }
    else { let k: F = (0.60+g.u()*0.08)*(H > 1200 ? 1.15 : 1); at(mid+(g.u()-0.5)*160, H*(0.47+g.u()*0.06), k) { fg.draw(&g) } } }
  top(tx); quote(tx, H-72)
  let dy = H-1080; func fit(_ s: String, _ z: F) -> F { var z = z; while width(s, z, big) > colW { z -= 2 }; return z }
  let dm = "\(day) \(t.mon)", y = "\(t.y)"
  switch t.layout { case 0: let z = fit(t.mon, 170); text(day, tx, 430+dy*0.45, 300, track: big-0.005); text(t.mon, tx, 620+dy*0.45, z, track: big); text(y, tx, 620+z+dy*0.45, z, track: big)
    case 1: let z = fit(dm, 190); text(dm, tx, 560+dy*0.6, z, track: big); text(y, tx, 560+z+dy*0.6, z, track: big)
    case 2: let z = fit(t.mon, 168); text(day, tx, 420+dy*0.5, z, track: big); text(t.mon, tx, 420+z*1.02+dy*0.5, z, track: big); text(y, tx, 420+z*2.04+dy*0.5, z, track: big)
    default: let z = fit(dm, 190); text(dm, tx, 330, z, track: big); text(y, tx, 330+z, z, track: big) }
  return c.makeImage()! }

/// Without the date the artwork takes the middle and gets a little more room; the small text stays small, along the edges.
func undated(_ t: Day, _ g0: RNG, top: (F) -> Void, quote: (F, F) -> Void) -> CGImage { var g = g0; let M: F = 120, words = showDay || showCount, foot = showQuote
  if t.kind == .pattern { let p = patterns[t.scene]!, s0 = g.pick(p.sizes)
    if !words && !foot { let rows = max(1, Int((H/s0).rounded())), s = H/F(rows), n = Int((W/s).rounded(.up)); at((W-F(n)*s)/2, 0) { p.draw(n, rows, s, &g) } }   // nothing to read: the pattern fills the screen
    else if t.layout % 2 == 1 { let s: F = s0 >= 360 ? 360 : s0 >= 200 ? 216 : 180, rows = max(1, Int((H-430)/s)), n = Int((W/s).rounded(.up)), h = F(rows)*s, y = (H-h)/2+8; at((W-F(n)*s)/2, y) { inside(box(0, 0, F(n)*s, h)) { p.draw(n, rows, s, &g) } } }   // a wide band through the middle
    else { let rows = max(1, Int((H/s0).rounded())), s = H/F(rows), n = Int((W-760)/s), w = F(n)*s; at(t.flip ? 0 : W-w, 0) { inside(box(0, 0, w, H)) { p.draw(n, rows, s, &g) } }; let x = t.flip ? w+90 : M; top(x); quote(x, H-72); return c.makeImage()! } }
  else { let f = figures[t.scene]!, k: F = (t.kind == .large ? 1.0 : 0.74)*(H > 1200 ? 1.2 : 1); if t.kind == .large && f.ground { at(W/2, H-448*k, k) { f.draw(&g) } } else { at(W/2, H/2, min(k, 0.9*H/1080)) { f.draw(&g) } } }
  top(M); quote(M, H-72); return c.makeImage()! }
