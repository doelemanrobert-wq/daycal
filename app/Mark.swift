// The DayCal mark: today's wallpaper with a dot and a wave, and the next one under its turned corner.
// Everything is in an 18 x 18 box, y down; the edges are on whole points, so they stay crisp.
import AppKit
enum Mark {
  static func poly(_ v: [(CGFloat, CGFloat)]) -> CGPath { let m = CGMutablePath(); m.addLines(between: v.map { CGPoint(x: $0.0, y: $0.1) }); m.closeSubpath(); return m }
  static let sheet = poly([(1, 2), (17, 2), (17, 10.9), (12.9, 15), (1, 15)])
  static let next = poly([(17, 12.6), (17, 15), (14.6, 15)])
  static let dot = CGPath(ellipseIn: CGRect(x: 3, y: 3, width: 4, height: 4), transform: nil)
  /// the band between two waves, `h` thick
  static func wave(_ h: CGFloat = 1.7) -> CGPath { let m = CGMutablePath(); func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }
    m.move(to: p(0, 9.8)); m.addCurve(to: p(18, 5.9), control1: p(5, 6.3), control2: p(9.5, 12.2)); m.addLine(to: p(18, 5.9+h)); m.addCurve(to: p(0, 9.8+h), control1: p(9.5, 12.2+h), control2: p(5, 6.3+h)); m.closeSubpath(); return m }
  /// for the menu bar: one color, macOS picks it
  static let menuBar: NSImage = { let i = NSImage(size: NSSize(width: 18, height: 18), flipped: true) { _ in let c = NSGraphicsContext.current!.cgContext
      c.beginTransparencyLayer(auxiliaryInfo: nil); c.setFillColor(.black); for q in [sheet, next] { c.addPath(q); c.fillPath() }
      c.setBlendMode(.clear); for q in [dot, wave()] { c.addPath(q); c.fillPath() }; c.endTransparencyLayer(); return true }; i.isTemplate = true; return i }()
}
