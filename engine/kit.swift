// DayCal 4 drawing kit: flat shapes on a flat ground. Design units, y down; the short side is always at least 1080.
import AppKit
typealias F = CGFloat
struct RNG { var s: UInt64
  init(_ v: UInt64) { s = (v &+ 0x9E3779B97F4A7C15) &* 0xBF58476D1CE4E5B9; if s == 0 { s = 1 }; for _ in 0..<8 { _ = next() } }
  mutating func next() -> UInt64 { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s }
  mutating func i(_ n: Int) -> Int { Int((next() >> 7) % UInt64(max(1, n))) }   // with nothing to choose it gives 0 instead of failing
  mutating func u() -> F { F(next() >> 7 & 0xFFFFF)/F(0x100000) }
  mutating func f(_ a: F, _ b: F) -> F { a+(b-a)*u() }
  mutating func pick<T>(_ a: [T]) -> T { a[i(a.count)] } }
var W: F = 2560, H: F = 1080, c: CGContext! = nil
func col(_ h: Int, _ a: F = 1) -> CGColor { CGColor(srgbRed: F(h >> 16 & 255)/255, green: F(h >> 8 & 255)/255, blue: F(h & 255)/255, alpha: a) }
func mix(_ a: Int, _ b: Int, _ t: F) -> Int { var o = 0; for s in [16, 8, 0] { let x = F(a >> s & 255), y = F(b >> s & 255); o |= Int((x+(y-x)*t).rounded()) << s }; return o }
func lum(_ h: Int) -> F { func l(_ v: Int) -> F { let x = F(v)/255; return x <= 0.04045 ? x/12.92 : pow((x+0.055)/1.055, 2.4) }; return 0.2126*l(h >> 16 & 255)+0.7152*l(h >> 8 & 255)+0.0722*l(h & 255) }
func contrast(_ a: Int, _ b: Int) -> F { let x = lum(a), y = lum(b); return (max(x, y)+0.05)/(min(x, y)+0.05) }

func fill(_ p: CGPath, _ h: Int) { c.addPath(p); c.setFillColor(col(h)); c.fillPath() }
func box(_ x: F, _ y: F, _ w: F, _ h: F) -> CGPath { CGPath(rect: CGRect(x: x, y: y, width: w, height: h), transform: nil) }
func circ(_ x: F, _ y: F, _ r: F) -> CGPath { CGPath(ellipseIn: CGRect(x: x-r, y: y-r, width: 2*r, height: 2*r), transform: nil) }
func oval(_ x: F, _ y: F, _ a: F, _ b: F) -> CGPath { CGPath(ellipseIn: CGRect(x: x-a, y: y-b, width: 2*a, height: 2*b), transform: nil) }
func poly(_ p: [(F, F)]) -> CGPath { let q = CGMutablePath(); q.addLines(between: p.map { CGPoint(x: $0.0, y: $0.1) }); q.closeSubpath(); return q }
/// pie slice; degrees run clockwise on screen, 0 is right, 270 is up
func pie(_ x: F, _ y: F, _ r: F, _ a: F, _ b: F) -> CGPath { let q = CGMutablePath(); q.move(to: CGPoint(x: x, y: y)); q.addArc(center: CGPoint(x: x, y: y), radius: r, startAngle: a * .pi/180, endAngle: b * .pi/180, clockwise: false); q.closeSubpath(); return q }
func stroke(_ p: CGPath, _ w: F, _ h: Int, round: Bool = false) { c.addPath(p); c.setLineCap(round ? .round : .butt); c.setLineJoin(round ? .round : .miter); c.setLineWidth(w); c.setStrokeColor(col(h)); c.strokePath() }
func arc(_ x: F, _ y: F, _ r: F, _ a: F, _ b: F, _ w: F, _ h: Int, round: Bool = false) { let q = CGMutablePath(); q.addArc(center: CGPoint(x: x, y: y), radius: r, startAngle: a * .pi/180, endAngle: b * .pi/180, clockwise: false); stroke(q, w, h, round: round) }
func line(_ p: [(F, F)], _ w: F, _ h: Int, round: Bool = false) { let q = CGMutablePath(); q.addLines(between: p.map { CGPoint(x: $0.0, y: $0.1) }); stroke(q, w, h, round: round) }
func inside(_ p: CGPath, _ f: () -> Void) { c.saveGState(); c.addPath(p); c.clip(); f(); c.restoreGState() }
func at(_ x: F, _ y: F, _ s: F = 1, turn: F = 0, flip: Bool = false, _ f: () -> Void) { c.saveGState(); c.translateBy(x: x, y: y); c.rotate(by: turn * .pi/180); c.scaleBy(x: flip ? -s : s, y: s); f(); c.restoreGState() }
/// the only shadow in the system: one sheet lying on another
func lifted(_ f: () -> Void) { let k = c.ctm.a == 0 ? 1 : abs(c.ctm.a); c.saveGState(); c.setShadow(offset: CGSize(width: 0, height: -16*k), blur: 40*k, color: col(0x000000, 0.22)); f(); c.restoreGState() }
