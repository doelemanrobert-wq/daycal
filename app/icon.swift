import AppKit
let n = 1024, cs = CGColorSpace(name: CGColorSpace.sRGB)!, c = CGContext(data: nil, width: n, height: n, bitsPerComponent: 8, bytesPerRow: 0, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
func k(_ h: Int, _ a: CGFloat = 1) -> CGColor { CGColor(colorSpace: cs, components: [CGFloat(h>>16&255)/255, CGFloat(h>>8&255)/255, CGFloat(h&255)/255, a])! }
func g(_ a: Int, _ b: Int) { c.drawLinearGradient(CGGradient(colorsSpace: cs, colors: [k(a), k(b)] as CFArray, locations: [0, 1])!, start: CGPoint(x: 200, y: 924), end: CGPoint(x: 800, y: 100), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]) }
c.addPath(CGPath(roundedRect: CGRect(x: 100, y: 100, width: 824, height: 824), cornerWidth: 186, cornerHeight: 186, transform: nil)); c.clip(); g(0x3A66EE, 0x1D3FB8)
for i in 0..<3 { c.setStrokeColor(k(0xFBF1DF, 0.55-CGFloat(i)*0.14)); c.setLineWidth(8); c.strokeEllipse(in: CGRect(x: 512-320-CGFloat(i)*62, y: 330-320-CGFloat(i)*62, width: 640+CGFloat(i)*124, height: 640+CGFloat(i)*124)) }
c.saveGState(); c.setShadow(offset: CGSize(width: 14, height: -18), blur: 50, color: k(0x050B33, 0.7)); c.setFillColor(k(0xFF6A2E)); c.fillEllipse(in: CGRect(x: 262, y: 80, width: 500, height: 500)); c.restoreGState()
c.saveGState(); c.addEllipse(in: CGRect(x: 262, y: 80, width: 500, height: 500)); c.clip(); g(0xFF5426, 0xFFA63F); c.restoreGState()
c.setFillColor(k(0x101C5C)); c.fill(CGRect(x: 0, y: 0, width: 1024, height: 330))
try NSBitmapImageRep(cgImage: c.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
