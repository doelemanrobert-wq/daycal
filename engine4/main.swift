// render <out folder> <pixels wide> <all | MM | MM-DD,...> [--ratio 2.37037] [--dark] [--mac 1] [--year 2027] [--list]
import AppKit
let a = CommandLine.arguments; func opt(_ n: String) -> String? { a.firstIndex(of: n).map { a[$0+1] } }
let year = Int(opt("--year") ?? "2027")!, mac = UInt64(opt("--mac") ?? "1")!, days = plan(year, mac: mac); dark = a.contains("--dark")
showDate = !a.contains("--nodate"); showDay = !a.contains("--noday"); showCount = !a.contains("--nocount"); showQuote = !a.contains("--noquote")
if let f = opt("--font") { face = faces.first { $0.name == f }! }
if a.contains("--list") { for d in days { print(d.doy, "\(d.m)-\(d.d)", d.kind, d.scene, pals[d.pal].name, d.layout, d.flip, d.quote, separator: "|") }; exit(0) }
let r = F(Double(opt("--ratio") ?? "2.37037")!); try? FileManager.default.createDirectory(atPath: a[1], withIntermediateDirectories: true)
for d in days { let k = String(format: "%02d-%02d", d.m, d.d); guard a[3] == "all" || a[3].split(separator: ",").contains(where: { k.hasPrefix($0) }) else { continue }
  autoreleasepool { let im = compose(d, px: Int(a[2])!, ratio: r), u = URL(fileURLWithPath: "\(a[1])/\(k).png"); let q = CGImageDestinationCreateWithURL(u as CFURL, "public.png" as CFString, 1, nil)!; CGImageDestinationAddImage(q, im, nil); CGImageDestinationFinalize(q) } }
