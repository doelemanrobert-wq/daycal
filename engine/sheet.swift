// sheet out.jpg cols cellW files...   contact sheet
import AppKit
let a = CommandLine.arguments, n = Int(a[2])!, w = CGFloat(Double(a[3])!), f = Array(a[4...]), h0 = NSBitmapImageRep(data: try! Data(contentsOf: URL(fileURLWithPath: f[0])))!, h = w*CGFloat(h0.pixelsHigh)/CGFloat(h0.pixelsWide), rows = (f.count+n-1)/n, pad: CGFloat = 6
let c = CGContext(data: nil, width: Int((w+pad)*CGFloat(n)), height: Int((h+pad)*CGFloat(rows)), bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
c.interpolationQuality = .high
for (i, p) in f.enumerated() { autoreleasepool { let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: p) as CFURL, nil)!; let o = [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceThumbnailMaxPixelSize: Int(w*1.5)] as CFDictionary
  c.draw(CGImageSourceCreateThumbnailAtIndex(s, 0, o)!, in: CGRect(x: CGFloat(i % n)*(w+pad), y: CGFloat(rows-1-i/n)*(h+pad), width: w, height: h)) } }
try NSBitmapImageRep(cgImage: c.makeImage()!).representation(using: .jpeg, properties: [.compressionFactor: 0.88])!.write(to: URL(fileURLWithPath: a[1]))
