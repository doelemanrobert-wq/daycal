// The three designs that were approved first, now drawn by the engine for any screen shape.
import AppKit
enum Approved {
  static let L: F = 110; static var R: F { W-110 }; static var colW: F { (W-220)/6 }
  static func k(_ a: Int, _ b: Int) -> Int { dark ? b : a }
  static func text(_ c: CGContext, _ t: String, _ x: F, _ base: F, _ size: F, _ color: CGColor, kern: F = 0) {
    let l = CTLineCreateWithAttributedString(NSAttributedString(string: t, attributes: [.font: NSFont(name: face, size: size)!, .foregroundColor: NSColor(cgColor: color)!, .kern: kern]))
    c.saveGState(); c.textMatrix = CGAffineTransform(scaleX: 1, y: -1); c.textPosition = P(x, base); CTLineDraw(l, c); c.restoreGState() }
  static func width(_ t: String, _ size: F, _ kern: F) -> F { NSAttributedString(string: t, attributes: [.font: NSFont(name: face, size: size)!, .kern: kern]).size().width - kern }
  static func paper(_ c: CGContext, _ q: CGPath, _ s: [(F, CGColor)], from a: CGPoint, to b: CGPoint, shadow: CGColor, dx: F, dy: F, soft: F) {
    put(c, blur(layer { m in m.translateBy(x: dx, y: dy); m.addPath(q); m.setFillColor(shadow); m.fillPath() }, soft)); c.saveGState(); c.addPath(q); c.clip(); lin(c, a, b, s); c.restoreGState() }
  static func captions(_ c: CGContext, _ rows: [(F, [String])], _ h: CGColor) { for (i, ls) in rows where i == 0 || showCount { for (j, t) in ls.enumerated() { text(c, t, L+colW*i, 118+capY+F(j)*34, 27, h, kern: -0.3) } } }

  static func swiss() -> CGImage {
    let cream = col(k(0xFBF1DF, 0xEFE7D8)), base: F = 560+E*0.2, sunR: F = 530*grow(1.3), sun = P(L+colW*4.5, H+160*grow(1.3)), disc = CGRect(x: sun.x-sunR, y: sun.y-sunR, width: sunR*2, height: sunR*2)
    let discShadow = blur(layer { c in c.setFillColor(col(k(0x050B33, 0), dark ? 0.8 : 0.75)); c.fillEllipse(in: disc.offsetBy(dx: -46, dy: 34)) }, 34)
    let panes = blur(layer { c in c.setFillColor(col(0xFFFFFF)); spreadLight(c); let k: F = -1.55
      for (x, w) in [(1230.0, 170.0), (1480.0, 430.0), (2000.0, 430.0), (2520.0, 700.0), (3310.0, 420.0)] as [(F, F)] { for (a, b) in [(-80.0, 470.0), (520.0, 1200.0)] as [(F, F)] {
        c.addLines(between: [P(x+a*k, a), P(x+w+a*k, a), P(x+w+b*k, b), P(x+b*k, b)]); c.closePath() } }; c.fillPath() }, 32)
    func shade(_ h: CGColor) -> CGImage { layer { m in m.setFillColor(h); m.fill(CGRect(x: 0, y: 0, width: W, height: H)); m.setBlendMode(.destinationOut); put(m, panes) } }
    let print = layer { c in
      text(c, "1", L-34, base, 440, cream); text(c, "Januar", L+colW, base, 226, cream, kern: -7.5); text(c, "y", L+colW+width("Januar", 226, -7.5)+6, base, 226, cream); text(c, "2027", R-width("2027", 226, -11)+6, base, 226, cream, kern: -11)
      captions(c, [(0, ["Friday"]), (1, ["Day 1", "of 365"]), (2, ["364", "to go"])], cream)
      let q = H-174-E*0.2; if showQuote { text(c, "Day one.", L, q-56, 46, cream, kern: -1); text(c, "Nothing has gone wrong yet.", L, q, 46, cream, kern: -1) }
      c.setBlendMode(.sourceAtop); put(c, shade(col(0x3E58C8, 0.20))) }
    return layer { c in lin(c, .zero, P(W, H), [(0, col(k(0x1D3FB8, 0x060C24))), (1, col(k(0x3A66EE, 0x16265C)))])
      c.setStrokeColor(col(k(0xFBF1DF, 0xEFE7D8), 0.13)); c.setLineWidth(1.2)
      for i in 0...6 { let x = L+colW*F(i); c.move(to: P(x, 0)); c.addLine(to: P(x, H)) }; for y in [base-318, base] { c.move(to: P(0, y)); c.addLine(to: P(W, y)) }; c.strokePath()
      c.saveGState(); c.setBlendMode(.multiply); put(c, shade(col(0x0B1450, 0.48))); c.restoreGState(); put(c, discShadow)
      c.saveGState(); c.addEllipse(in: disc); c.clip(); lin(c, P(0, disc.minY), P(0, H), [(0, col(k(0xFF5426, 0xEC4E25))), (1, col(k(0xFFA63F, 0xE8983C)))]); put(c, shade(col(0xC4203A, 0.50))); c.restoreGState()
      let glow = layer { m in lin(m, .zero, P(W, 0), [(0, col(0xFFD9A0, 0.06)), (1, col(0xFFD9A0, 0.24))]); m.setBlendMode(.destinationIn); put(m, panes) }
      c.saveGState(); c.setBlendMode(.softLight); put(c, glow); c.restoreGState(); put(c, print) } }

