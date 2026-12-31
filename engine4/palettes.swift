// Flat color sets. Every set has a day and a night ground; at night the shapes keep their hue and stay readable.
struct Pal { let name: String, bg: Int, night: Int, ink: Int, s: [Int] }   // s: three colors that take turns, then a neutral
let cream = 0xF1E9DA, coal = 0x1B1A18
let pals: [Pal] = [
  Pal(name: "paper",   bg: 0xEFE8DA, night: 0x1A1814, ink: coal,     s: [0xD8352A, 0x1F4FA8, 0xF2B21B, 0xB9B2A2]),
  Pal(name: "cobalt",  bg: 0x16357F, night: 0x0A1636, ink: cream,    s: [0xEE6B2D, 0xF4B63A, 0xF0A9B4, cream]),
  Pal(name: "yellow",  bg: 0xF3B61F, night: 0x261B05, ink: coal,     s: [0xD8352A, 0x1F4FA8, 0x1B1A18, cream]),
  Pal(name: "teal",    bg: 0x0E4A4C, night: 0x072325, ink: cream,    s: [0xF0A9B4, 0xEE6B2D, 0xF4B63A, cream]),
  Pal(name: "red",     bg: 0xC8352B, night: 0x2C0B0A, ink: 0xF8EFE0, s: [0x1A2A5C, 0xF6BC3C, 0xF3B3BB, cream]),
  Pal(name: "pink",    bg: 0xF2B8C0, night: 0x2B1219, ink: 0x2A1620, s: [0xC9252B, 0x1F4FA8, 0xF6C445, cream]),
  Pal(name: "coal",    bg: 0x1C1D20, night: 0x0D0E10, ink: cream,    s: [0xE0412F, 0xF2B21B, 0x3F74DB, cream]),
  Pal(name: "sky",     bg: 0xBCD7E9, night: 0x0C1B29, ink: 0x14233F, s: [0x1F4FA8, 0xE4472F, 0xF6C445, cream]),
  Pal(name: "orange",  bg: 0xEE7034, night: 0x2A1006, ink: 0x260E04, s: [0x1B2A63, 0xFFD166, 0xB3261E, cream]),
  Pal(name: "green",   bg: 0x1D6447, night: 0x082418, ink: cream,    s: [0xF6BC3C, 0xF0A9B4, 0xEE6B2D, cream]),
  Pal(name: "mint",    bg: 0xBFDFCB, night: 0x0B211A, ink: 0x0F332B, s: [0x1C6B4C, 0xE8562E, 0x1F4FA8, 0xFBF5E9]),
  Pal(name: "stone",   bg: 0xD3D0C9, night: 0x161719, ink: coal,     s: [0xE8562E, 0x26282C, 0x1F6F6B, 0xF7F3EA]),
  Pal(name: "violet",  bg: 0x46378F, night: 0x171033, ink: cream,    s: [0xF6BC3C, 0xF0A9B4, 0xEE6B2D, cream]),
  Pal(name: "clay",    bg: 0xD98C6A, night: 0x27120B, ink: 0x2A1109, s: [0x7A1F1B, 0x1B2A63, 0xF9D27A, 0xF8EEDD])]
/// more light in the same hue; only when a color is at full light does it move toward white
func brighter(_ h: Int) -> Int { let r = h >> 16 & 255, g = h >> 8 & 255, b = h & 255, m = max(r, g, b); if m >= 224 { return mix(h, 0xFFFFFF, 0.05) }; let k = 1.05; return min(255, Int(Double(r)*k+1)) << 16 | min(255, Int(Double(g)*k+1)) << 8 | min(255, Int(Double(b)*k+1)) }
var dark = false
/// colors in use: ground G, ink K, three colors A B C and a neutral D
var G = 0, K = 0, A = 0, B = 0, C = 0, D = 0
func use(_ p: Pal, turn: Int) { G = dark ? p.night : p.bg; K = dark ? 0xEBE3D4 : p.ink
  var s = p.s.map { h -> Int in guard dark else { return h }; var x = h == coal ? 0x9A9384 : mix(h, p.night, 0.07), n = 0; while contrast(x, p.night) < 2.9 && n < 60 { x = brighter(x); n += 1 }; return x }
  let o = [[0, 1, 2], [1, 2, 0], [2, 0, 1], [0, 2, 1], [1, 0, 2], [2, 1, 0]][turn % 6]; s = [s[o[0]], s[o[1]], s[o[2]], s[3]]; A = s[0]; B = s[1]; C = s[2]; D = s[3] }
