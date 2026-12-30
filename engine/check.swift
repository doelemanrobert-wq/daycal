// check <dir> <plan.txt> i/n : reads each finished image with text recognition, compares with the calendar and the plan
import AppKit
import Vision
let sizeW = CommandLine.arguments.count > 5 ? Int(CommandLine.arguments[4])! : 5120, sizeH = CommandLine.arguments.count > 5 ? Int(CommandLine.arguments[5])! : 2160   // check <dir> <plan> i/n [width height]
let a = CommandLine.arguments, v = a[3].split(separator: "/").map { Int($0)! }
func n(_ s: String) -> String { s.lowercased().filter { $0.isLetter || $0.isNumber } }
var cal = Calendar(identifier: .gregorian); cal.timeZone = TimeZone(identifier: "UTC")!; let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.timeZone = cal.timeZone
for (i, l) in try! String(contentsOfFile: a[2], encoding: .utf8).split(separator: "\n").enumerated() where i % v[1] == v[0] { autoreleasepool {
  let p = l.split(separator: "|", omittingEmptySubsequences: false).map(String.init), q = p[1].split(separator: "-").map { Int($0)! }, t = cal.date(from: DateComponents(year: q[0], month: q[1], day: q[2]))!, dy = cal.ordinality(of: .day, in: .year, for: t)!
  f.dateFormat = "yyyy-MM-dd"; let iso = f.string(from: t); let s = CGImageSourceCreateWithURL(URL(fileURLWithPath: a[1]+"/"+iso+".heic") as CFURL, nil)!
  let pr = CGImageSourceCopyPropertiesAtIndex(s, 0, nil) as! [CFString: Any]; if pr[kCGImagePropertyPixelWidth] as! Int != sizeW || pr[kCGImagePropertyPixelHeight] as! Int != sizeH { print(iso, "SIZE") }
  let im = CGImageSourceCreateThumbnailAtIndex(s, 0, [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceThumbnailMaxPixelSize: sizeW*2 > sizeH*5 ? 3840 : 2560] as CFDictionary)!
  let r = VNRecognizeTextRequest(); r.recognitionLevel = .accurate; r.recognitionLanguages = ["en-US"]; r.minimumTextHeight = 0.012; try! VNImageRequestHandler(cgImage: im).perform([r])
  let got = r.results!.map { $0.topCandidates(1)[0].string }, all = n(got.joined()); var miss: [String] = []
  for fmt in ["EEEE", "MMMM", "yyyy"] { f.dateFormat = fmt; if !all.contains(n(f.string(from: t))) { miss.append(f.string(from: t)) } }
  let d = "\(cal.component(.day, from: t))"; if !got.contains(where: { $0.split(whereSeparator: { !$0.isNumber }).contains { $0 == d } }) { miss.append("day "+d) }
  if !all.contains("day\(dy)") { miss.append("Day \(dy)") }; let total = cal.range(of: .day, in: .year, for: t)!.count; if dy < total && !all.contains("\(total-dy)") { miss.append("\(total-dy) to go") }
  let words = p[9].split(separator: " ").map { n(String($0)) }.filter { $0.count > 2 }, hit = words.filter { all.contains($0) }.count; if Double(hit) < Double(words.count)*0.8 { miss.append("quote: "+p[9]) }
  if !p[8].isEmpty && !all.contains(n(p[8])) { miss.append("label: "+p[8]) }
  if !miss.isEmpty { print(iso, p[3], miss.joined(separator: "; "), "| read:", got.joined(separator: " / ")) } } }
