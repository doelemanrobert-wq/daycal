// Plans the year and draws a day: art(day) for the current H, S and dark.
import AppKit
import CoreImage
import ImageIO
import UniformTypeIdentifiers
struct Day { var yr = "2027", total = 365, seed = 0; let m: Int, d: Int, doy: Int, wd: String, mon: String; var scene = "", pal = "", label = "", quote = ""; var layout = 0, flip = false, light = 0
  var key: String { String(format: "%02d-%02d", m, d) } }
var here = URL(fileURLWithPath: ProcessInfo.processInfo.environment["ENGINE"] ?? ".")
let orange = Pal(name:"vermilion-orange",bg:(0xFF8A1F,0xF26A0A),ink:0x2A0E04,a:(0xFFE08A,0xFFC23A),b:(0x2E55B8,0x12235F),c:(0xD92F35,0xA81C28),n:cream,d:0x2A0E04,shade:0x8A2E00,light:true)
func pname(_ s: String) -> Pal { s == orange.name ? orange : pal[s]! }

/// The whole year. The same year always comes out the same; every other year is shuffled differently.
func plan(_ year: Int = 2027) -> [Day] { let info = Year(y: year), total = info.total
  var cal = Calendar(identifier: .gregorian); cal.timeZone = TimeZone(identifier: "UTC")!
  let start = cal.date(from: DateComponents(year: year, month: 1, day: 1))!; let en = DateFormatter(); en.locale = Locale(identifier: "en_US_POSIX"); en.timeZone = cal.timeZone
  var days: [Day] = (0..<total).map { i in let t = cal.date(byAdding: .day, value: i, to: start)!, k = cal.dateComponents([.month, .day], from: t); en.dateFormat = "EEEE"; let w = en.string(from: t); en.dateFormat = "MMMM"
    return Day(yr: String(year), total: total, seed: (year-2027)*104729, m: k.month!, d: k.day!, doy: i+1, wd: w, mon: en.string(from: t)) }
  var bank: [String: [String]] = [:], cur = "", order: [String] = []
  for l in try! String(contentsOf: here.appendingPathComponent("quotes.txt"), encoding: .utf8).split(separator: "\n") { if l.hasPrefix("#") { cur = String(l.dropFirst()); order.append(cur) } else { bank[cur, default: []].append(String(l)) } }
  var spec: [String: [String]] = [:]; for l in try! String(contentsOf: here.appendingPathComponent("specials.txt"), encoding: .utf8).split(separator: "\n") { let f = l.split(separator: "|", omittingEmptySubsequences: false).map(String.init); spec[f[0]] = f }
  let full = bank, named = info.specials
  var r = RNG(s: UInt64(20270101+(year-2027)*7_368_787)), last: [String: Int] = [:], used: [String] = [], palLast: [String: Int] = [:], combo = Set<String>()
  for i in days.indices { if let n = named[days[i].key], let f = spec[n] { days[i].scene = f[1]; days[i].pal = f[2]; days[i].label = f[3]; days[i].quote = f[4].replacingOccurrences(of: "{total}", with: "\(total)") } }
  var prevLayout = -1, prevFlip = false
  for i in days.indices {
    if days[i].scene.isEmpty {
      // most quotes left first, never within 20 days of the last or next use
      var ok = order.filter { s in !(bank[s]!.isEmpty) && i-(last[s] ?? -99) > 20 && !(1...12).contains { i+$0 < total && days[i+$0].scene == s } && !(bands.contains(s) && i > 0 && bands.contains(days[i-1].scene)) }
      if ok.isEmpty { ok = order.filter { i-(last[$0] ?? -99) > 12 && !(bands.contains($0) && bands.contains(days[i-1].scene)) }; for s in ok where bank[s]!.isEmpty { bank[s] = full[s]! } }
      let top = ok.map { bank[$0]!.count }.max()!; let c0 = ok.filter { bank[$0]!.count >= top }; let s = c0[r.i(c0.count)]
      days[i].scene = s; let q = r.i(bank[s]!.count); days[i].quote = bank[s]!.remove(at: q) }
    let s = days[i].scene; last[s] = i
    if days[i].pal.isEmpty && !s.hasPrefix("approved") { let set = seasons[days[i].m-1]; let nextP = i+1 < total ? days[i+1].pal : ""; let prev = i > 0 && !days[i-1].pal.isEmpty ? pname(days[i-1].pal) : nil
      let f = set.filter { i-(palLast[$0] ?? -99) > 4 && $0 != nextP && !combo.contains(s+$0) }; let use = f.isEmpty ? set.filter { i-(palLast[$0] ?? -99) > 2 } : f
      let want = use.filter { prev == nil || pal[$0]!.light != prev!.light }; let z = want.isEmpty || r.u() < 0.25 ? use : want; days[i].pal = z[r.i(z.count)] }
    palLast[days[i].pal] = i; combo.insert(s+days[i].pal); used.append(s)
    var l = r.i(4); while l == prevLayout { l = r.i(4) }; prevLayout = l; days[i].layout = l
    prevFlip = noFlip.contains(s) || bands.contains(s) ? false : (r.u() < 0.7 ? !prevFlip : prevFlip); days[i].flip = prevFlip
    days[i].light = r.i(6) }
  if year == 2026 { days.replaceSubrange(362..<365, with: eve()) }
  return days }

