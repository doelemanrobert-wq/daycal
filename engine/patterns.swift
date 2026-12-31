// Repeating patterns. Each fills a block of whole cells and keeps one small exception, so the eye has somewhere to land.
import AppKit
struct Pattern { let quotes: String, sizes: [F]; let draw: (_ cols: Int, _ rows: Int, _ s: F, inout RNG) -> Void }
func cells(_ n: Int, _ m: Int, _ s: F, _ f: (Int, Int, F, F) -> Void) { for j in 0..<m { for i in 0..<n { f(i, j, F(i)*s, F(j)*s) } } }
func quarter(_ x: F, _ y: F, _ s: F, _ k: Int, _ h: Int) { switch k % 4 { case 0: fill(pie(x, y, s, 0, 90), h); case 1: fill(pie(x+s, y, s, 90, 180), h); case 2: fill(pie(x+s, y+s, s, 180, 270), h); default: fill(pie(x, y+s, s, 270, 360), h) } }
/// a figure repeated in a checkerboard, with one that turns the other way
func motif(_ name: String, _ scale: F, _ sizes: [F] = [270]) -> Pattern { Pattern(quotes: name, sizes: sizes) { n, m, s, g in
  let odd = (g.i(n), g.i(m)), sets = [(A, B, C), (B, C, A), (C, A, B)]
  cells(n, m, s) { i, j, x, y in let keep = (A, B, C, D, G, K); (A, B, C) = sets[(i+2*j) % 3]
    if (i+j) % 2 == 0 { let t = A; fill(box(x, y, s, s), t); A = keep.4; G = t; K = contrast(t, coal) > contrast(t, cream) ? coal : cream }   // solid cells take the ground color for the figure
    var q = RNG(7); at(x+s/2, y+s/2, s/1000*scale, turn: (i, j) == odd ? 180 : 0) { figures[name]!.draw(&q) }; (A, B, C, D, G, K) = keep } } }
