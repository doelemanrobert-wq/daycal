// The fonts people can choose from. Sizes are matched on capital height, so every font takes up about the same room.
import AppKit
struct Face { let name: String, file: String?, small: String?      // small: another file for the small text
  var big: [Int: F] = [:], text: [Int: F] = [:]                     // variable font settings for the large date and for the small text
  var scale: F = 1, smallScale: F = 1, track: F = -0.035, smallTrack: F = 0, bolder: F = 0, space: F = 0 }   // bolder: thickens small text, in percent of its size; space: extra room between words
let wght = 2003265652, opsz = 1869640570
let faces: [Face] = [
  Face(name: "Helvetica Neue", file: nil, small: nil),
  Face(name: "Questrial", file: "questrial/Questrial-Regular.ttf", small: nil, track: -0.035, space: 0.06),
  Face(name: "Plus Jakarta Sans", file: "plusjakartasans/PlusJakartaSans[wght].ttf", small: nil, big: [wght: 400], text: [wght: 450], track: -0.04, space: 0.10),
  Face(name: "Montserrat", file: "montserrat/Montserrat[wght].ttf", small: nil, big: [wght: 400], text: [wght: 450], scale: 0.96, smallScale: 0.95, track: -0.045, space: 0.05),
  Face(name: "Ubuntu", file: "ubuntu/Ubuntu-Light.ttf", small: "ubuntu/Ubuntu-Regular.ttf", track: -0.03),
  Face(name: "Lora", file: "lora/Lora[wght].ttf", small: nil, big: [wght: 400], text: [wght: 430], track: -0.025, smallTrack: 0.005),
  Face(name: "Merriweather", file: "merriweather/Merriweather[opsz,wdth,wght].ttf", small: nil, big: [wght: 300, opsz: 144], text: [wght: 380, opsz: 18], scale: 0.97, smallScale: 0.95, track: -0.032, space: 0.10),
  Face(name: "Poiret One", file: "poiretone/PoiretOne-Regular.ttf", small: nil, scale: 1.04, smallScale: 1.24, track: -0.02, smallTrack: 0.02, bolder: 2.6)]
var face = faces[0]
var loaded: [String: CTFontDescriptor] = [:]
func font(_ size: F) -> CTFont { let small = size < 60, helv: F = 0.714
  guard let f = small ? face.small ?? face.file : face.file else { return NSFont(name: "HelveticaNeue", size: size)! }
  if loaded[f] == nil { let u = here.appendingPathComponent("fonts/"+f); loaded[f] = (CTFontManagerCreateFontDescriptorsFromURL(u as CFURL) as? [CTFontDescriptor])?.first }
  guard var d = loaded[f] else { return NSFont(name: "HelveticaNeue", size: size)! }   // a missing file never leaves the wallpaper without a date
  let v = small ? face.text : face.big; if !v.isEmpty { d = CTFontDescriptorCreateCopyWithAttributes(d, [kCTFontVariationAttribute: v] as CFDictionary) }
  let probe = CTFontCreateWithFontDescriptor(d, 100, nil), k = helv*100/CTFontGetCapHeight(probe); return CTFontCreateWithFontDescriptor(d, size*k*(small ? face.smallScale : face.scale), nil) }