/// the last days of 2026, when it all started
func eve() -> [Day] { [
  Day(yr: "2026", m: 12, d: 29, doy: 363, wd: "Tuesday", mon: "December", scene: "hill", pal: "petrol", quote: "Nearly there. It is all downhill from here.", layout: 0, light: 2),
  Day(yr: "2026", m: 12, d: 30, doy: 364, wd: "Wednesday", mon: "December", scene: "record", pal: "vermilion", quote: "Last song of the album. Turn it up.", layout: 1, flip: true, light: 5),
  Day(yr: "2026", m: 12, d: 31, doy: 365, wd: "Thursday", mon: "December", scene: "midnight", pal: "cobalt", label: "New Year's Eve", quote: "Two minutes to go. Find your glass.", layout: 2, light: 5)] }

func light(_ kind: Int) { if kind == 5 { return }
  let holes = blur(layer { x in spreadLight(x); x.setFillColor(col(0xFFFFFF)); let o = g.r(-160, 160), f: F = g.u() < 0.5 ? 1 : -1
    func para(_ a: F, _ w: F, _ y0: F, _ y1: F, _ k: F) { x.addPath(poly([(a+y0*k, y0), (a+w+y0*k, y0), (a+w+y1*k, y1), (a+y1*k, y1)])) }
    switch kind {
    case 0: for (a, w) in [(-500, 420), (0, 300), (380, 430), (900, 430), (1420, 300), (1810, 430), (2330, 520), (2930, 420), (3440, 300)] as [(F, F)] { for (y0, y1) in [(-80, 470), (520, 1200)] as [(F, F)] { para(a+o+(f > 0 ? 0 : -900), w, y0, y1, -1.4*f) } }
    case 1: for i in 0..<16 { let y = -500+F(i)*128+o*0.3; x.addPath(poly([(0, y), (W, y+420*f), (W, y+420*f+82), (0, y+82)])) }
    case 2: para(700+o, 1250, -60, 1140, 0.55*f)
    case 3: for a in [260, 1180, 2100] as [F] { var t = CGAffineTransform(a: 1, b: 0, c: -0.75*f, d: 1, tx: 420*f+o, ty: 0); x.addPath(arch(a, 640, 90, 1180).copy(using: &t)!) }
    default: x.addPath(poly(f > 0 ? [(-100, -100), (2100+o, -100), (900+o, 1200), (-100, 1200)] : [(2700, -100), (460+o, -100), (1660+o, 1200), (2700, 1200)])) }
    x.fillPath() }, kind == 1 ? 15 : 30)
  let sh = layer { x in x.setFillColor(col(p.shade, p.light ? 0.24 : 0.31)); x.fill(CGRect(x: 0, y: 0, width: W, height: H)); x.setBlendMode(.destinationOut); put(x, holes) }
  c.saveGState(); c.setBlendMode(.multiply); put(c, sh); c.restoreGState() }

var bandLine: F { 480+E*0.2 }
func captions(_ x: F, _ d: Day, _ step: F = 390) { let z: F = 27
  small(d.wd, z, x, 118+capY); if !d.label.isEmpty { small(d.label, z, x, 152+capY) }
  if !showCount { return }
  small("Day \(d.doy)", z, x+step, 118+capY); small("of \(d.total)", z, x+step, 152+capY); if d.doy < d.total { small("\(d.total-d.doy)", z, x+step*2, 118+capY); small("to go", z, x+step*2, 152+capY) } else { small("Done", z, x+step*2, 118+capY) } }