  static func balance() -> CGImage {
    let ink = col(k(0x1B1A1C, 0xEFE7D8)), sh = dark ? col(0, 0.6) : col(0x6B4A2C, 0.42), piv: F = 1735+X/2, beam: F = 676+E*0.72, r: F = 196, arm: F = 500
    let dusk = blur(layer { c in c.setFillColor(col(0xA9683F, 0.40)); for (x, w) in [(1810+X/2, 150), (2040+X/2, 900+X)] as [(F, F)] { let k: F = -0.62
      c.addPath(poly([(x+(-80-beam)*k, -80), (x+w+(-80-beam)*k, -80), (x+w+(H+80-beam)*k, H+80), (x+(H+80-beam)*k, H+80)])) }; c.fillPath() }, 30)
    return layer { c in lin(c, P(0, 0), P(W, H), [(0, col(k(0xF6EBD6, 0x0E0B08))), (1, col(k(0xEFD9B8, 0x2A2119)))])
      for i in 0..<7 { c.setStrokeColor(dark ? col(0xEFE7D8, 0.24) : col(0x1B1A1C, 0.20)); c.setLineWidth(1.5); c.addArc(center: P(piv, beam), radius: 254+F(i)*82, startAngle: .pi, endAngle: 2 * .pi, clockwise: false); c.strokePath() }
      func pap(_ q: CGPath, _ s: Duo, _ a: CGPoint, _ b: CGPoint) { paper(c, q, [(0, col(s.0)), (1, col(s.1))], from: a, to: b, shadow: sh, dx: -34, dy: 40, soft: 24) }
      pap(poly([(piv, beam+34), (piv+300, H+60), (piv-300, H+60)]), dark ? (0xDE3E2B, 0xB42820) : (0xF0402B, 0xC92A22), P(0, beam), P(0, H))
      pap(box(piv-arm-215, beam, (arm+215)*2, 34), dark ? (0x6A6055, 0x4C443B) : (0x2B2A2E, 0x1B1A1C), P(0, beam), P(0, beam+34))
      let d = P(piv-arm, beam-r), n = P(piv+arm, beam-r)
      pap(circ(d.x, d.y, r), dark ? (0xEEB532, 0xDE8D1E) : (0xFFC22E, 0xF59A1B), P(d.x+140, d.y-180), P(d.x-140, d.y+180)); pap(circ(n.x, n.y, r), (0xFBF1DF, 0xFBF1DF), P(n.x+140, n.y-180), P(n.x-140, n.y+180))
      c.saveGState(); c.addPath(circ(n.x, n.y, r+1)); c.clip(); c.addPath(circ(n.x-74, n.y+46, r)); c.clip(); lin(c, P(n.x+100, n.y-150), P(n.x-140, n.y+180), [(0, col(k(0x2E55B8, 0x4A74E0))), (1, col(k(0x12235F, 0x24429A)))]); c.restoreGState()
      c.saveGState(); c.setBlendMode(.multiply); put(c, dusk); c.restoreGState()
      c.saveGState(); c.addPath(circ(n.x, n.y, r)); c.clip(); let cres = CGMutablePath(); cres.addRect(CGRect(x: 0, y: 0, width: W, height: H)); cres.addPath(circ(n.x-74, n.y+46, r)); c.addPath(cres); c.clip(using: .evenOdd)
      c.setFillColor(dark ? col(0xE6DDCB, 0.9) : col(0xFFF6E4, 0.85)); c.fill(CGRect(x: 0, y: 0, width: W, height: H)); c.restoreGState()
      for (i, t) in ["20", "March", "2027"].enumerated() { text(c, t, L-(i == 1 ? 17 : 5), 420+E*0.1+F(i)*204, 226, ink, kern: -7) }
      captions(c, [(0, ["Saturday"]), (1, ["Day 79", "of 365"]), (2, ["286", "to go"])], ink)
      if showQuote { text(c, "Day and night, finally", L, textBottom-48, 40, ink, kern: -0.8); text(c, "agreeing on something.", L, textBottom, 40, ink, kern: -0.8) } } }

