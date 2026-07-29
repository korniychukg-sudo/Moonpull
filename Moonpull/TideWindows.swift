import Foundation

enum WindowKind: String {
    case tidepool, walk, golden, surf, fishing
    var title: String {
        switch self {
        case .tidepool: return "Tidepooling"
        case .walk:     return "Low-tide walk"
        case .golden:   return "Golden hour"
        case .surf:     return "Surf & paddle"
        case .fishing:  return "Fishing bite"
        }
    }
}

struct TideWindow: Identifiable {
    let id = UUID()
    let kind: WindowKind
    let start: Date
    let end: Date
    let good: Bool           // good vs fair
    let why: String
}

enum TideWindows {

    // All of a coast's activity windows for the local day containing `date`.
    static func forDay(_ coast: Coast, date: Date = Date()) -> [TideWindow] {
        let cal = Calendar.current
        let dayStart = cal.startOfDay(for: date)
        let dayEnd = dayStart.addingTimeInterval(86400)
        let sun = SolarMath.sunTimes(latitude: coast.latitude, date: date)

        let (highs, lows, midsUp, midsDown) = extrema(coast, from: dayStart, to: dayEnd)
        var out: [TideWindow] = []

        // Tidepooling & low-tide walk — around each low, in daylight
        for l in lows {
            let day = isDay(l, sun)
            let tpStart = clamp(l.addingTimeInterval(-90*60), dayStart, dayEnd)
            let tpEnd = clamp(l.addingTimeInterval(90*60), dayStart, dayEnd)
            out.append(TideWindow(kind: .tidepool, start: tpStart, end: tpEnd, good: day,
                                  why: day ? "Water is at its lowest — rock pools and flats are exposed."
                                           : "Lowest water, but around darkness — bring a light."))
            let wStart = clamp(l.addingTimeInterval(-45*60), dayStart, dayEnd)
            let wEnd = clamp(l.addingTimeInterval(120*60), dayStart, dayEnd)
            if day {
                out.append(TideWindow(kind: .walk, start: wStart, end: wEnd, good: true,
                                      why: "The most sand and shoreline are bared for an easy walk."))
            }
        }

        // Golden hour — sunrise & sunset ±40 min, annotate tide state
        if let sr = sun.sunrise {
            out.append(golden(coast, at: sr, dayStart, dayEnd, "Sunrise light over the water."))
        }
        if let ss = sun.sunset {
            out.append(golden(coast, at: ss, dayStart, dayEnd, "Sunset light over the water."))
        }

        // Surf & paddle — mid-tide, in daylight (moving water, mid depth)
        for m in (midsUp + midsDown) {
            guard isDay(m, sun) else { continue }
            let s = clamp(m.addingTimeInterval(-60*60), dayStart, dayEnd)
            let e = clamp(m.addingTimeInterval(60*60), dayStart, dayEnd)
            out.append(TideWindow(kind: .surf, start: s, end: e, good: false,
                                  why: "Mid-tide — the water is moving and at a workable depth."))
        }

        // Fishing bite — around each tide turn (folk heuristic)
        for turn in (highs + lows) {
            let s = clamp(turn.addingTimeInterval(-50*60), dayStart, dayEnd)
            let e = clamp(turn.addingTimeInterval(50*60), dayStart, dayEnd)
            out.append(TideWindow(kind: .fishing, start: s, end: e, good: false,
                                  why: "Fish often feed as the tide turns and currents shift."))
        }

        return out.sorted { $0.start < $1.start }
    }

    // The next few upcoming windows from `now` (for the Today tab).
    static func upcoming(_ coast: Coast, from now: Date, limit: Int) -> [TideWindow] {
        var pool = forDay(coast, date: now).filter { $0.end > now }
        if pool.count < limit {
            let tomorrow = Calendar.current.startOfDay(for: now).addingTimeInterval(86400 + 3600)
            pool += forDay(coast, date: tomorrow).filter { $0.end > now }
        }
        return Array(pool.prefix(limit))
    }

    // MARK: helpers

    private static func golden(_ coast: Coast, at t: Date, _ dayStart: Date, _ dayEnd: Date, _ base: String) -> TideWindow {
        let s = clamp(t.addingTimeInterval(-40*60), dayStart, dayEnd)
        let e = clamp(t.addingTimeInterval(40*60), dayStart, dayEnd)
        let st = TideMath.state(coast, at: t)
        let tideNote = st.rising ? " Tide is rising." : " Tide is falling."
        return TideWindow(kind: .golden, start: s, end: e, good: true, why: base + tideNote)
    }

    private static func isDay(_ t: Date, _ sun: SolarMath.SunTimes) -> Bool {
        if sun.polarDay { return true }
        if sun.polarNight { return false }
        guard let sr = sun.sunrise, let ss = sun.sunset else { return false }
        return t >= sr && t <= ss
    }

    private static func clamp(_ t: Date, _ lo: Date, _ hi: Date) -> Date {
        min(max(t, lo), hi)
    }

    // Scan the day for tide highs, lows, and mid-tide crossings (rising/falling).
    private static func extrema(_ coast: Coast, from a: Date, to b: Date)
        -> (highs: [Date], lows: [Date], midsUp: [Date], midsDown: [Date]) {
        var highs: [Date] = [], lows: [Date] = [], midsUp: [Date] = [], midsDown: [Date] = []
        let step = 5.0 / 60.0
        let t0 = TideMath.hoursSinceEpoch(a)
        let t1 = TideMath.hoursSinceEpoch(b)
        var prev = TideMath.height(coast, hours: t0)
        var prevSlope = TideMath.height(coast, hours: t0 + 0.01) - prev
        var t = t0 + step
        // approximate mean for mid crossings
        let mean = 0.0
        var prevAbove = prev > mean
        while t <= t1 {
            let h = TideMath.height(coast, hours: t)
            let slope = h - prev
            if prevSlope > 0 && slope <= 0 { highs.append(TideMath.dateFromHours(t - step/2)) }
            if prevSlope < 0 && slope >= 0 { lows.append(TideMath.dateFromHours(t - step/2)) }
            let above = h > mean
            if above != prevAbove {
                if above { midsUp.append(TideMath.dateFromHours(t)) }
                else { midsDown.append(TideMath.dateFromHours(t)) }
            }
            prev = h; prevSlope = slope; prevAbove = above; t += step
        }
        return (highs, lows, midsUp, midsDown)
    }
}
