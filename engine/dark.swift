// Dark mode: the same design at night. Every palette gets a deep background in its own hue and softened, still colorful shapes.
import AppKit
var dark = false
func hsv(_ h: Int) -> (F, F, F) { let k = NSColor(cgColor: col(h))!.usingColorSpace(.sRGB)!; return (k.hueComponent, k.saturationComponent, k.brightnessComponent) }
func hex(_ h: F, _ s: F, _ v: F) -> Int { let k = NSColor(colorSpace: .sRGB, hue: h, saturation: min(1, s), brightness: min(1, v), alpha: 1).usingColorSpace(.sRGB)!
  return Int((k.redComponent*255).rounded()) << 16 | Int((k.greenComponent*255).rounded()) << 8 | Int((k.blueComponent*255).rounded()) }
func mix(_ a: Int, _ b: Int, _ t: F) -> Int { var o = 0; for s in [16, 8, 0] { let x = F(a >> s & 255), y = F(b >> s & 255); o |= Int((x+(y-x)*t).rounded()) << s }; return o }
func toLum(_ h: F, _ s: F, _ target: F) -> Int { var lo: F = 0, hi: F = 1; for _ in 0..<24 { let m = (lo+hi)/2; if lum(hex(h, s, m)) < target { lo = m } else { hi = m } }; return hex(h, s, hi) }
func night(_ q: Pal) -> Pal {
  var (h, s, _) = hsv(q.bg.1); if q.name == "peach" { h = 0.90; s = 0.42 }   // mulberry, so not every warm day turns brown
  let sat = q.light ? min(0.78, s*1.55) : min(0.85, s)
  let b0 = toLum(h, sat, 0.0045), b1 = toLum(h, sat*0.92, 0.0175), ink = 0xEFE7D8
  func up(_ k: Int, _ need: F) -> Int { var x = mix(k, b0, 0.10), n = 0; while contrast(x, b1) < need && n < 40 { let (a, b, c) = hsv(x); x = c < 0.97 ? hex(a, b, c+0.04) : mix(x, 0xFFFFFF, 0.06); n += 1 }; return x }
  func duo(_ d: Duo) -> Duo { (up(d.0, 3.6), up(d.1, 2.3)) }
  return Pal(name: q.name, bg: (b0, b1), ink: ink, a: duo(q.a), b: duo(q.b), c: duo(q.c), n: (0xDDD4C3, 0xAFA594), d: mix(b1, ink, 0.17), shade: 0x000000, light: false) }
/// big plates (radio, record player, clock, porthole) turn from cream to slate
func plate() -> Duo { dark ? (mix(p.bg.1, p.ink, 0.21), mix(p.bg.1, p.ink, 0.11)) : p.n }
