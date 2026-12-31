// render <out folder> <pixels wide> <all | MM | MM-DD,...> [--ratio 2.37037] [--dark] [--mac 1] [--year 2027] [--again 2] [--font "Lora"] [--words facts] [--nodate --noday --nocount] [--list]
// render --check: plans many random years and reports repeats and balance
import AppKit
let a = CommandLine.arguments; func opt(_ n: String) -> String? { a.firstIndex(of: n).map { a[$0+1] } }
if a.contains("--check") { var kinds: [Kind: Int] = [:], sceneTwice = 0, palTwice = 0, thrice = 0, dupQ = 0, dupF = 0, total = 0, strange = 0, all = Set<String>(), same = 0, count = 0, borrowed = 0, redo = 0
  let own = Bank(["quotes.txt"], general: ["any", "cradle", "radio"]).full
  for m in 0..<40 { let y = 2026+m*3 % 75, mac = UInt64(m)*918_273_645+7, p = plan(y, mac: mac); total += p.count; count += 1; all.insert(p.map { "\($0.scene)\($0.pal)\($0.layout)" }.joined())
    for (i, d) in p.enumerated() { kinds[d.kind, default: 0] += 1; if d.quote.isEmpty || d.fact.isEmpty { strange += 1 }
      if !d.special, own[subject(d.scene)]?.contains(d.quote) != true, !(own["any"]!+own["cradle"]!+own["radio"]!).contains(d.quote) { borrowed += 1 }
      if i > 0 { if subject(p[i-1].scene) == subject(d.scene) { sceneTwice += 1 }; if p[i-1].pal == d.pal { palTwice += 1 } }; if i > 1 && p[i-1].kind == d.kind && p[i-2].kind == d.kind { thrice += 1 } }
    let q = p.filter { !$0.special }.map(\.quote), f = p.filter { !$0.special }.map(\.fact); dupQ += q.count-Set(q).count; dupF += f.count-Set(f).count
    if plan(y, mac: mac).map(\.seed) != p.map(\.seed) { same += 1 }
    for i in Set(stride(from: m, to: 365, by: 40)).union(p.indices.filter { p[$0].special }) { var before = p[i]; for n in 1...8 { let r = remake(p, i, mac: mac, times: n); if subject(r.scene) == subject(before.scene) || r.pal == before.pal || r.quote == before.quote || r.fact == before.fact || r.layout == before.layout || r.label != p[i].label { redo += 1 }; before = r } } }
  // every text has to fit its column in every font
  var wide = 0; for f in faces { face = f; for t in Bank(["quotes.txt", "facts.txt"], general: []).full.values.flatMap({ $0 })+specialDays.values.flatMap({ [$0.quote, $0.fact] }) { for l in wrap(t) { let w = width(l, 27, 0); if w > 760 { wide += 1; print("wide", f.name, Int(w), l) } } } }
  print("texts too wide: \(wide)")
  print("years \(count), days \(total), different \(all.count); kinds \(kinds.map { "\($0.key) \($0.value*100/total)%" }.sorted()); subject twice in a row \(sceneTwice), colors twice in a row \(palTwice), same kind three times \(thrice)")
  print("quotes repeated per year \(Double(dupQ)/40), facts \(Double(dupF)/40), quotes borrowed from another subject \(Double(borrowed)/40); empty texts \(strange); not reproducible \(same); redraws too alike \(redo)"); exit(sceneTwice+palTwice+dupQ+dupF+strange+same+redo+wide == 0 ? 0 : 1) }
// render --draw-all <mac>: really draws every day of a year, small, in every shape, with and without the date; a crash or a missing drawing fails
if let v = opt("--draw-all") { let mac = UInt64(v)!, y = 2026+Int(mac % 40), p = plan(y, mac: mac); var n = 0
  for (j, r) in [2.37, 3.556, 1.778, 1.6, 1.54, 1.25].enumerated() { for i in p.indices { autoreleasepool { let d = i % 3 == 0 ? remake(p, i, mac: mac, times: 1+i % 5) : p[i]; dark = (i+j) % 2 == 0; face = faces[(i+j) % faces.count]; words = Words.allCases[(i/2+j) % 4]
    let hide = (i+j) % 7; showDate = hide > 1; showDay = hide != 0 && hide != 3; showCount = hide != 0 && hide != 4; if compose(d, px: 96, ratio: F(r)).width == 96 { n += 1 } } } }
  print("mac \(mac), \(y): \(n) of \(p.count*6) drawn"); exit(n == p.count*6 ? 0 : 1) }
let year = Int(opt("--year") ?? "2027")!, mac = UInt64(opt("--mac") ?? "1")!, days = plan(year, mac: mac); dark = a.contains("--dark")
showDate = !a.contains("--nodate"); showDay = !a.contains("--noday"); showCount = !a.contains("--nocount"); words = Words(rawValue: opt("--words") ?? "quotes")!
if let f = opt("--font") { face = faces.first { $0.name == f }! }
if a.contains("--list") { for d in days { print(d.doy, "\(d.m)-\(d.d)", d.kind, d.scene, pals[d.pal].name, d.layout, d.flip, d.quote, d.fact, separator: "|") }; exit(0) }
let r = F(Double(opt("--ratio") ?? "2.37037")!), n = Int(opt("--again") ?? "0")!; try? FileManager.default.createDirectory(atPath: a[1], withIntermediateDirectories: true)
for (i, d) in days.enumerated() { let k = String(format: "%02d-%02d", d.m, d.d); guard a[3] == "all" || (a[3] == "special" && d.special) || a[3].split(separator: ",").contains(where: { k.hasPrefix($0) }) else { continue }
  autoreleasepool { let im = compose(remake(days, i, mac: mac, times: n), px: Int(a[2])!, ratio: r), u = URL(fileURLWithPath: "\(a[1])/\(k).png"); let q = CGImageDestinationCreateWithURL(u as CFURL, "public.png" as CFString, 1, nil)!; CGImageDestinationAddImage(q, im, nil); CGImageDestinationFinalize(q) } }
