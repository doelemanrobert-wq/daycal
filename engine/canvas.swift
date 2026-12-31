// Full-screen scenes, for when every text is switched off. The subject is redrawn to use the whole canvas.
import AppKit
var U: F { H/1080 }
func tone(_ h: Int, _ k: F) -> Int { mix(G, h, k) }
/// draws on another ground: colors that would disappear into it are swapped
func on(_ h: Int, turn: Int = 0, _ f: () -> Void) {
  let keep = (A, B, C, D, G, K); for _ in 0..<(turn % 3) { (A, B, C) = (B, C, A) }
  let spare = [keep.4, cream, coal].first { contrast($0, h) > 1.5 } ?? cream
  if h != keep.4 { if contrast(A, h) < 1.3 { A = spare }; if contrast(B, h) < 1.3 { B = A == spare ? mix(spare, h, 0.4) : spare }; if contrast(C, h) < 1.3 { C = spare }; if contrast(D, h) < 1.3 { D = spare } }
  G = h; K = contrast(h, coal) > contrast(h, cream) ? coal : cream; f(); (A, B, C, D, G, K) = keep }
/// the real outline of a figure, measured once
var outlines: [String: CGRect] = [:]
func outline(_ n: String) -> CGRect {
  if let r = outlines[n] { return r }
  let N = 320, k: F = 0.2, keep = c, m = CGContext(data: nil, width: N, height: N, bitsPerComponent: 8, bytesPerRow: N*4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
  m.translateBy(x: 160, y: 160); m.scaleBy(x: k, y: -k); c = m; var q = RNG(7); figures[n]!.draw(&q); c = keep
  let p = m.data!.assumingMemoryBound(to: UInt8.self); var x0 = N, x1 = 0, y0 = N, y1 = 0
  for y in 0..<N { for x in 0..<N where p[(y*N+x)*4+3] > 20 { x0 = min(x0, x); x1 = max(x1, x+1); y0 = min(y0, y); y1 = max(y1, y+1) } }
  let r = x1 > x0 ? CGRect(x: F(x0-160)/k, y: F(y0-160)/k, width: F(x1-x0)/k, height: F(y1-y0)/k) : CGRect(x: -500, y: -500, width: 1000, height: 1000); outlines[n] = r; return r }
func put(_ n: String, _ x: F, _ y: F, _ h: F, stand: Bool = false, turn: F = 0, flip: Bool = false, _ g: inout RNG) {
  let b = outline(n), s = h/max(b.width*0.8, b.height); var q = g; at(x, y, s, turn: turn, flip: flip) { at(-b.midX, stand ? -b.maxY : -b.midY) { figures[n]!.draw(&q) } }; _ = g.i(9) }
/// spots that never touch, the large ones first, spread over the whole canvas
func spots(_ sizes: [F], gap: F = 1.0, bleed: F = 0.1, _ g: inout RNG) -> [(F, F, F)] { var out: [(F, F, F)] = []
  for z in sizes { let r = z*H/2; for _ in 0..<60 { let x: F = g.f(-bleed*r, W+bleed*r), e: F = r*(1-bleed), y: F = g.f(e, max(e+1, H-e)); if !out.contains(where: { hypot($0.0-x, $0.1-y) < ($0.2+r)*gap }) { out.append((x, y, r)); break } } }; return out }
func backdrop(_ g: inout RNG) { let k: F = dark ? 0.13 : 0.17, h = [A, B, C, D]
  switch g.i(4) {
  case 0: fill(circ(W*0.24, H*0.5, H*0.86), tone(h[g.i(4)], k)); fill(circ(W*0.86, H*0.95, H*0.62), tone(h[g.i(4)], k))
  case 1: let n = max(2, Int((W/H*1.5).rounded())), w = W/F(n); for i in stride(from: 0, to: n, by: 2) { fill(box(F(i)*w, 0, w, H), tone(h[i/2 % 4], k)) }
  case 2: fill(poly([(0, H), (0, H*0.35), (W, 0), (W, H)]), tone(h[g.i(4)], k)); fill(poly([(W*0.4, H), (W, H*0.42), (W, H)]), tone(h[g.i(4)], k*1.8))
  default: let r = H/2; for i in 0...Int(W/H)+1 { fill(pie(F(i)*H, i % 2 == 0 ? H : 0, r*1.0, i % 2 == 0 ? 180 : 0, i % 2 == 0 ? 360 : 180), tone(h[i % 4], k)) } } }
func waves(_ y: F, _ r: F, _ h: Int, _ off: F) { fill(box(-1, y, W+2, H-y+2), h); var x = -r+off*r; while x < W+r { fill(pie(x, y+1, r*0.92, 180, 360), h); x += 2*r } }
func peak(_ x: F, _ top: F, _ base: F, _ w: F, _ h: Int, snow: Int?) { fill(poly([(x-w, base), (x, top), (x+w*0.9, base)]), h); fill(poly([(x, top), (x+w*0.9, base), (x, base)]), mix(h, coal, 0.2))
  if let s = snow { let k: F = 0.26, y = top+(base-top)*k; fill(poly([(x, top), (x+w*0.9*k, y), (x+w*0.42*k, y-(y-top)*0.28), (x, y), (x-w*0.45*k, y-(y-top)*0.28), (x-w*k, y)]), s) } }

typealias Scene = (_ n: String, _ g: inout RNG) -> Void
let scatter: Scene = { n, g in backdrop(&g); let a = F(g.i(2))*0.06, area = W/H/2.37; var z: [F] = [0.66+a, 0.5, 0.46]; for i in 0..<Int(4*area+1) { z.append(i % 2 == 0 ? 0.36 : 0.3) }; for _ in 0..<Int(9*area+2) { z.append(0.2) }
  let still = ["balloon", "umbrella", "gift", "coffee", "bulb", "candle", "owl"].contains(n)
  for (i, s) in spots(z, gap: 1.02, &g).enumerated() { let t = still ? 0 : g.f(-14, 14), fl = !["pi", "clock", "letterS"].contains(n) && g.i(3) == 0; on(G, turn: i) { put(n, s.0, s.1, s.2*1.75, turn: t, flip: fl, &g) } } }
let panels: Scene = { n, g in let m = max(2, Int((W/H*1.25).rounded())), w = W/F(m), cs = [A, G, B, D, C, G], o = g.i(2)
  for i in 0..<m { let h = cs[(i+o) % 6], x = F(i)*w; fill(box(x, 0, w+1, H), h); let big = (i+o) % 2 == 0
    inside(box(x, 0, w+1, H)) { on(h, turn: i) { let z = max(w, H)*(big ? 1.5 : 0.62); put(n, x+w/2+(big ? w*0.3*(g.i(2) == 0 ? 1 : -1) : 0), H/2+(big ? H*g.f(-0.12, 0.12) : 0), z, &g) } } } }
let tilesFull: Scene = { n, g in let rows = W/H < 1.4 ? 3 : 2, s = H/F(rows), m = Int((W/s).rounded(.up)); at((W-F(m)*s)/2, 0) { motif(n, 0.82).draw(m, rows, s, &g) } }
let ground: Scene = { n, g in let y = H*0.87, floor = n == "snail" ? D : B; if !["ladder", "candle", "star", "snail"].contains(n) { fill(circ(W*(g.i(2) == 0 ? 0.2 : 0.8), H*0.3, H*0.17), C) }
  for (i, q) in [0.12, 0.5, 0.9].enumerated() { fill(pie(W*q, y+1, H*[0.52, 0.66, 0.44][i], 180, 360), tone([B, A, D][i], dark ? 0.2 : 0.24)) }; fill(box(0, y, W, H-y+1), floor); fill(box(0, H*0.945, W, H*0.06), mix(floor, coal, 0.2))
  let hs: [F] = [0.44, 0.7, 0.32, 0.56, 0.38, 0.76, 0.3, 0.5]; var x: F = -H*0.06, i = g.i(8); let b = outline(n), asp = b.width/max(b.width*0.8, b.height)
  while x < W { let h = hs[i % 8]*H, w = h*asp; on(G, turn: i % 2 == 0 ? 0 : 2) { put(n, x+w/2, y+1, h, stand: true, flip: i % 3 == 0, &g) }; x += w+H*0.07; i += 1 } }
let sea: Scene = { n, g in let sx = W*(g.i(2) == 0 ? 0.26 : 0.72); fill(circ(sx, H*0.42, H*0.3), C); fill(circ(sx, H*0.42, H*0.2), mix(C, D, 0.6))
  let hs = [tone(B, 0.34), tone(B, 0.66), B, mix(B, coal, 0.28)], ys: [F] = [0.5, 0.62, 0.76, 0.9], zs: [F] = [0.2, 0.34, 0.56]
  for r in 0..<4 { if r > 0 { let k = max(1, Int(W/H*[1.5, 1.0, 0.7][r-1])), z = zs[r-1]*H; for i in 0..<k { let x = W*(F(i)+0.5+g.f(-0.22, 0.22))/F(k); let fl = g.i(2) == 0
      if n == "boat" { let sail = [cream, C, D][(i+r) % 3], jib = [C, D, cream][(i+r) % 3]; at(x, ys[r]*H-z*0.06, z/1000, flip: fl) { fill(poly([(22, -860), (22, -190), (400, -190)]), sail); fill(pie(-22, -190, 480, 180, 270), jib); line([(0, -900), (0, -100)], 26, K); fill(poly([(-470, -140), (470, -140), (300, 130), (-300, 130)]), A) } }
      else { let k = C; C = 0xF4C95D; put(n, x, ys[r]*H+z*0.29, z, stand: true, flip: fl, &g); C = k } } }
    waves(ys[r]*H, H*[0.035, 0.05, 0.07, 0.09][r], hs[r], F(r % 2)) } }
let hanging: Scene = { n, g in fill(box(0, H*0.84, W, H*0.17), tone(D, dark ? 0.2 : 0.45)); let ks: [F] = [0.62, 0.42, 0.78, 0.5, 0.7, 0.38], m = max(2, Int(W/H*(n == "lamps" ? 2.2 : 1.35))), o = g.i(6)
  for i in 0..<m { let k = ks[(i+o) % 6]*U*(n == "lamps" ? 1 : 0.95), y = n == "lamps" ? H*[0.46, 0.24, 0.36, 0.56][(i+o) % 4] : H*[0.52, 0.4, 0.56][(i+o) % 3]; on(G, turn: i) { var q = g; at((F(i)+0.5)*W/F(m), y, k*(n == "mobile" ? 1.3 : 1)) { figures[n]!.draw(&q) } } } }
let lanterns: Scene = { n, g in fill(circ(W*(g.i(2) == 0 ? 0.2 : 0.8), H*0.62, H*0.4), tone(D, 0.3)); let m = max(4, Int(W/H*3.6)), o = g.i(5), cs = [A, B, C]
  for i in 0..<m { let j = (i*2+o) % 5, x = (F(i)+0.5)*W/F(m), r = W/F(m)*[0.44, 0.34, 0.5, 0.3, 0.4][j], y = H*[0.3, 0.56, 0.72, 0.2, 0.46][j], h = cs[i % 3]
    line([(x, -10), (x, y-r)], 7*U, K); fill(circ(x, y, r), h); inside(circ(x, y, r)) { for k in -2...2 { fill(box(x-r, y+F(k)*r*0.36-r*0.03, 2*r, r*0.06), mix(h, coal, 0.22)) } }; fill(box(x-r*0.34, y-r*1.08, r*0.68, r*0.16), K); fill(box(x-r*0.34, y+r*0.92, r*0.68, r*0.16), K); line([(x, y+r), (x, y+r*1.45)], 7*U, K) } }
let field: Scene = { n, g in let area = W/H/2.37, z: [F] = [0.8, 0.62, 0.5]+Array(repeating: 0.36, count: Int(5*area+2))+Array(repeating: 0.22, count: Int(12*area+4)), cs = [A, B, C, D]
  for (i, s) in spots(z, gap: 0.98, bleed: 0.5, &g).enumerated() { let h = cs[i % 4], h2 = cs[(i+1+i/4) % 4]
    if n == "birds" { let q = s.2*0.9; at(s.0, s.1, turn: g.f(-12, 12)) { fill(pie(0, 0, q, 180, 270), h); fill(pie(0, 0, q, 0, 90), h); fill(pie(0, 0, q*0.4, 270, 360), K) } } else if n == "fireworks" { burst(s.0, s.1, s.2*0.95, s.2 > H*0.2 ? 24 : 14, h, h2 == h ? K : h2) } else { leaf(s.0, s.1, s.2*0.92, g.f(0, 360), h) } } }

let redrawn: [String: Scene] = [
  "mountains": { n, g in let sx = W*(g.i(2) == 0 ? 0.3 : 0.68); fill(circ(sx, H*0.34, H*0.24), C)
    for (r, h) in [tone(B, 0.4), B, A].enumerated() { let w = H*[0.42, 0.5, 0.62][r], m = Int(W/w/1.15)+2; for i in 0..<m { peak((F(i)+(r % 2 == 0 ? 0 : 0.5))*W/F(m-1), H*([0.36, 0.42, 0.52][r]+F(g.i(4))*0.06), H+2, w, h, snow: r == 0 ? nil : D) } } },
  "skyline": { n, g in fill(circ(W*(g.i(2) == 0 ? 0.24 : 0.76), H*0.27, H*0.19), C)
    for r in 0..<2 { let w = H*(r == 0 ? 0.13 : 0.19), m = Int((W/w).rounded(.up)), lit = (g.i(m), g.i(5)), cs = [A, B, D]
      for i in 0..<m { let h = H*(r == 0 ? 0.5+F(g.i(5))*0.07 : 0.22+F(g.i(6))*0.085), x = F(i)*W/F(m), ww = W/F(m)+0.8, y = H-h, k = r == 0 ? tone(B, 0.3) : cs[(i+i/3) % 3]; fill(box(x, y, ww, h+1), k)
        switch g.i(5) { case 0: fill(pie(x+ww/2, y+1, ww/2, 180, 360), k); case 1: fill(poly([(x, y+1), (x+ww, y+1), (x+ww, y-ww*0.6)]), k); default: break }
        if r == 1 { for j in 0..<Int((h-H*0.05)/(H*0.085)) { for q in 0..<2 { fill(box(x+ww*(0.2+F(q)*0.35), y+H*0.04+F(j)*H*0.085, ww*0.24, H*0.045), (i, j) == (lit.0, min(lit.1, 1)) ? 0xF6C445 : mix(k, coal, 0.32)) } } } } } },
  "stairs": { n, g in let m = max(4, Int(W/H*3.4)), w = W/F(m), up = g.i(2) == 0, b = 1+g.i(m-2), r = H*0.085; for i in 0..<m { let j = up ? i : m-1-i, y = H*(0.9-F(j)*0.72/F(m-1)); fill(box(F(i)*w, y, w+0.8, H-y+1), [A, D, B, C][i % 4]); fill(box(F(i)*w, y+(H-y)*0.5, w+0.8, H), mix([A, D, B, C][i % 4], coal, 0.2)); if i == b { fill(circ((F(i)+0.5)*w, y-r, r), K) } } },
  "bars": { n, g in let m = max(7, Int(W/H*6)), s = W/F(m), w = s*0.84, top = 2+g.i(m-4), z = g.f(0, 6); for i in 0..<m { let e = i == top ? 0.7 : 0.4+0.22*sin(F(i)*0.62+z), h = H*e, x = (F(i)+0.08)*s; fill(box(x, H-h, w, h+1), [A, B, C, D][i % 4]); fill(circ(x+w/2, H-h, w/2), [A, B, C, D][i % 4]); if i == top { fill(circ(x+w/2, H-h-w*1.05, w/2), K) } } },
  "dominoes": { n, g in let y = H*0.86, h = H*0.6, w = h*0.2, s = h*0.42, m = Int(W/s)+1, f = m/2+g.i(max(1, m/4)); fill(circ(W*0.82, H*0.3, H*0.16), tone(C, 0.5)); fill(box(0, y, W, H-y+1), D); fill(box(0, y, W, H*0.022), K)
    for i in 0..<m { let t: F = i >= f ? 0 : i == f-1 ? 13 : i == f-2 ? 24 : i == f-3 ? 32 : 37; at(F(i)*s+w*0.5+s*0.3, y, turn: t) { fill(box(-w, -h, w, h), [A, B, C][i % 3]) } } },
  "arches": { n, g in let r = H*0.62, m = Int((W/(2*r)).rounded(.up)), x0 = (W-F(m)*2*r)/2+r; for j in 0..<m { let up = (j+g.i(1)) % 2 == 0, cs = [[A, D, B, C, G], [B, C, A, D, G], [D, A, C, B, G]][j % 3]
      at(x0+F(j)*2*r, up ? 0 : H, 1) { at(0, 0, turn: up ? 0 : 180) { for (i, h) in cs.enumerated() { let q = r*(1-F(i)*0.19), y = r+H*0.02; fill(box(-q, y-1, 2*q, H), h); fill(pie(0, y, q, 180, 360), h) } } } } },
  "hill": { n, g in let r = H*0.74, up = g.i(2) == 0, x = W*(up ? 0.34 : 0.66), a = (up ? 230.0 : 310.0) * F.pi/180, q = H*0.12; fill(circ(W-x*0.72, H*0.26, H*0.13), tone(C, 0.55)); fill(pie(up ? W*0.86 : W*0.14, H+1, H*0.6, 180, 360), D); fill(pie(up ? W*1.02 : -W*0.02, H+1, H*0.44, 180, 360), C)
    fill(pie(x, H+1, r, 180, 270), A); fill(pie(x, H+1, r, 270, 360), B); fill(circ(x+(r+q)*cos(a), H+(r+q)*sin(a), q), C); line([(x, H-r+2), (x, H-r-H*0.17)], 11*U, K); fill(poly([(x, H-r-H*0.17), (x, H-r-H*0.07), (x+H*0.13, H-r-H*0.12)]), D) },
  "sunrise": { n, g in let y = H*0.6; for (i, h) in [tone(A, 0.16), tone(A, 0.34), A, C].enumerated() { fill(pie(W/2, y, H*[1.05, 0.78, 0.52, 0.3][i], 180, 360), h) }; fill(box(0, y, W, H-y+1), tone(B, 0.4)); for i in 0..<6 { let h = H*(0.045-F(i)*0.004), w = W*[0.5, 0.74, 0.42, 0.62, 0.3, 0.48][i]; fill(box(W/2-w/2+W*[0, 0.05, -0.07, 0.03, -0.02, 0.06][i], y+H*(0.025+F(i)*0.064), w, h), i % 2 == 0 ? B : D) } },
  "fan": { n, g in let m = 16, l = hypot(W, H)*1.05, x = W*[0.5, 0.3, 0.7][g.i(3)]; for i in 0..<m { fill(pie(x, H, l, 180+F(i)*180/F(m), 180.2+F(i+1)*180/F(m)), [A, D, B, C][i % 4]) }; fill(pie(x, H+1, H*0.42, 180, 360), G); fill(pie(x, H+1, H*0.3, 180, 360), K) },
  "pyramid": { n, g in fill(circ(W*0.72, H*0.3, H*0.17), C); let y = H*0.88; for (x, h, o) in [(0.88, 0.42, 1), (0.12, 0.5, 1), (0.46, 0.74, 0)] as [(F, F, Int)] { let m = 7; for i in 0..<m { let a = F(i)/F(m), b = F(i+1)/F(m), t = y-h*H, w = h*H*0.86, k = (i+o) % 2 == 0 ? A : D, e: F = i == m-1 ? 0 : 0.7
        fill(poly([(W*x-w*a, t+h*H*a), (W*x+w*a, t+h*H*a), (W*x+w*b, t+h*H*b+e), (W*x-w*b, t+h*H*b+e)]), k); fill(poly([(W*x, t+h*H*a), (W*x+w*a, t+h*H*a), (W*x+w*b, t+h*H*b+e), (W*x, t+h*H*b+e)]), mix(k, coal, 0.2)) } }; fill(box(0, y, W, H-y+1), B) },
  "fireworks": field, "leaves": field, "birds": field, "lantern": lanterns,
  "bigsun": { n, g in let x = W*[0.5, 0.32, 0.68][g.i(3)], m = 28; for i in 0..<m { for q in 1...max(1, Int(W/H)) { at(x, H/2, turn: F(i)*360/F(m)) { let e = -H*(1.4+F(q-1)*0.75); if i % 2 == 0 { fill(poly([(-H*0.07, e-H*0.42), (H*0.07, e-H*0.42), (0, e-H*0.08)]), [A, B][q % 2]) } else { fill(circ(0, e-H*0.36, H*0.03), K); fill(box(-H*0.012, e-H*1.0, H*0.024, H*0.5), C) } } }
     at(x, H/2, turn: F(i)*360/F(m)) { if i % 2 == 0 { fill(poly([(-H*0.045, -H*0.41), (H*0.045, -H*0.41), (0, -H*0.66)]), B); fill(circ(0, -H*0.8, H*0.022), K); fill(box(-H*0.012, -H*1.4, H*0.024, H*0.5), C) } else { fill(box(-H*0.01, -H*0.56, H*0.02, H*0.13), K); fill(poly([(-H*0.05, -H*1.02), (H*0.05, -H*1.02), (0, -H*0.7)]), A); fill(box(-H*0.012, -H*1.7, H*0.024, H*0.6), B) } } }; fill(circ(x, H/2, H*0.36), A); fill(pie(x, H/2, H*0.36, 90, 270), C) },
  "equinox": { n, g in let day = C, night = 0x1B2A63, far = max(W*0.36, H*0.8); fill(box(0, 0, W/2+0.5, H), day); fill(box(W/2, 0, W/2, H), night)
    for (i, k) in [1.0, 0.76, 0.54, 0.34].enumerated() { let r = far*k*0.95; fill(pie(W/2, H/2, r, 90, 270), i == 3 ? A : mix(day, A, 0.16+F(i)*0.2)); fill(pie(W/2, H/2, r, 270, 450), i == 3 ? cream : mix(night, 0x8FA6F0, 0.1+F(i)*0.14)) }
    for (i, s) in spots(Array(repeating: 0.2, count: 40), &g).enumerated() where s.0 > W/2 && hypot(s.0-W/2, s.1-H/2) > far*0.98 { star(s.0, s.1, H*[0.04, 0.022, 0.03][i % 3], cream) } },
  "moon": { n, g in let r = max(W*0.62, H*0.9), y = H*0.56+r, m = mix(D, G, 0.1), d = mix(m, coal, 0.16); for (i, s) in spots(Array(repeating: 0.2, count: 40), &g).enumerated() where s.1 < H*0.5 { star(s.0, s.1, H*[0.04, 0.02, 0.03][i % 3], K) }
    let ex = W*(g.i(2) == 0 ? 0.2 : 0.8); fill(circ(ex, H*0.27, H*0.16), B); inside(circ(ex, H*0.27, H*0.16)) { fill(circ(ex-H*0.1, H*0.2, H*0.11), A); fill(circ(ex+H*0.1, H*0.36, H*0.1), A) }
    fill(circ(W/2, y, r), m); inside(circ(W/2, y, r)) { for s in spots([0.3, 0.24, 0.2, 0.2, 0.16]+Array(repeating: 0.1, count: 14), gap: 1.15, &g) where s.1 > H*0.62 { fill(oval(s.0, s.1, s.2, s.2*0.6), d) } }
    let x = W/2; line([(x, H*0.58), (x, H*0.2)], 12*U, K); fill(box(x, H*0.2, H*0.24, H*0.15), C) },
  "odd": { n, g in let m = W/H < 1.4 ? 6 : 5, s = H/F(m), k = Int((W/s).rounded()), w = W/F(k), o = (1+g.i(k-2), 1+g.i(m-2)); for j in 0..<m { for i in 0..<k { let x = (F(i)+0.5)*w, y = (F(j)+0.5)*s; if (i, j) == o { at(x, y, turn: 12) { fill(box(-s*0.38, -s*0.38, s*0.76, s*0.76), B) } } else { fill(circ(x, y, s*0.4), A) } } } },
  "shapes": { n, g in var x: F = 0, i = g.i(3); let cs = [A, B, C, D]; var j = 0; while x < W { let h = cs[j % 4], b = tone(cs[(j+2) % 4], 0.3); fill(box(x, 0, H+1, H), b); switch i % 3 { case 0: fill(circ(x+H/2, H/2, H/2), h); case 1: fill(box(x, 0, H+1, H), h); fill(box(x+H*0.28, H*0.28, H*0.44, H*0.44), G); default: fill(poly([(x, H), (x+H/2, 0), (x+H, H)]), h) }; x += H; i += 1; j += 1 } },
  "eclipse": { n, g in let r = H*0.46, d = r*1.22, m = Int(W/d)+2, x0 = (W-F(m-1)*d)/2, cs = [A, B, D]; for i in 0..<m { fill(circ(x0+F(i)*d, H/2, r), cs[i % 3]) }; for i in 0..<m-1 { inside(circ(x0+F(i)*d, H/2, r)) { fill(circ(x0+F(i+1)*d, H/2, r), i % 2 == 0 ? C : K) } } },
  "half": { n, g in let r = H/2; fill(box(W/2, 0, W/2, H), tone(B, 0.25)); fill(pie(W/2-3*U, H*0.5-H*0.16, r, 90, 270), A); fill(pie(W/2+3*U, H*0.5+H*0.16, r, 270, 450), B); fill(pie(0, H*0.66, r*0.8, 270, 450), C); fill(pie(W, H*0.34, r*0.8, 90, 270), D) },
  "longnight": { n, g in let x = W*(g.i(2) == 0 ? 0.3 : 0.7); fill(circ(x, H*0.5, H*0.72), tone(B, 0.14)); crescent(x, H*0.5, H*0.4, 0xF4C95D); for (i, s) in spots(Array(repeating: 0.24, count: 34), &g).enumerated() where hypot(s.0-x, s.1-H/2) > H*0.52 { star(s.0, s.1, H*[0.03, 0.055, 0.02, 0.08][i % 4], [D, D, C, D][i % 4]) } },
  "less": { n, g in let left = g.i(2) == 0, side = max(H*0.9, W*0.4), x0 = left ? side : 0, w = W-side, s = H/14, m = Int(w/s), pad = (w-F(m)*s)/2, body = dark ? 0x2A2C30 : 0xE9E5DB, ink = dark ? 0x0E0F11 : 0x23252A; fill(box(0, 0, W, H), body)
    for j in 1..<13 { for i in 1..<max(2, m-1) { fill(circ(x0+pad+(F(i)+0.5)*s, (F(j)+0.5)*s, s*0.27), ink) } }
    let x = left ? side/2 : W-side/2; fill(circ(x, H*0.44, H*0.3), dark ? 0xD9D5CB : ink); at(x, H*0.44, turn: F(g.i(9))*30-120) { fill(box(-H*0.009, -H*0.28, H*0.018, H*0.13), dark ? ink : cream) }; for i in 0..<4 { fill(circ(x+(F(i)-1.5)*H*0.13, H*0.86, H*0.034), i == 2 ? 0xEE6A2C : mix(body, dark ? cream : coal, 0.35)) } },
  "spiral": { n, g in let k = max(W/966, H/598); at(W/2, H/2, k*1.002, flip: g.i(2) == 0) { figures[n]!.draw(&g) } }]
/// which kinds of scene suit which subject; anything not named can be tiles, panels or scattered
let suited: [String: [Scene]] = ["boat": [sea], "whale": [scatter], "lighthouse": [sea], "fish": [scatter, tilesFull], "octopus": [scatter], "plane": [scatter], "kite": [scatter], "balloon": [scatter], "rocket": [scatter], "bee": [scatter], "birds": [scatter], "planet": [scatter], "umbrella": [scatter, tilesFull], "snowflake": [scatter], "heart": [scatter, tilesFull],
  "flower": [ground], "tree": [ground], "giraffe": [ground], "penguin": [ground], "cat": [ground, panels], "pumpkin": [ground], "snail": [ground], "bicycle": [ground], "volcano": [ground], "tower": [ground], "ladder": [ground], "star": [ground], "candle": [ground], "gift": [ground, tilesFull],
  "lamps": [hanging], "mobile": [hanging], "record": [panels, tilesFull], "clock": [tilesFull], "owl": [tilesFull], "letterS": [tilesFull], "window": [tilesFull]]
func full(_ n: String, _ g: inout RNG) { if let s = redrawn[n] { s(n, &g) } else { g.pick(suited[n] ?? [tilesFull, scatter])(n, &g) } }
