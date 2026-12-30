// Drawing kit. Design space 2560x1080, y down. S = 2 gives 5120x2160. See canvas() in fit.swift for other shapes.
import AppKit
import CoreImage
typealias F = CGFloat
typealias Duo = (Int, Int)
var W: F = 2560
var H: F = 1080
var S: F = 1
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
let ci = CIContext(options: [.workingColorSpace: cs, .outputColorSpace: cs, .cacheIntermediates: false])
struct RNG { var s: UInt64
  mutating func next() -> UInt64 { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s }
  mutating func u() -> F { F(next() % 100_000) / 100_000 }
  mutating func r(_ a: F, _ b: F) -> F { a + (b-a)*u() }
  mutating func i(_ n: Int) -> Int { Int((next() >> 7) % UInt64(n)) } }
struct Pal { let name: String, bg: Duo, ink: Int, a: Duo, b: Duo, c: Duo, n: Duo, d: Int, shade: Int, light: Bool }
var c: CGContext!          // current canvas
var p: Pal!                // current palette
var g = RNG(s: 1)          // seeded per day
var mirror: F = 1          // -1 while art is flipped
var doy = 1, yearDays = 365, level = false   // level: the seesaw on the first day of spring

func col(_ h: Int, _ a: F = 1) -> CGColor { CGColor(colorSpace: cs, components: [F(h>>16&255)/255, F(h>>8&255)/255, F(h&255)/255, a])! }
func layer(_ draw: (CGContext) -> Void) -> CGImage {
  let x = CGContext(data: nil, width: Int((W*S).rounded()), height: Int((H*S).rounded()), bitsPerComponent: 16, bytesPerRow: 0, space: cs,
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder16Little.rawValue)!
  x.translateBy(x: 0, y: H*S); x.scaleBy(x: S, y: -S); draw(x); return x.makeImage()! }
func put(_ x: CGContext, _ i: CGImage) { x.saveGState(); x.translateBy(x: 0, y: H); x.scaleBy(x: 1, y: -1); x.draw(i, in: CGRect(x: 0, y: 0, width: W, height: H)); x.restoreGState() }
func blur(_ i: CGImage, _ r: F) -> CGImage { let x = CIImage(cgImage: i)
  return ci.createCGImage(x.clampedToExtent().applyingGaussianBlur(sigma: Double(r*S)).cropped(to: x.extent), from: x.extent, format: .RGBA16, colorSpace: cs)! }
func lin(_ x: CGContext, _ a: CGPoint, _ b: CGPoint, _ s: [(F, CGColor)]) {
  x.drawLinearGradient(CGGradient(colorsSpace: cs, colors: s.map{$0.1} as CFArray, locations: s.map{$0.0})!, start: a, end: b, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]) }
func glow(_ q: CGPoint, _ r: F, _ h: Int, _ a: F) {
  c.drawRadialGradient(CGGradient(colorsSpace: cs, colors: [col(h, a), col(h, a*0.35), col(h, 0)] as CFArray, locations: [0, 0.45, 1])!, startCenter: q, startRadius: 0, endCenter: q, endRadius: r, options: []) }
func P(_ x: F, _ y: F) -> CGPoint { CGPoint(x: x, y: y) }

// paths
func circ(_ x: F, _ y: F, _ r: F) -> CGPath { CGPath(ellipseIn: CGRect(x: x-r, y: y-r, width: 2*r, height: 2*r), transform: nil) }
func oval(_ x: F, _ y: F, _ rx: F, _ ry: F) -> CGPath { CGPath(ellipseIn: CGRect(x: x-rx, y: y-ry, width: 2*rx, height: 2*ry), transform: nil) }
func box(_ x: F, _ y: F, _ w: F, _ h: F, _ r: F = 0) -> CGPath { let q = min(r, w/2, h/2); return CGPath(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerWidth: q, cornerHeight: q, transform: nil) }
func poly(_ v: [(F, F)]) -> CGPath { let m = CGMutablePath(); m.addLines(between: v.map { P($0.0, $0.1) }); m.closeSubpath(); return m }
func slice(_ x: F, _ y: F, _ r: F, _ a: F, _ b: F) -> CGPath { let m = CGMutablePath(); m.move(to: P(x, y)); m.addArc(center: P(x, y), radius: r, startAngle: a * .pi/180, endAngle: b * .pi/180, clockwise: false); m.closeSubpath(); return m }
func dome(_ x: F, _ y: F, _ r: F) -> CGPath { slice(x, y, r, 180, 360) }
func bowl(_ x: F, _ y: F, _ r: F) -> CGPath { slice(x, y, r, 0, 180) }
func arcp(_ x: F, _ y: F, _ r: F, _ a: F, _ b: F) -> CGPath { let m = CGMutablePath(); m.addArc(center: P(x, y), radius: r, startAngle: a * .pi/180, endAngle: b * .pi/180, clockwise: false); return m }
func pl(_ v: [(F, F)]) -> CGPath { let m = CGMutablePath(); m.addLines(between: v.map { P($0.0, $0.1) }); return m }
func thick(_ q: CGPath, _ w: F, _ cap: CGLineCap = .round) -> CGPath { q.copy(strokingWithWidth: w, lineCap: cap, lineJoin: .round, miterLimit: 4) }
func pill(_ x1: F, _ y1: F, _ x2: F, _ y2: F, _ w: F) -> CGPath { thick(pl([(x1, y1), (x2, y2)]), w) }
func rot(_ q: CGPath, _ x: F, _ y: F, _ deg: F) -> CGPath { var t = CGAffineTransform(translationX: x, y: y).rotated(by: deg * .pi/180).translatedBy(x: -x, y: -y); return q.copy(using: &t)! }
func arch(_ x: F, _ w: F, _ top: F, _ bottom: F) -> CGPath { let m = CGMutablePath(); m.move(to: P(x-w/2, bottom)); m.addLine(to: P(x-w/2, top+w/2))
  m.addArc(center: P(x, top+w/2), radius: w/2, startAngle: .pi, endAngle: 2 * .pi, clockwise: false); m.addLine(to: P(x+w/2, bottom)); m.closeSubpath(); return m }

