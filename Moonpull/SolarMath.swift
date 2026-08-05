import Foundation

enum SolarMath {

    struct SunTimes {
        var sunrise: Date?
        var sunset: Date?
        var polarDay: Bool
        var polarNight: Bool
    }

    static func dayOfYear(_ date: Date) -> Int {
        Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
    }

    static func declination(_ date: Date) -> Double {
        let n = Double(dayOfYear(date))
        return -23.44 * cos(deg2rad(360.0/365.0 * (n + 10.0)))
    }

    static func sunTimes(latitude lat: Double, date: Date = Date()) -> SunTimes {
        let dec = declination(date)
        let cosH = -tan(deg2rad(lat)) * tan(deg2rad(dec))
        if cosH < -1 { return SunTimes(sunrise: startOfDay(date), sunset: endOfDay(date), polarDay: true, polarNight: false) }
        if cosH > 1  { return SunTimes(sunrise: nil, sunset: nil, polarDay: false, polarNight: true) }
        let H = rad2deg(acos(cosH))
        let halfDayHours = H / 15.0
        let sunrise = timeAt(hour: 12.0 - halfDayHours, date: date)
        let sunset  = timeAt(hour: 12.0 + halfDayHours, date: date)
        return SunTimes(sunrise: sunrise, sunset: sunset, polarDay: false, polarNight: false)
    }

    static func isDaylight(_ t: Date, latitude lat: Double) -> Bool {
        let s = sunTimes(latitude: lat, date: t)
        if s.polarDay { return true }
        if s.polarNight { return false }
        guard let sr = s.sunrise, let ss = s.sunset else { return false }
        return t >= sr && t <= ss
    }

    private static func timeAt(hour: Double, date: Date) -> Date {
        let cal = Calendar.current
        let start = cal.startOfDay(for: date)
        let secs = max(0, min(24, hour)) * 3600.0
        return start.addingTimeInterval(secs)
    }
    private static func startOfDay(_ d: Date) -> Date { Calendar.current.startOfDay(for: d) }
    private static func endOfDay(_ d: Date) -> Date { Calendar.current.startOfDay(for: d).addingTimeInterval(86399) }

    private static func deg2rad(_ d: Double) -> Double { d * .pi / 180 }
    private static func rad2deg(_ r: Double) -> Double { r * 180 / .pi }
}