func quote(_ t: String, _ x: F, bottom: F, _ z: F = 42, _ w: F = 760, _ h: Int? = nil) { if !showQuote { return }; let l = wrap(t, z, w); for (i, s) in l.enumerated() { small(s, z, x, bottom-F(l.count-1-i)*z*1.2, h) } }

func sideText(_ d: Day, _ x: F) { let w: F = 850; captions(x, d); let D = "\(d.d)"
  switch d.layout {
  case 0: let z = fit(d.mon, 226, w); for (i, t) in [D, d.mon, d.yr].enumerated() { bigAt(t, z, x, 420+E*0.1+F(i)*z*0.98) }; quote(d.quote, x, bottom: textBottom)
  case 1: let z = fit(d.mon+" "+d.yr, 150, w); bigAt(D, 400, x, 540+E*0.12); bigAt(d.mon+" "+d.yr, z, x, 540+E*0.12+z*1.12); quote(d.quote, x, bottom: textBottom)
  case 2: let z = fit(d.mon, 200, w); quote(d.quote, x, bottom: 330+capY*2+F(wrap(d.quote, 46, 780).count-1)*28, 46, 780); for (i, t) in [D, d.mon, d.yr].enumerated() { bigAt(t, z, x, textBottom-F(2-i)*z*0.98) }
  default: let z = fit("\(D) \(d.mon)", 210, w); bigAt("\(D) \(d.mon)", z, x, 520+E*0.3); bigAt(d.yr, z, x, 520+E*0.3+z*0.99); quote(d.quote, x, bottom: textBottom) } }
func bandText(_ d: Day) { let base = bandLine, D = "\(d.d)", L: F = 110, R: F = W-110; captions(L, d); let q = wrap(d.quote, 42, 720); if showQuote { for (i, s) in q.enumerated() { small(s, 42, W-890, 124+capY+F(i)*50) } }
  switch d.layout {
  case 0: bigAt(D, 400, L, base); bigAt(d.mon, 226, d.d > 9 ? 696 : 500, base); bigAt(d.yr, 226, R, base, right: true)
  case 1: bigAt("\(D) \(d.mon) \(d.yr)", fit("\(D) \(d.mon) \(d.yr)", 270, R-L), L, base)
  case 2: bigAt("\(D) \(d.mon)", 226, L, base); bigAt(d.yr, 226, R, base, right: true)
  default: bigAt(D, 400, L, base); bigAt("\(d.mon) \(d.yr)", 226, R, base, right: true) } }
func stairsDay(_ d: Day) { c.saveGState(); c.translateBy(x: 0, y: E*0.6); let z: F = 212, fw = ink(big(d.mon, z, 0)).width, x1: F = 600+X/4, x2 = x1+max(700+X/4, fw+250), st: [(F, F)] = [(0, 880), (x1, 712), (x2, 544)], k = g.i(3), kk = pick(k), ball = pick(k+1), r: F = 58
  let hits = [P(x1-100, 880), P(x2-88, 712), P(min(W-120, x2+46+500+110), 544)]
  func hop(_ a: CGPoint, _ b: CGPoint, _ pk: F) { let m = CGMutablePath(); m.move(to: P(a.x, a.y-r)); m.addCurve(to: P(b.x, b.y-r), control1: P(a.x+(b.x-a.x)*0.12, pk), control2: P(a.x+(b.x-a.x)*0.8, pk)); line(m, 2.5, p.ink, 0.65) }
  hop(P(-160, 1000), hits[0], 330); hop(hits[0], hits[1], 200); hop(hits[1], hits[2], 90)
  for i in [2, 1, 0] { let e = i < 2 ? st[i+1].0 : W+80; shp(box(st[i].0-(i == 0 ? 80 : 0), st[i].1, e-st[i].0+(i == 0 ? 80 : 0), H), kk, vertical: true); c.addPath(box(st[i].0-(i == 0 ? 80 : 0), st[i].1, e-st[i].0+(i == 0 ? 80 : 0), H)); c.setFillColor(col(0xFFFFFF, F(i)*0.12)); c.fillPath() }
  c.restoreGState(); light(d.light == 1 ? 2 : d.light); captions(110, d); c.saveGState(); c.translateBy(x: 0, y: E*0.6)
  for h in hits.dropLast() { line(circ(h.x, h.y-r, r), 2.5, ball.0, 0.9) }; shp(circ(hits[2].x, hits[2].y-r, r), ball, lift: 0.5)
  let mix = kk.0, deep = dark ? p.bg.0 : p.d, h = contrast(deep, mix) > contrast(0xFFFAF0, mix) ? deep : 0xFFFAF0
  let marks = ["\(d.d)", d.mon, d.yr]; for i in 0..<3 { let x = [110, x1+46, x2+46][i]; clipped(box(0, -H, W, st[i].1+H)) { bigAt(marks[i], z, x, st[i].1) }; clipped(box(0, st[i].1, W, H)) { bigAt(marks[i], z, x, st[i].1, h) } }
  let q = wrap(d.quote, 42, W-110-x2-46); if showQuote { for (i, s) in q.enumerated() { small(s, 42, x2+46, 640+F(i)*52, h) } }; c.restoreGState() }

