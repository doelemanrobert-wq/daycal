// One idea per figure, built from circles, squares, triangles and bars. Each fits a box from -500 to 500, y down.
import AppKit
struct Figure { let draw: (inout RNG) -> Void; var ground = false; var big = false }   // ground: may stand on the lower edge; big: works as a large image
func eye(_ x: F, _ y: F, _ r: F, look: F = 0.2) { fill(circ(x, y, r), cream); fill(circ(x+r*look, y, r*0.48), coal) }
let figures = figures1.merging(figures2) { a, _ in a }
let figures1: [String: Figure] = [
  "coffee": Figure(draw: { _ in
    arc(330, 104, 104, 0, 360, 58, B); fill(pie(0, 0, 300, 0, 180), A); fill(pie(0, 0, 300, 90, 180), mix(A, coal, 0.24)); fill(box(-400, 300, 800, 38), K)
    arc(0, -118, 62, 90, 270, 36, K); arc(0, -242, 62, 270, 450, 36, K); fill(circ(-100, -372, 66), C) }),
  "boat": Figure(draw: { _ in
    fill(circ(300, -330, 80), C); fill(pie(-22, 110, 330, 180, 270), B); fill(poly([(22, -420), (22, 110), (330, 110)]), D); line([(0, -440), (0, 160)], 24, K)
    fill(poly([(-370, 150), (370, 150), (240, 320), (-240, 320)]), A); for i in -3...3 { fill(pie(F(i)*130, 356, 65, 0, 180), i % 2 == 0 ? B : K) } }),
  "fish": Figure(draw: { _ in
    fill(poly([(210, 0), (480, -230), (480, 230)]), B); fill(circ(-60, 0, 310), A)
    inside(circ(-60, 0, 310)) { fill(box(-400, -400, 270, 800), C); for k in 0..<4 { for j in -4...4 { fill(pie(-130+F(k)*104, F(j)*104+(k % 2 == 0 ? 0 : 52), 52, -90, 90), k % 2 == 0 ? D : B) } } }
    eye(-225, -50, 54, look: -0.2); arc(-440, -230, 26, 0, 360, 12, K); arc(-390, -330, 40, 0, 360, 12, K) }),
  "balance": Figure(draw: { _ in
    fill(poly([(0, 60), (190, 400), (-190, 400)]), A); fill(poly([(0, 60), (190, 400), (0, 400)]), mix(A, coal, 0.2)); fill(box(-470, 20, 940, 40), K)
    fill(circ(-300, -140, 160), B); fill(box(180, -200, 220, 220), C); fill(pie(290, -200, 110, 180, 360), D) }),
  "planet": Figure(draw: { _ in
    at(0, 0, turn: -20) { stroke(oval(0, 0, 440, 130), 40, C); fill(circ(0, 0, 270), A); inside(circ(0, 0, 270)) { fill(box(-300, -90, 600, 64), B); fill(box(-300, 20, 600, 30), D) }
      inside(box(-600, 0, 1200, 400)) { stroke(oval(0, 0, 440, 130), 40, C) } }; fill(circ(360, -330, 70), D) }, big: true),
  "flower": Figure(draw: { _ in
    fill(box(-17, -120, 34, 610), K); fill(pie(17, 450, 230, 270, 360), B); fill(pie(-17, 340, 190, 180, 270), B)
    for i in 0..<8 { let a = F(i) * .pi/4; fill(circ(185*cos(a), -190+185*sin(a), 98), i % 2 == 0 ? A : C) }; fill(circ(0, -190, 112), D) }, ground: true, big: true),
  "tower": Figure(draw: { _ in
    fill(box(-280, 310, 560, 140), A); fill(pie(0, 310, 210, 180, 360), B); fill(box(-250, 60, 500, 40), K); fill(box(-95, -130, 190, 190), C); fill(poly([(-145, -130), (145, -130), (0, -350)]), D); fill(circ(0, -408, 62), A) }, ground: true),
  "mobile": Figure(draw: { _ in
    line([(-30, -4000), (-30, -360)], 10, K); line([(-360, -360), (300, -360)], 16, K); line([(-360, -360), (-360, -120)], 10, K); fill(circ(-360, 20, 140), A)
    line([(-110, -360), (-110, 60)], 10, K); fill(box(-190, 60, 160, 160), D); line([(300, -360), (300, -140)], 10, K); line([(130, -140), (460, -140)], 16, K)
    line([(130, -140), (130, 110)], 10, K); fill(pie(130, 110, 120, 0, 180), B); line([(460, -140), (460, 180)], 10, K); fill(poly([(460, 180), (560, 370), (360, 370)]), C) }),
  "record": Figure(draw: { _ in
    let disc = contrast(G, coal) < 1.7 ? 0x3A3D44 : coal; fill(circ(-60, 0, 400), disc); fill(pie(-60, 0, 400, -80, -35), A); fill(pie(-60, 0, 400, 100, 145), A); for r in [330, 270, 210] as [F] { arc(-60, 0, r, 0, 360, 4, mix(disc, cream, 0.25)) }
    fill(circ(-60, 0, 140), C); fill(pie(-60, 0, 140, 90, 270), D); fill(circ(-60, 0, 20), disc); line([(430, -350), (430, 90), (230, 250)], 30, K); fill(circ(430, -350, 62), B) }, big: true),
  "fan": Figure(draw: { _ in
    for i in 0..<8 { fill(pie(0, 260, [500, 460][i % 2], 180+F(i)*22.5, 202.6+F(i)*22.5), [A, D, B, C][i % 4]) }; fill(pie(0, 260, 120, 180, 360), K) }, big: true),
  "dominoes": Figure(draw: { _ in
    let t: [F] = [36, 31, 24, 13, 0, 0]; for i in 0..<6 { at(-260+F(i)*140, 290, turn: t[i]) { fill(box(-54, -400, 54, 400), [A, B, D, C][i % 4]) } }
    fill(circ(-405, 215, 75), C); fill(box(-490, 290, 980, 34), K) }),
  "bars": Figure(draw: { g in
    let top = g.i(2) == 0 ? 5 : 1; for i in 0..<7 { let h: F = i == top ? 620 : 620-F(abs(i-top))*92-F(g.i(2))*36, x = -455+F(i)*130; fill(CGPath(roundedRect: CGRect(x: x, y: 400-h, width: 110, height: h+20), cornerWidth: 55, cornerHeight: 55, transform: nil), [A, B, C][i % 3]); fill(box(x, 340, 110, 80), [A, B, C][i % 3]) }
    fill(circ(-400+F(top)*130, 400-620-62, 62), D); fill(box(-490, 400, 980, 34), K) }),
  "arches": Figure(draw: { _ in
    for (i, h) in [A, D, B, C].enumerated() { let r = 430-F(i)*98; let p = CGMutablePath(); p.move(to: CGPoint(x: -r, y: 450)); p.addLine(to: CGPoint(x: -r, y: -20)); p.addArc(center: CGPoint(x: 0, y: -20), radius: r, startAngle: .pi, endAngle: 2 * .pi, clockwise: false); p.addLine(to: CGPoint(x: r, y: 450)); p.closeSubpath(); fill(p, h) }; fill(pie(0, 450, 70, 180, 360), K) }, ground: true, big: true),
  "hill": Figure(draw: { _ in
    fill(pie(60, 440, 500, 180, 360), A); fill(pie(60, 440, 500, 270, 360), B); fill(circ(60-412, 440-412, 82), C); line([(-352, -130), (-352, -330)], 10, K); fill(poly([(-352, -330), (-352, -230), (-230, -280)]), D) }, ground: true, big: true),
  "eclipse": Figure(draw: { _ in
    fill(circ(-165, 0, 320), A); fill(circ(165, 0, 320), B); inside(circ(-165, 0, 320)) { fill(circ(165, 0, 320), C) } }),
  "kite": Figure(draw: { _ in
    at(80, -60, turn: 24) { fill(poly([(0, -420), (240, -130), (0, -130)]), A); fill(poly([(0, -420), (-240, -130), (0, -130)]), B); fill(poly([(0, 260), (240, -130), (0, -130)]), C); fill(poly([(0, 260), (-240, -130), (0, -130)]), D)
      line([(0, 260), (0, 570)], 10, K); for (y, h) in [(370, A), (490, B)] as [(F, Int)] { fill(poly([(0, y), (-66, y-38), (-66, y+38)]), h); fill(poly([(0, y), (66, y-38), (66, y+38)]), h) } } }),
  "umbrella": Figure(draw: { _ in
    line([(0, -440), (0, 330)], 26, K); arc(-70, 330, 70, 0, 180, 26, K); let top = pie(0, 0, 400, 180, 360)
    inside(top) { fill(box(-400, -400, 800, 401), A); fill(oval(0, 0, 268, 400), B); fill(oval(0, 0, 134, 400), D) }; for i in 0..<3 { fill(pie(-267+F(i)*267, 2, 134, 180, 360), G) }; line([(0, -60), (0, 40)], 26, K)
    for (x, y) in [(-330, 160), (-210, 330), (190, 180), (330, 320)] as [(F, F)] { fill(circ(x, y, 26), C) } }),
  "lamps": Figure(draw: { _ in
    line([(0, -4000), (0, -200)], 12, K); fill(poly([(-250, 0), (250, 0), (430, 470), (-430, 470)]), C); fill(pie(0, 0, 92, 0, 180), D); fill(pie(0, 0, 250, 180, 360), A); fill(pie(0, 0, 250, 270, 360), mix(A, coal, 0.2)); fill(box(-34, -270, 68, 50), K) }),
  "clock": Figure(draw: { g in
    let h = F(g.i(10)+1); fill(circ(0, 0, 410), A); fill(pie(0, 0, 410, -90, -90+h*30), B); for i in 0..<12 { let a = F(i)*30 * .pi/180; fill(circ(340*cos(a), 340*sin(a), i % 3 == 0 ? 26 : 12), D) }
    let hand = contrast(A, coal) > 3 && contrast(B, coal) > 2.2 ? coal : cream; line([(0, 0), (0, -285)], 30, hand); let a = (h*30-90) * .pi/180; line([(0, 0), (200*cos(a), 200*sin(a))], 44, hand); fill(circ(0, 0, 46), C) }),
  "window": Figure(draw: { _ in
    fill(box(-330, -400, 318, 368), A); fill(box(12, -400, 318, 368), B); fill(box(-330, -8, 318, 368), B); fill(box(12, -8, 318, 368), D)
    inside(box(-330, -400, 660, 760)) { inside(CGPath(rect: CGRect(x: -330, y: -400, width: 318, height: 760), transform: nil)) { fill(circ(0, -16, 210), C) }; inside(box(12, -400, 318, 760)) { fill(circ(0, -16, 210), C) } }
    fill(box(-12, -400, 24, 760), G); fill(box(-330, -32, 660, 24), G); fill(box(-400, 360, 800, 40), K) }),
  "sunrise": Figure(draw: { _ in
    fill(pie(0, 80, 400, 180, 360), A); fill(pie(0, 80, 230, 180, 360), C); for i in 0..<5 { let w = 800-F(i)*140, h = 56-F(i)*8; fill(box(-w/2, 112+F(i)*74, w, h), i % 2 == 0 ? B : D) } }, big: true),
  "balloon": Figure(draw: { _ in
    fill(poly([(-250, 40), (250, 40), (66, 270), (-66, 270)]), B); fill(circ(0, -140, 310), A); fill(oval(0, -140, 200, 310), B); fill(oval(0, -140, 82, 310), D)
    line([(-60, 268), (-50, 360)], 10, K); line([(60, 268), (50, 360)], 10, K); fill(box(-66, 356, 132, 104), K)
    fill(pie(330, 250, 90, 180, 360), C); fill(pie(440, 250, 60, 180, 360), C); fill(pie(-380, 130, 80, 180, 360), C) }),
  "skyline": Figure(draw: { g in
    let hs: [F] = [420, 640, 340, 760, 520, 280].map { $0+F(g.i(3))*40 }, cs = [A, B, D, C, A, B]
    for i in 0..<6 { let x = -480+F(i)*160, y = 450-hs[i]; fill(box(x, y, 160.6, hs[i]), cs[i]); if i == 1 { fill(pie(x+80, y+1, 80, 180, 360), cs[i]) }; if i == 4 { fill(poly([(x, y+1), (x+160, y+1), (x+160, y-110)]), cs[i]) }
      let lit = g.i(8); for k in 0..<8 where y+60+F(k/2)*92 < 380 { fill(box(x+34+F(k % 2)*56, y+44+F(k/2)*92, 36, 48), k == lit ? mix(cream, 0xF6C445, 0.5) : mix(cs[i], coal, 0.35)) } } }, ground: true, big: true),
  "bicycle": Figure(draw: { _ in
    for x in [-280, 280] as [F] { arc(x, 140, 190, 0, 360, 36, A) }; line([(-280, 140), (-110, -170), (170, -170), (0, 140), (-280, 140)], 28, B, round: true); line([(-110, -170), (0, 140)], 28, B); line([(280, 140), (160, -250), (270, -250)], 28, K, round: true)
    line([(-110, -170), (-130, -240)], 28, B); fill(box(-220, -270, 170, 38), K); fill(circ(0, 140, 54), C); for x in [-280, 280] as [F] { fill(circ(x, 140, 26), K) } }),
  "plane": Figure(draw: { _ in
    let t: (F, F) = (450, -330); fill(poly([t, (-150, 70), (-90, 330), (10, 130)]), C); fill(poly([t, (-460, -80), (-150, 70)]), A); fill(poly([t, (10, 130), (230, 270)]), B); fill(poly([(-90, 330), (10, 130), (60, 168)]), D)
    for i in 0..<3 { fill(circ(-250-F(i)*85, 340+F(i)*50, 17), K) } }),
  "stairs": Figure(draw: { _ in
    for i in 0..<4 { let y = 290-F(i)*165; fill(box(-460+F(i)*230, y, 230.6, 450-y), [B, A, D, C][i]) }; fill(circ(-115, 125-78, 78), K) }, ground: true, big: true),
  "mountains": Figure(draw: { _ in
    fill(circ(300, -230, 110), C); fill(poly([(-490, 440), (-80, -300), (330, 440)]), A); fill(poly([(-80, -300), (330, 440), (-80, 440)]), mix(A, coal, 0.22)); fill(poly([(-80, -300), (-80+111, -100), (-80, -100+0), (-191, -100)]), D)
    fill(poly([(40, 440), (270, 30), (500, 440)]), B); fill(poly([(270, 30), (500, 440), (270, 440)]), mix(B, coal, 0.2)) }, ground: true, big: true),
  "spiral": Figure(draw: { _ in
    at(-483, -299, 46) { let q: [(F, F, F, F, F, F)] = [(0, 0, 13, 13, 13, 180), (13, 0, 8, 13, 8, 270), (16, 8, 5, 16, 8, 0), (13, 10, 3, 16, 10, 90), (13, 8, 2, 15, 10, 180), (15, 8, 1, 15, 9, 270)], p = [(D, A), (A, C), (B, D), (C, A), (D, B), (A, C)]
      for (i, s) in q.enumerated() { fill(box(s.0, s.1, s.2, s.2), p[i].0); fill(pie(s.3, s.4, s.2, s.5, s.5+90), p[i].1) }; fill(box(15, 9, 1, 1), K) } }),
  "owl": Figure(draw: { _ in
    let y: F = -40; fill(box(-500, y, 1000, 490), A); fill(circ(-250, y, 250), cream); fill(circ(250, y, 250), cream); fill(pie(-250, y, 250, 180, 360), B)
    for x in [-250, 250] as [F] { fill(circ(x, y, 112), coal); fill(circ(x+38, y-38, 28), cream) }
    for i in 0..<5 { fill(pie(-400+F(i)*200, 330, 100, 0, 180), i % 2 == 0 ? mix(A, coal, 0.24) : B) }; lifted { fill(poly([(-80, 80), (80, 80), (0, 260)]), C) } }, ground: true, big: true)]
