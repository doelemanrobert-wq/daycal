// Fits the 2560x1080 designs to taller screens. The width stays 2560; H grows (1440 for 16:9, 1600 for 16:10, about 1660 for a MacBook).
import AppKit
var showCount = true, showQuote = true                // the user can hide "Day 1 of 365, 364 to go" and the quote
/// Sets the design space for a screen. Taller screens get extra height, very wide ones (32:9) extra width, so type and art keep their size.
func canvas(_ pixels: F, _ ratio: F) { if ratio > 2.5 { H = 1080; W = 1080*ratio } else { W = 2560; H = W/ratio }; S = pixels/W }
var X: F { W-2560 }                                     // extra width
var E: F { H-1080 }                                     // extra height
func grow(_ most: F) -> F { 1+(most-1)*min(1, E/520) }    // how much larger the art gets
var capY: F { E*0.06 }                                  // captions keep clear of the menu bar
var textBottom: F { H-88-E*0.2 }                        // the lowest line keeps clear of the Dock
var top: F = 0, bot: F = 1080                           // edges of the screen, in the coordinates of the scene being drawn
/// light patterns cover the whole height
func spreadLight(_ x: CGContext) { let k = H/1080; x.translateBy(x: -(k-1)*W/2, y: 0); x.scaleBy(x: k*W/2560, y: k) }
/// per scene: where it holds on (0 top, 0.5 middle, 1 bottom), how large it may get, and the x it grows from
let fits: [String: (F, F, F)] = [
"balance": (1, 1.0, 2560), "sunrise": (1, 1.25, 1820), "rainbow": (1, 1.02, 2560), "tiles": (0, 1, 2560), "cradle": (0, 1.05, 2560), "mobile": (0.35, 1.0, 2560), "tower": (1, 1.3, 1820), "planet": (0.5, 1.15, 1830),
"flower": (1, 1.12, 1860), "boat": (0.5, 1.28, 1820), "mountains": (1, 1.12, 2560), "coffee": (0.75, 1.18, 1820), "radio": (0.5, 1.04, 2560), "record": (0.5, 1.02, 2560), "fan": (0.6, 1, 1820), "dominoes": (0.7, 1.05, 2560),
"bars": (1, 1.05, 2560), "arches": (1, 1.2, 1880), "capsules": (0.5, 1.0, 2560), "eclipse": (0.5, 1.12, 1830), "fish": (0.5, 1.03, 2000), "kite": (0.5, 1.05, 1960), "umbrella": (0.5, 1.15, 1830), "lamps": (0.3, 1.05, 1820),
"clock": (0.5, 1.33, 1820), "midnight": (0.5, 1.33, 1820), "ring": (0, 1.3, 2560), "strings": (0, 1.05, 2560), "dots": (0, 1, 2560), "spiral": (0.5, 1.0, 2560), "balloon": (0.5, 1.12, 1860), "bicycle": (0.65, 1.03, 1840), "plane": (0.4, 1.06, 2560),
"heart": (0.5, 1.15, 1830), "egg": (0.5, 1.3, 1820), "crown": (0.5, 1.3, 1830), "candle": (1, 1.3, 1850), "birds": (0.5, 1.08, 2560), "odd": (0.5, 1, 1820), "half": (0.5, 1.33, 1820), "pi": (0.5, 1.33, 1820), "moonlanding": (1, 1.1, 1900),
"rocket": (0.5, 1.1, 1830), "ladder": (1, 1.12, 1900), "leaves": (0.5, 1.0, 2560), "longnight": (0.85, 1.05, 1830), "bigsun": (0.5, 1.08, 1900), "cat": (1, 1.35, 1830), "pumpkin": (0.5, 1.35, 1830), "lantern": (0.35, 1.1, 1830),
"letterS": (0.5, 1.1, 1830), "star": (1, 1.03, 1830), "tree": (1, 1.28, 1830), "gift": (1, 1.1, 1840), "fireworks": (0.4, 1.05, 1830),
"waves": (1, 1.35, 1280), "skyline": (1, 1.35, 1280), "window": (1, 1.3, 1280), "hill": (1, 1, 1280), "phases": (0.75, 1, 1280)]
var zoom: F = 1, slide: F = 0
/// where x on the screen is, in the coordinates of the scene (keeps floors and tables clear of the text)
func onScreen(_ x: F) -> F { (x-slide)/zoom }
func place(_ scene: String) { let (a, m, x) = fits[scene]!, s = grow(m), dy = a*(H-1080*s); zoom = s; slide = x*(1-s); top = -dy/s; bot = (H-dy)/s; c.translateBy(x: x*(1-s)+(bands.contains(scene) ? 0 : X/2), y: dy); c.scaleBy(x: s, y: s) }