func art(_ d: Day) -> CGImage { switch d.scene { case "approved-swiss": return Approved.swiss(); case "approved-balance": return Approved.balance(); case "approved-stairs": return Approved.stairs(); default: break }
  p = dark ? night(pname(d.pal)) : pname(d.pal); g = RNG(s: UInt64(d.doy*7919+97+d.seed+(d.seed < 0 ? 1_000_000_007 : 0))); for _ in 0..<8 { _ = g.next() }; doy = d.doy; yearDays = d.total; level = d.label == "First day of spring"; mirror = 1
  return layer { x in c = x; let f = g.u() < 0.5; lin(c, P(f ? 0 : W, 0), P(f ? W : 0, H), [(0, col(p.bg.0)), (1, col(p.bg.1))])
    if d.scene == "stairs" { stairsDay(d); return }
    let band = bands.contains(d.scene); c.saveGState()
    if d.flip && !band { c.translateBy(x: W, y: 0); c.scaleBy(x: -1, y: 1); mirror = -1 }
    if d.scene == "window" { for i in 0...6 { let x = 110+(W-220)/6*F(i); line(pl([(x, 0), (x, H)]), 1.2, p.ink, 0.13) }; line(pl([(0, bandLine), (W, bandLine)]), 1.2, p.ink, 0.13) }
    place(d.scene); scenes[d.scene]!(); c.restoreGState(); mirror = 1; if !ownLight.contains(d.scene) { light(d.scene == "window" ? 0 : d.light) }
    if band { bandText(d) } else { sideText(d, d.flip ? W-968 : 110) } } }

func grain(_ img: CGImage, _ seed: Int) -> CGImage { let w = img.width, h = img.height, src = img.dataProvider!.data! as Data, row = img.bytesPerRow; var out = Data(count: w*h*4), s = UInt64(seed)&*0x9E3779B97F4A7C15 | 1
  out.withUnsafeMutableBytes { (o: UnsafeMutableRawBufferPointer) in let q = o.bindMemory(to: UInt8.self).baseAddress!
    src.withUnsafeBytes { (b: UnsafeRawBufferPointer) in for y in 0..<h { let l = b.baseAddress!+y*row; for x in 0..<w { s ^= s << 13; s ^= s >> 7; s ^= s << 17
      let e = (Float(s & 0xFFFF)+Float(s >> 16 & 0xFFFF))/65535-1; let j = (y*w+x)*4
      for k in 0..<3 { let v = Float(l.load(fromByteOffset: x*8+k*2, as: UInt16.self))/257; q[j+k] = UInt8(max(0, min(255, v+e*2.6+0.5))) }; q[j+3] = 255 } } } }
  return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w*4, space: cs, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: CGDataProvider(data: out as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)! }
@discardableResult func save(_ i: CGImage, _ u: URL) -> Bool { let t = u.pathExtension == "heic" ? UTType.heic : .jpeg; guard let d = CGImageDestinationCreateWithURL(u as CFURL, t.identifier as CFString, 1, nil) else { return false }
  CGImageDestinationAddImage(d, i, [kCGImageDestinationLossyCompressionQuality: 0.98] as CFDictionary); return CGImageDestinationFinalize(d) }