// a paper cut-out: soft cast shadow plus gradient
func shp(_ q: CGPath, _ k: Duo, lift: F = 1, vertical: Bool = false) {
  let b = q.boundingBoxOfPath
  if lift > 0 { c.saveGState()
    c.setShadow(offset: CGSize(width: 20*lift*S*mirror, height: -24*lift*S), blur: 44*lift*S, color: col(p.shade, p.light ? 0.42 : 0.62))
    c.addPath(q); c.setFillColor(col(k.1)); c.fillPath(); c.restoreGState() }
  c.saveGState(); c.addPath(q); c.clip()
  lin(c, P(b.minX, b.minY), vertical ? P(b.minX, b.maxY) : P(b.maxX, b.maxY), [(0, col(k.0)), (1, col(k.1))]); c.restoreGState() }
func line(_ q: CGPath, _ w: F, _ k: Int, _ a: F = 1, dash: [F] = []) { c.saveGState(); c.addPath(q); c.setStrokeColor(col(k, a)); c.setLineWidth(w); c.setLineCap(.round); c.setLineJoin(.round)
  if !dash.isEmpty { c.setLineDash(phase: 0, lengths: dash) }; c.strokePath(); c.restoreGState() }
func clipped(_ q: CGPath, _ f: () -> Void) { c.saveGState(); c.addPath(q); c.clip(); f(); c.restoreGState() }

// contrast
func lum(_ h: Int) -> F { func f(_ v: Int) -> F { let x = F(v)/255; return x <= 0.03928 ? x/12.92 : pow((x+0.055)/1.055, 2.4) }; return 0.2126*f(h>>16&255)+0.7152*f(h>>8&255)+0.0722*f(h&255) }
func contrast(_ a: Int, _ b: Int) -> F { let x = lum(a), y = lum(b); return (max(x, y)+0.05)/(min(x, y)+0.05) }

// type
let face = "HelveticaNeue"
func attr(_ t: String, _ z: F, _ k: F, _ h: Int) -> NSAttributedString { NSAttributedString(string: t, attributes: [.font: NSFont(name: face, size: z)!, .kern: k, .foregroundColor: NSColor(cgColor: col(h))!]) }
func big(_ t: String, _ z: F, _ h: Int) -> NSAttributedString { let s = NSMutableAttributedString(attributedString: attr(t, z, -0.03*z, h))
  for pair in ["ry", "ay"] { if let r = t.range(of: pair) { s.addAttribute(.kern, value: pair == "ry" ? 0.012*z : -0.022*z, range: NSRange(location: t.distance(from: t.startIndex, to: r.lowerBound), length: 1)) } }; return s }
func ink(_ s: NSAttributedString) -> CGRect { let l = CTLineCreateWithAttributedString(s); return CTLineGetBoundsWithOptions(l, .useGlyphPathBounds) }
func drawLine(_ s: NSAttributedString, _ x: F, _ y: F) { c.saveGState(); c.textMatrix = CGAffineTransform(scaleX: 1, y: -1); c.textPosition = P(x, y); CTLineDraw(CTLineCreateWithAttributedString(s), c); c.restoreGState() }
/// optical: the ink, not the glyph box, touches x. Returns the ink's right edge.
@discardableResult func bigAt(_ t: String, _ z: F, _ x: F, _ y: F, right: Bool = false, _ h: Int? = nil) -> F { let s = big(t, z, h ?? p.ink), b = ink(s)
  let o = right ? x-b.maxX : x-b.minX; drawLine(s, o, y); return o+b.maxX }
func fit(_ t: String, _ z: F, _ w: F) -> F { let b = ink(big(t, z, 0)).width; return b > w ? z*w/b : z }
func small(_ t: String, _ z: F, _ x: F, _ y: F, _ h: Int? = nil) { drawLine(attr(t, z, -0.02*z, h ?? p.ink), x, y) }
func wrap(_ t: String, _ z: F, _ w: F) -> [String] {
  let words = t.split(separator: " ").map(String.init); func wd(_ s: String) -> F { ink(attr(s, z, -0.02*z, 0)).width }
  func go(_ lim: F) -> [String] { var o: [String] = [], cur = ""; for q in words { let n = cur.isEmpty ? q : cur+" "+q; if wd(n) > lim && !cur.isEmpty { o.append(cur); cur = q } else { cur = n } }; o.append(cur); return o }
  let base = go(w).count; var lim = w; while lim > 120 && go(lim-14).count == base && go(lim-14).allSatisfy({ wd($0) <= lim-14 }) { lim -= 14 }; return go(lim) }   // balanced lines
