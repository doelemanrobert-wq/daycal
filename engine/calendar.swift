// Finds the special days of any year: Easter, the seasons, King's Day, Friday the 13th and so on (Dutch calendar and time).
import Foundation
struct Year { let y: Int
  static let cal: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "UTC")!; return c }()
  var start: Date { Self.cal.date(from: DateComponents(year: y, month: 1, day: 1))! }
  var total: Int { y % 4 == 0 && (y % 100 != 0 || y % 400 == 0) ? 366 : 365 }
  func key(_ m: Int, _ d: Int) -> String { String(format: "%02d-%02d", m, d) }
  /// 1 is Sunday, 7 is Saturday
  func weekday(_ m: Int, _ d: Int) -> Int { Self.cal.component(.weekday, from: Self.cal.date(from: DateComponents(year: y, month: m, day: d))!) }
  func nth(_ n: Int, _ wd: Int, _ m: Int) -> Int { 1+(wd-weekday(m, 1)+7) % 7+(n-1)*7 }
  func lastSunday(_ m: Int) -> Int { 31-(weekday(m, 31)-1) }   // for months of 31 days
  var easter: (Int, Int) { let a = y % 19, b = y/100, c = y % 100, h = (19*a+b-b/4-(b-(b+8)/25+1)/3+15) % 30, l = (32+2*(b % 4)+2*(c/4)-h-c % 4) % 7, k = (a+11*h+22*l)/451, n = h+l-7*k+114; return (n/31, n % 31+1) }
  /// Start of a season in Dutch time (0 spring ... 3 winter). Meeus, Astronomical Algorithms, chapter 27; good to about a minute.
  func season(_ i: Int) -> Date { let t = Double(y-2000)/1000
    let q: [[Double]] = [[2451623.80984, 365242.37404, 0.05169, -0.00411, -0.00057], [2451716.56767, 365241.62603, 0.00325, 0.00888, -0.00030], [2451810.21715, 365242.01767, -0.11575, 0.00337, 0.00078], [2451900.05952, 365242.74049, -0.06223, -0.00823, 0.00032]]
    let j0 = q[i].reversed().reduce(0) { $0*t+$1 }, T = (j0-2451545)/36525, w = (35999.373*T-2.47) * .pi/180, dl = 1+0.0334*cos(w)+0.0007*cos(2*w)
    let s: [(Double, Double, Double)] = [(485, 324.96, 1934.136), (203, 337.23, 32964.467), (199, 342.08, 20.186), (182, 27.85, 445267.112), (156, 73.14, 45036.886), (136, 171.52, 22518.443), (77, 222.54, 65928.934), (74, 296.72, 3034.906), (70, 243.58, 9037.513), (58, 119.81, 33718.147), (52, 297.17, 150.678), (50, 21.02, 2281.226), (45, 247.54, 29929.562), (44, 325.15, 31555.956), (29, 60.93, 4443.417), (18, 155.12, 67555.328), (17, 288.79, 4562.452), (16, 198.04, 62894.029), (14, 199.76, 31436.921), (12, 95.39, 14577.848), (12, 287.11, 31931.756), (12, 320.81, 34777.259), (9, 227.73, 1222.114), (8, 15.45, 16859.074)]
    let sum = s.reduce(0) { $0+$1.0*cos(($1.1+$1.2*T) * .pi/180) }; return Date(timeIntervalSince1970: (j0+0.00001*sum/dl-2440587.5)*86400-70) }
  func seasonKey(_ i: Int) -> String { var c = Self.cal; c.timeZone = TimeZone(identifier: "Europe/Amsterdam")!; let d = c.dateComponents([.month, .day], from: season(i)); return key(d.month!, d.day!) }
  /// date -> name of the special day, as used in specials.txt. Later lines win when two fall on one date.
  var specials: [String: String] { var o: [String: String] = [:]; let e = easter
    for m in 1...12 where weekday(m, 13) == 6 { o[key(m, 13)] = "friday13-\(o.count % 3)" }
    for k in ["02-14", "03-14", "04-01", "04-12", "05-18", "05-20", "07-20", "10-04", "11-11"] { o[k] = k }
    o[key(1, nth(3, 2, 1))] = "bluemonday"; for (i, n) in ["spring", "summer", "autumn", "winter"].enumerated() { o[seasonKey(i)] = n }
    if total == 365 { o["07-02"] = "half" } else { o["07-01"] = "half-leap" }
    o[key(5, nth(2, 1, 5))] = "mothersday"; o[key(6, nth(3, 1, 6))] = "fathersday"
    o[weekday(4, 27) == 1 ? "04-26" : "04-27"] = "kingsday"; o[key(e.0, e.1)] = e.0 == 3 && e.1 == lastSunday(3) ? "easter-clock" : "easter"
    o["10-31"] = lastSunday(10) == 31 ? "halloween-clock" : "halloween"
    for k in ["01-01", "05-04", "05-05", "12-05", "12-24", "12-25", "12-26", "12-31"] { o[k] = k }
    if y == 2027 { o["01-01"] = "2027-01-01"; o["03-20"] = "2027-03-20"; o["09-13"] = "2027-09-13" }   // the three designs that were approved first
    return o } }