let patterns: [String: Pattern] = [
  "tiles": Pattern(quotes: "tiles", sizes: [180, 216, 135]) { n, m, s, g in let cs = [A, B, C, D], dx = 1+g.i(3)
    cells(n, m, s) { i, j, x, y in let h = cs[(i*dx+j*2+j/2) % 4]
      switch g.i(6) { case 0, 1: quarter(x, y, s, g.i(4), h); case 2: fill(box(x, y, s, s), h); fill(circ(x+s/2, y+s/2, s*0.32), G)
      case 3: fill(pie(x+s/2, y+s/2, s/2, 180, 360), h); fill(pie(x+s/2, y+s, s/2, 180, 360), h); case 4: fill(poly([(x, y), (x+s, y+s), (x, y+s)]), h); default: fill(circ(x+s/2, y+s/2, s/2), h) } } },
  "quarters": Pattern(quotes: "rainbow", sizes: [270, 216, 180]) { n, m, s, g in   // nested quarter rings that turn at random
    cells(n, m, s) { i, j, x, y in let k = g.i(4), cs = (i+j) % 2 == 0 ? [A, D, B, G] : [C, G, A, D]; inside(box(x, y, s, s)) { for (q, h) in cs.enumerated() { let r = s*(1-F(q)*0.25), (px, py) = [(x, y), (x+s, y), (x+s, y+s), (x, y+s)][k]; fill(circ(px, py, r), h) } } } },
  "waves": Pattern(quotes: "waves", sizes: [180, 216]) { n, m, s, g in let odd = g.i(m)
    for j in -1...m { let q = CGMutablePath(), y = F(j)*s+s/2; q.move(to: CGPoint(x: 0, y: y)); for i in 0..<n { q.addArc(center: CGPoint(x: F(i)*s+s/2, y: y), radius: s/2, startAngle: .pi, endAngle: 0, clockwise: i % 2 == 1) }; stroke(q, s*0.34, j == odd ? C : [A, B, D][(j+3) % 3]) } },
  "dots": Pattern(quotes: "dots", sizes: [135, 120, 108]) { n, m, s, g in let ox = g.i(max(1, n-2))+1, oy = g.i(m-2)+1, cx = F(g.i(n)), cy = F(g.i(m))
    cells(n, m, s) { i, j, x, y in let d = hypot(F(i)-cx, F(j)-cy), r = s*(0.12+0.32*abs(cos(d*0.42))); if (i, j) == (ox, oy) { fill(box(x+s*0.08, y+s*0.08, s*0.84, s*0.84), C) } else { fill(circ(x+s/2, y+s/2, r), (i+j) % 5 == 0 ? B : A) } } },
  "capsules": Pattern(quotes: "capsules", sizes: [216, 180, 270]) { n, m, s, g in let cs = [A, B, D, C]
    inside(box(0, 0, F(n)*s, F(m)*s)) { let w = s*0.42; at(F(n)*s/2, F(m)*s/2, turn: -45) { for k in -14...14 { var x = -s*9+F(g.i(5))*s*0.3, q = g.i(4); while x < s*9 { let l = s*(0.9+F(g.i(4))*0.5); line([(x, F(k)*w*1.32), (x+l, F(k)*w*1.32)], w, cs[q % 4], round: true); x += l+w*1.42; q += 1+g.i(2) } } } } },
  "domes": Pattern(quotes: "ring", sizes: [216, 180, 270]) { n, m, s, g in let odd = (g.i(n), g.i(m))
    cells(n, m, s) { i, j, x, y in let up = i % 2 == 0, h = [A, B, D][(i+j) % 3], cy = up ? y+s*0.75 : y+s*0.25; let e = (i, j) == odd
      let q = CGMutablePath(), o = CGPoint(x: x+s/2, y: cy), a0: F = up ? .pi : 0   // a half ring in one piece, so no line shows along its flat side
      q.addArc(center: o, radius: s/2, startAngle: a0, endAngle: a0 + .pi, clockwise: false); q.addArc(center: o, radius: s/4, startAngle: a0 + .pi, endAngle: a0, clockwise: true); q.closeSubpath()
      if e { fill(pie(o.x, cy, s/4, up ? 180 : 0, up ? 360 : 180), D) }; fill(q, e ? C : h) } },
  "phases": Pattern(quotes: "phases", sizes: [216, 180]) { n, m, s, g in let odd = (g.i(n), g.i(m)), st = g.i(4)
    cells(n, m, s) { i, j, x, y in let r = s*0.38, cx = x+s/2, cy = y+s/2, k = (i+j+st) % 5; let h = (i, j) == odd ? C : A; fill(circ(cx, cy, r), k == 4 ? D : k == 3 ? B : h)
      inside(circ(cx, cy, r)) { switch k { case 0: break; case 1: fill(circ(cx-r*0.75, cy, r*1.05), B); case 2: fill(box(cx-r, cy-r, r, 2*r), B); case 3: fill(circ(cx+r*0.75, cy, r*1.05), h); default: break } } } },
  "peaks": Pattern(quotes: "mountains", sizes: [180, 216, 135]) { n, m, s, g in let odd = (g.i(n), g.i(m))
    cells(n, m, s) { i, j, x, y in let e = (i, j) == odd, h = [A, B, D, A, C][(i+j*2) % 5]; if e { fill(circ(x+s/2, y+s/2, s*0.36), C) } else { fill(poly([(x, y+s), (x+s/2, y), (x+s/2, y+s)]), h); fill(poly([(x+s, y+s), (x+s/2, y), (x+s/2, y+s)]), mix(h, coal, 0.22)) } } },
  "strings": Pattern(quotes: "strings", sizes: [360, 270]) { n, m, s, g in   // straight lines that make a curve
    cells(n, m, s) { i, j, x, y in let k = (i+j) % 2 == 0, h = [A, B, D][(i+j*2) % 3], h2 = [B, D, A][(i+j*2) % 3]
      for q in 0...12 { let t = F(q)/12*s; line(k ? [(x, y+t), (x+t, y+s)] : [(x+s, y+t), (x+s-t, y+s)], s*0.02, h); line(k ? [(x+t, y), (x+s, y+t)] : [(x+s-t, y), (x, y+t)], s*0.02, h2) }
      fill(circ(x+s/2, y+s/2, s*0.13), g.i(3) == 0 ? C : h) } },
  "m-flower": motif("flower", 0.78), "m-fish": motif("fish", 0.72, [270, 216]), "m-coffee": motif("coffee", 0.74), "m-umbrella": motif("umbrella", 0.74), "m-eclipse": motif("eclipse", 0.78, [270, 216]), "m-boat": motif("boat", 0.74), "m-plane": motif("plane", 0.72)]
