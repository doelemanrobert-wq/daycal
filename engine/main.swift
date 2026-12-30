// render <outdir> <width in pixels> <all|MM-DD,...|i/n> [--ratio 1.6] [--dark] [--nocount] [--noquote] [--year 2028] [--jpg] [--list]
import AppKit
let A = CommandLine.arguments, year = A.firstIndex(of: "--year").map { Int(A[$0+1])! } ?? 2027, days = plan(year); dark = A.contains("--dark"); showCount = !A.contains("--nocount"); showQuote = !A.contains("--noquote")
if A.contains("--list") { for d in days { print([String(d.doy), d.yr+"-"+d.key, d.wd, d.scene, d.pal, "\(d.layout)", d.flip ? "flip" : "-", "\(d.light)", d.label, d.quote].joined(separator: "|")) }; exit(0) }
let out = URL(fileURLWithPath: A[1]); canvas(F(Double(A[2])!), A.firstIndex(of: "--ratio").map { F(Double(A[$0+1])!) } ?? 2560/1080); let sel = A[3]
var todo = days
if sel.contains("/") { let v = sel.split(separator: "/").map { Int($0)! }; todo = todo.enumerated().filter { $0.offset % v[1] == v[0] }.map { $0.element } }
else if sel != "all" { let want = Set(sel.split(separator: ",").map(String.init)); todo = todo.filter { want.contains($0.key) } }
for d in todo { autoreleasepool { let u = out.appendingPathComponent("\(d.yr)-\(d.key).\(A.contains("--jpg") ? "jpg" : "heic")"); if !save(grain(art(d), d.doy), u) { print("could not write \(u.path)"); exit(1) } } }
