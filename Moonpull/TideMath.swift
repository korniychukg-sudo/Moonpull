import Foundation

// An educational harmonic tide model. NOT for navigation — it blends a few
// idealised constituents (lunar M2, solar S2, diurnal K1) to reproduce the
// *shape* of real tides: two highs a day, the spring/neap fortnightly beat,
// and diurnal-dominant coasts with one tide a day. Numbers are illustrative.
enum TideMath {

    // Constituent periods, in hours.
    static let periodM2 = 12.4206   // principal lunar semidiurnal
    static let periodS2 = 12.0000   // principal solar semidiurnal
    static let periodK1 = 23.9345   // lunisolar diurnal

    // Reference epoch: 2000-01-01 00:00 UTC. Kept fixed so the model is
    // deterministic and offline.
    static let epoch: TimeInterval = 946684800

    static func hoursSinceEpoch(_ date: Date) -> Double {
        (date.timeIntervalSince1970 - epoch) / 3600.0
    }

    // Modelled water height for a coast, in metres relative to mean sea level.
    static func height(_ coast: Coast, hours t: Double) -> Double {
        let r = coast.meanRange
        let d = coast.diurnalMix
        // Semidiurnal amplitudes fall off sharply as a coast becomes diurnal-
        // dominant, so a diurnal coast (high d) really does show ONE high and one
        // low a day (its curve is dominated by the ~24h K1 term), a mixed coast
        // keeps two unequal cycles, and a semidiurnal coast (d=0) is unaffected.
        let semiScale = pow(1.0 - d, 1.2)
        let aM = r * 0.34 * semiScale
        let aS = r * 0.15 * semiScale
        let aK = r * 0.5 * d
        let p = coast.lagHours
        let m = aM * cos(2 * .pi * (t - p) / periodM2)
        let s = aS * cos(2 * .pi * (t - p * 0.96) / periodS2)
        let k = aK * cos(2 * .pi * (t - p * 1.3) / periodK1)
        return m + s + k
    }

    struct TideState {
        var height: Double          // metres relative to MSL, now
        var rising: Bool
        var fraction: Double        // 0 (recent low) .. 1 (recent/next high)
        var nextHigh: Date?
        var nextLow: Date?
        var localMin: Double
        var localMax: Double
    }

    // Full "now" state for a coast, scanning a window around the given date.
    static func state(_ coast: Coast, at date: Date) -> TideState {
        let t0 = hoursSinceEpoch(date)
        let h0 = height(coast, hours: t0)
        let hNext = height(coast, hours: t0 + 0.02)
        let rising = hNext > h0

        // scan forward for the next high (local max) and next low (local min)
        var nextHigh: Date? = nil
        var nextLow: Date? = nil
        var prev = h0
        var prevSlopePos = rising
        let step = 3.0 / 60.0 // 3 minutes
        var t = t0 + step
        while t < t0 + 26 {   // up to ~26h ahead covers diurnal coasts
            let h = height(coast, hours: t)
            let slopePos = h > prev
            if prevSlopePos && !slopePos && nextHigh == nil {
                nextHigh = dateFromHours(t - step/2)
            }
            if !prevSlopePos && slopePos && nextLow == nil {
                nextLow = dateFromHours(t - step/2)
            }
            if nextHigh != nil && nextLow != nil { break }
            prev = h; prevSlopePos = slopePos; t += step
        }

        // local envelope for the dial: min/max across roughly one dominant
        // period (wider for ~24h diurnal coasts so it captures a full cycle)
        let win = coast.diurnalMix > 0.5 ? 13.0 : 7.0
        var lo = h0, hi = h0
        var u = t0 - win
        while u <= t0 + win {
            let h = height(coast, hours: u)
            lo = min(lo, h); hi = max(hi, h); u += step
        }
        let frac = hi > lo ? (h0 - lo) / (hi - lo) : 0.5

        return TideState(height: h0, rising: rising, fraction: max(0, min(1, frac)),
                         nextHigh: nextHigh, nextLow: nextLow, localMin: lo, localMax: hi)
    }

    static func dateFromHours(_ t: Double) -> Date {
        Date(timeIntervalSince1970: epoch + t * 3600.0)
    }

    // Sample a 24h curve starting `startHoursAgo` before now (for charts).
    static func curve(_ coast: Coast, from date: Date, hoursSpan: Double, samples: Int) -> [Double] {
        let t0 = hoursSinceEpoch(date)
        var out: [Double] = []
        for i in 0...samples {
            let t = t0 + hoursSpan * Double(i) / Double(samples)
            out.append(height(coast, hours: t))
        }
        return out
    }

    // ---- Moon phase (approx synodic) ----
    // Returns 0..1 where 0 = new, 0.5 = full.
    static func moonPhase(_ date: Date) -> Double {
        let synodic = 29.530588853
        let knownNewMoon: TimeInterval = 947182440 // 2000-01-06 18:14 UTC
        let days = (date.timeIntervalSince1970 - knownNewMoon) / 86400.0
        var phase = (days / synodic).truncatingRemainder(dividingBy: 1)
        if phase < 0 { phase += 1 }
        return phase
    }

    static func moonPhaseName(_ p: Double) -> String {
        switch p {
        case ..<0.03, 0.97...: return "New Moon"
        case ..<0.22: return "Waxing Crescent"
        case ..<0.28: return "First Quarter"
        case ..<0.47: return "Waxing Gibbous"
        case ..<0.53: return "Full Moon"
        case ..<0.72: return "Waning Gibbous"
        case ..<0.78: return "Last Quarter"
        default:       return "Waning Crescent"
        }
    }

    // Spring tides near new/full, neap near quarters. Returns 0 (neap) .. 1 (spring).
    static func springStrength(_ p: Double) -> Double {
        // distance to nearest syzygy (0 or 0.5 or 1)
        let d = min(abs(p - 0), min(abs(p - 0.5), abs(p - 1)))
        // d ranges 0 (syzygy) .. 0.25 (quarter)
        return max(0, 1 - d / 0.25)
    }
}