  static func stairs() -> CGImage {
    let cream = col(0xFBF1DF), green = col(k(0x0B3328, 0x04160F)), sh = col(0x03140F, 0.55), size: F = 212, kn: F = -6, t = E*0.6, br: F = 62
    let steps: [(F, F)] = [(0, 880+t), (600+X/4, 712+t), (1800+X/2, 544+t)], marks: [(String, F)] = [("13", L-8), ("September", 640+X/4), ("2027", 1846+X/2)], hits = [P(500+X/4, 880+t), P(1729+X/2, 712+t), P(2412+X/2, 544+t)]
    return layer { c in lin(c, P(0, H), P(W, 0), [(0, col(k(0x0C3A2D, 0x03110C))), (0.55, col(k(0x14624A, 0x08251B))), (1, col(k(0x2A9470, 0x0F382B)))])
      put(c, blur(layer { m in spreadLight(m); m.setFillColor(col(0xD9FFD0, dark ? 0.07 : 0.20)); m.addPath(poly([(-100, -60), (420, -60), (2100, 1140), (1100, 1140)])); m.addPath(poly([(560, -60), (760, -60), (2620, 1140), (2320, 1140)])); m.fillPath() }, 30))
      c.setStrokeColor(col(0xFBF1DF, 0.75)); c.setLineWidth(2.5)
      func hop(_ a: CGPoint, _ b: CGPoint, _ pk: F) { c.move(to: P(a.x, a.y-br)); c.addCurve(to: P(b.x, b.y-br), control1: P(a.x+(b.x-a.x)*0.12, pk+t), control2: P(a.x+(b.x-a.x)*0.80, pk+t)); c.strokePath() }
      hop(P(-160, 1000+t), hits[0], 300); hop(hits[0], hits[1], 170); hop(hits[1], hits[2], 60)
      for (i, (x, y)) in steps.enumerated().reversed() { let next = i < 2 ? steps[i+1].0 : W+80, a = dark ? [0xD85C76, 0xE0778C, 0xE896A3] : [0xF5718A, 0xF98DA0, 0xFFB0BA], b = dark ? [0xAE3454, 0xBE4866, 0xCC6A80] : [0xD9436A, 0xE85C7E, 0xF27F97]
        paper(c, box(x-(i == 0 ? 80 : 0), y, next-x+(i == 0 ? 80 : 0), H-y+80), [(0, col(a[i])), (1, col(b[i]))], from: P(0, y), to: P(0, H), shadow: col(0x7A0F3C, 0.55), dx: 26, dy: 22, soft: 24) }
      for (i, h) in hits.dropLast().enumerated() { c.addPath(circ(h.x, h.y-br, br)); c.setStrokeColor(col(0xFFC53A, 0.55+F(i)*0.3)); c.setLineWidth(2.5); c.strokePath() }
      let b = P(hits[2].x, hits[2].y-br); paper(c, circ(b.x, b.y, br), [(0, col(0xFFDA5E)), (1, col(0xFB9F1E))], from: P(b.x-40, b.y-50), to: P(b.x+40, b.y+55), shadow: sh, dx: 16, dy: 14, soft: 12)
      put(c, blur(layer { m in for (i, q) in marks.enumerated() { text(m, q.0, q.1+9, steps[i].1+7, size, col(0x03140F, 0.32), kern: kn) }; m.setBlendMode(.clear); for (x, y) in steps { m.fill(CGRect(x: x, y: y, width: W, height: H)) } }, 11))
      for (i, q) in marks.enumerated() { text(c, q.0, q.1, steps[i].1, size, cream, kern: kn) }
      captions(c, [(0, ["Monday"]), (1, ["Day 256", "of 365"]), (2, ["109", "to go"])], cream)
      if showQuote { text(c, "It\u{2019}s Monday.", 1846+X/2, 640+t, 46, green, kern: -1); text(c, "Bounce anyway.", 1846+X/2, 696+t, 46, green, kern: -1) } } }
}
