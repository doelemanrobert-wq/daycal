// Draws the app icon: the mark in paper colors. Built together with Mark.swift.
import AppKit
let n = 1024, cs = CGColorSpace(name: CGColorSpace.sRGB)!, c = CGContext(data: nil, width: n, height: n, bitsPerComponent: 8, bytesPerRow: 0, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
c.translateBy(x: 0, y: 1024); c.scaleBy(x: 1, y: -1)
func k(_ h: Int, _ a: CGFloat = 1) -> CGColor { CGColor(colorSpace: cs, components: [CGFloat(h>>16&255)/255, CGFloat(h>>8&255)/255, CGFloat(h&255)/255, a])! }
func P(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }
func fill(_ q: CGPath, _ a: Int, _ b: Int, shadow: CGFloat = 0) { let r = q.boundingBoxOfPath
  if shadow > 0 { c.saveGState(); c.setShadow(offset: CGSize(width: 10, height: -14), blur: 34, color: k(0x050B33, shadow)); c.addPath(q); c.setFillColor(k(b)); c.fillPath(); c.restoreGState() }
  c.saveGState(); c.addPath(q); c.clip(); c.drawLinearGradient(CGGradient(colorsSpace: cs, colors: [k(a), k(b)] as CFArray, locations: [0, 1])!, start: P(r.minX, r.minY), end: P(r.maxX, r.maxY), options: []); c.restoreGState() }
func below(_ y0: CGFloat, _ y1: CGFloat, _ a: CGFloat, _ b: CGFloat) -> CGPath { let m = CGMutablePath(); m.move(to: P(60, y0)); m.addCurve(to: P(964, y1), control1: P(330, y0-a), control2: P(560, y1+b)); m.addLine(to: P(964, 964)); m.addLine(to: P(60, 964)); m.closeSubpath(); return m }
c.addPath(CGPath(roundedRect: CGRect(x: 100, y: 100, width: 824, height: 824), cornerWidth: 186, cornerHeight: 186, transform: nil)); c.clip()
fill(CGPath(rect: CGRect(x: 100, y: 100, width: 824, height: 824), transform: nil), 0xFFC93E, 0xF9A21E)          // tomorrow
let sheet = Mark.poly([(60, 60), (964, 60), (964, 640), (640, 964), (60, 964)])
c.saveGState(); c.setShadow(offset: CGSize(width: 16, height: -18), blur: 40, color: k(0x6B2A05, 0.55)); c.addPath(sheet); c.setFillColor(k(0x1D3FB8)); c.fillPath(); c.restoreGState()
c.saveGState(); c.addPath(sheet); c.clip()                                                                      // today
fill(sheet, 0x3F6CF2, 0x1D3FB8); fill(CGPath(ellipseIn: CGRect(x: 236, y: 218, width: 236, height: 236), transform: nil), 0xFF5426, 0xFF8A35, shadow: 0.55)
fill(below(610, 395, 210, 330), 0xFFF6E6, 0xEFDDC0, shadow: 0.5); fill(below(745, 530, 210, 330), 0x1B2F86, 0x101C5C, shadow: 0.45); c.restoreGState()
try NSBitmapImageRep(cgImage: c.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
