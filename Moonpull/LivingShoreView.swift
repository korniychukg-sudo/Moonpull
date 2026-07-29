import SwiftUI

// A living, animated coast diorama drawn entirely in Canvas. The sky follows the
// real time of day, the Moon shows its real phase, and the water rises and falls
// with the modelled tide for the coast — all recomputed live.
struct LivingShoreView: View {
    let coast: Coast
    var height: CGFloat = 300

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { ctx, size in
                draw(ctx, size, timeline.date)
            }
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Tide.line, lineWidth: 1))
    }

    // MARK: draw

    private func draw(_ ctx: GraphicsContext, _ size: CGSize, _ now: Date) {
        let w = size.width, h = size.height
        let t = now.timeIntervalSinceReferenceDate
        let seed = coast.id.unicodeScalars.reduce(UInt64(7)) { $0 &* 131 &+ UInt64($1.value) }

        let sun = SolarMath.sunTimes(latitude: coast.latitude, date: now)
        let cat = skyCategory(now, sun)
        let sky = skyColors(cat)
        let horizonY = h * 0.52

        // sky
        ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: horizonY)),
                 with: .linearGradient(Gradient(colors: [sky.top, sky.mid, sky.bottom]),
                                       startPoint: CGPoint(x: 0, y: 0), endPoint: CGPoint(x: 0, y: horizonY)))

        // stars (night + twilight)
        let darkness = cat == .night ? 1.0 : (cat == .twilight ? 0.5 : 0.0)
        if darkness > 0.01 { drawStars(ctx, w, horizonY, t, darkness, seed) }

        // celestial body
        drawSky(ctx, w, h, horizonY, now, sun, cat)

        // distant clouds by day
        if cat != .night { drawClouds(ctx, w, horizonY, t, sky.bottom, seed) }

        // sea band at horizon
        let seaTop = cat == .day ? Tide.seaLight : Tide.sea
        ctx.fill(Path(CGRect(x: 0, y: horizonY, width: w, height: h - horizonY)),
                 with: .linearGradient(Gradient(colors: [seaTop.opacity(0.8), Tide.nightDeep]),
                                       startPoint: CGPoint(x: 0, y: horizonY), endPoint: CGPoint(x: 0, y: h)))

        // tide water level (cheap eval)
        let raw = TideMath.height(coast, hours: TideMath.hoursSinceEpoch(now))
        let norm = max(-1, min(1, raw / (coast.meanRange * 0.55)))     // -1..1
        let waterTopY = h - CGFloat(0.24 + 0.30 * (norm * 0.5 + 0.5)) * h   // higher norm -> higher water

        // foreground beach + rocks (drawn before water so rising water submerges them)
        drawForeground(ctx, w, h, seed)

        // water body with animated surface
        drawWater(ctx, w, h, waterTopY, t, cat, sky.bottom)

        // glint of the celestial body on the water
        drawGlint(ctx, w, h, horizonY, waterTopY, now, sun, cat, t)

        // ambient life
        if cat == .day || cat == .twilight {
            drawBirds(ctx, w, horizonY, t, seed)
            drawBoat(ctx, w, horizonY, waterTopY, t, seed)
        } else {
            drawShootingStar(ctx, w, horizonY, t, seed)
        }
    }

    // MARK: sky category & colors

    private enum SkyCat { case day, twilight, night }
    private struct SkyPalette { let top: Color; let mid: Color; let bottom: Color }

    private func skyCategory(_ now: Date, _ sun: SolarMath.SunTimes) -> SkyCat {
        if sun.polarDay { return .day }
        if sun.polarNight { return .night }
        guard let sr = sun.sunrise, let ss = sun.sunset else { return .night }
        let twi: TimeInterval = 45 * 60
        if now >= sr.addingTimeInterval(twi) && now <= ss.addingTimeInterval(-twi) { return .day }
        if (now >= sr.addingTimeInterval(-twi) && now <= sr.addingTimeInterval(twi)) ||
           (now >= ss.addingTimeInterval(-twi) && now <= ss.addingTimeInterval(twi)) { return .twilight }
        return .night
    }

    private func skyColors(_ c: SkyCat) -> SkyPalette {
        switch c {
        case .day:      return SkyPalette(top: Color(hex: 0x1E5C86), mid: Color(hex: 0x3E8DAE), bottom: Color(hex: 0x86C0D2))
        case .twilight: return SkyPalette(top: Color(hex: 0x162743), mid: Color(hex: 0x6B4568), bottom: Color(hex: 0xD68A5A))
        case .night:    return SkyPalette(top: Color(hex: 0x050F1C), mid: Color(hex: 0x0A1B2E), bottom: Color(hex: 0x123047))
        }
    }

    // MARK: sky bodies

    private func drawSky(_ ctx: GraphicsContext, _ w: CGFloat, _ h: CGFloat, _ horizonY: CGFloat,
                         _ now: Date, _ sun: SolarMath.SunTimes, _ cat: SkyCat) {
        let daytime = cat != .night
        var frac = 0.5
        if let sr = sun.sunrise, let ss = sun.sunset {
            if daytime {
                let span = ss.timeIntervalSince(sr)
                if span > 0 { frac = (now.timeIntervalSince(sr) / span) }
            } else {
                // night fraction from sunset to next sunrise (approx: use 0..1 across the dark hours)
                let cal = Calendar.current
                let hr = Double(cal.component(.hour, from: now)) + Double(cal.component(.minute, from: now))/60
                frac = hr < 12 ? (hr + 4) / 12 : (hr - (12)) / 12   // rough arc for the moon
            }
        }
        frac = max(0.05, min(0.95, frac))
        let x = w * CGFloat(frac)
        let y = horizonY - CGFloat(sin(frac * .pi)) * horizonY * 0.62 - 8

        if daytime {
            // sun with glow
            let glow = CGRect(x: x-70, y: y-70, width: 140, height: 140)
            ctx.fill(Path(ellipseIn: glow), with: .radialGradient(
                Gradient(colors: [Color(hex: 0xFFE9A8).opacity(0.5), Color(hex: 0xFFE9A8).opacity(0)]),
                center: CGPoint(x: x, y: y), startRadius: 0, endRadius: 70))
            ctx.fill(Path(ellipseIn: CGRect(x: x-24, y: y-24, width: 48, height: 48)),
                     with: .color(cat == .twilight ? Color(hex: 0xF6B24A) : Color(hex: 0xFFF3D2)))
        } else {
            drawMoon(ctx, CGPoint(x: x, y: y), 26, TideMath.moonPhase(now))
        }
    }

    private func drawMoon(_ ctx: GraphicsContext, _ c: CGPoint, _ R: CGFloat, _ phase: Double) {
        // glow
        ctx.fill(Path(ellipseIn: CGRect(x: c.x-R*2.4, y: c.y-R*2.4, width: R*4.8, height: R*4.8)),
                 with: .radialGradient(Gradient(colors: [Tide.moon.opacity(0.35), Tide.moon.opacity(0)]),
                                       center: c, startRadius: 0, endRadius: R*2.4))
        // lit disc
        ctx.fill(Path(ellipseIn: CGRect(x: c.x-R, y: c.y-R, width: R*2, height: R*2)), with: .color(Tide.moon))
        // shadow crescent
        let f: Double = phase <= 0.5 ? phase/0.5 : (1-phase)/0.5      // 0 new .. 1 full
        if f < 0.98 {
            let mag = CGFloat(f) * R * 2
            let dir: CGFloat = phase < 0.5 ? -1 : 1
            var shadow = ctx
            shadow.clip(to: Path(ellipseIn: CGRect(x: c.x-R, y: c.y-R, width: R*2, height: R*2)))
            shadow.fill(Path(ellipseIn: CGRect(x: c.x + dir*mag - R, y: c.y-R, width: R*2, height: R*2)),
                        with: .color(Color(hex: 0x0A1826)))
        }
    }

    // MARK: stars & clouds

    private func drawStars(_ ctx: GraphicsContext, _ w: CGFloat, _ horizonY: CGFloat, _ t: Double, _ darkness: Double, _ seed: UInt64) {
        var r = RNGx(seed)
        for i in 0..<70 {
            let x = CGFloat(r.f()) * w
            let y = CGFloat(r.f()) * horizonY * 0.9
            let tw = 0.4 + 0.6 * (0.5 + 0.5 * sin(t*1.5 + Double(i)))
            let s = CGFloat(0.7 + r.f()*1.6)
            ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: s, height: s)),
                     with: .color(Color.white.opacity(tw * darkness * 0.9)))
        }
    }

    private func drawClouds(_ ctx: GraphicsContext, _ w: CGFloat, _ horizonY: CGFloat, _ t: Double, _ tint: Color, _ seed: UInt64) {
        var r = RNGx(seed &+ 3)
        for _ in 0..<4 {
            let baseX = CGFloat(r.f()) * w
            let y = CGFloat(r.f()) * horizonY * 0.5 + 10
            let drift = CGFloat((t * 4).truncatingRemainder(dividingBy: Double(w + 200))) - 100
            let x = (baseX + drift).truncatingRemainder(dividingBy: w + 200) - 100
            let ww = CGFloat(70 + r.f()*90)
            for k in 0..<3 {
                let bx = x + CGFloat(k)*ww*0.4
                ctx.fill(Path(ellipseIn: CGRect(x: bx, y: y, width: ww*0.6, height: ww*0.24)),
                         with: .color(tint.opacity(0.18)))
            }
        }
    }

    // MARK: water

    private func drawWater(_ ctx: GraphicsContext, _ w: CGFloat, _ h: CGFloat, _ topY: CGFloat, _ t: Double, _ cat: SkyCat, _ tint: Color) {
        var path = Path()
        let amp: CGFloat = 4
        path.move(to: CGPoint(x: 0, y: topY))
        let steps = 48
        for i in 0...steps {
            let x = w * CGFloat(i)/CGFloat(steps)
            let y = topY + amp * sin(CGFloat(i)/CGFloat(steps) * 6 * .pi + CGFloat(t*1.4))
                        + amp*0.5 * sin(CGFloat(i)/CGFloat(steps) * 11 * .pi - CGFloat(t*2))
            path.addLine(to: CGPoint(x: x, y: y))
        }
        path.addLine(to: CGPoint(x: w, y: h)); path.addLine(to: CGPoint(x: 0, y: h)); path.closeSubpath()
        let deep = cat == .day ? Tide.seaLight : Tide.sea
        ctx.fill(path, with: .linearGradient(Gradient(colors: [deep.opacity(0.95), Tide.tealDeep]),
                                             startPoint: CGPoint(x: 0, y: topY), endPoint: CGPoint(x: 0, y: h)))
        // foam line
        var foam = Path()
        for i in 0...steps {
            let x = w * CGFloat(i)/CGFloat(steps)
            let y = topY + amp * sin(CGFloat(i)/CGFloat(steps) * 6 * .pi + CGFloat(t*1.4))
            if i == 0 { foam.move(to: CGPoint(x: x, y: y)) } else { foam.addLine(to: CGPoint(x: x, y: y)) }
        }
        ctx.stroke(foam, with: .color(Color.white.opacity(0.28)), lineWidth: 1.5)
    }

    private func drawGlint(_ ctx: GraphicsContext, _ w: CGFloat, _ h: CGFloat, _ horizonY: CGFloat, _ topY: CGFloat,
                           _ now: Date, _ sun: SolarMath.SunTimes, _ cat: SkyCat, _ t: Double) {
        // reuse the body x by recomputing frac quickly
        var frac = 0.5
        let daytime = cat != .night
        if let sr = sun.sunrise, let ss = sun.sunset, daytime {
            let span = ss.timeIntervalSince(sr); if span > 0 { frac = now.timeIntervalSince(sr)/span }
        } else {
            let cal = Calendar.current
            let hr = Double(cal.component(.hour, from: now)) + Double(cal.component(.minute, from: now))/60
            frac = hr < 12 ? (hr+4)/12 : (hr-12)/12
        }
        frac = max(0.05, min(0.95, frac))
        let gx = w * CGFloat(frac)
        let color = daytime ? Color(hex: 0xFFE9A8) : Tide.moon
        var y = topY + 6
        var i = 0
        while y < h - 6 {
            let ww = CGFloat(6 + 26 * (1 - (y-topY)/(h-topY))) + CGFloat(3*sin(t*3 + Double(i)))
            ctx.fill(Path(ellipseIn: CGRect(x: gx - ww/2, y: y, width: ww, height: 2.5)),
                     with: .color(color.opacity(0.14 * (1 - (y-topY)/(h-topY)))))
            y += 10; i += 1
        }
    }

    // MARK: foreground

    private func drawForeground(_ ctx: GraphicsContext, _ w: CGFloat, _ h: CGFloat, _ seed: UInt64) {
        // beach slope from bottom-right
        var beach = Path()
        beach.move(to: CGPoint(x: w, y: h*0.72))
        beach.addQuadCurve(to: CGPoint(x: w*0.2, y: h), control: CGPoint(x: w*0.55, y: h*0.86))
        beach.addLine(to: CGPoint(x: w, y: h)); beach.closeSubpath()
        ctx.fill(beach, with: .color(Tide.card.opacity(0.9)))
        // a few rocks
        var r = RNGx(seed &+ 11)
        for _ in 0..<3 {
            let x = w * CGFloat(0.3 + r.f()*0.6)
            let y = h * CGFloat(0.7 + r.f()*0.12)
            let rw = CGFloat(18 + r.f()*26)
            ctx.fill(Path(ellipseIn: CGRect(x: x-rw, y: y-rw*0.5, width: rw*2, height: rw)),
                     with: .color(Color(hex: 0x0C2032)))
        }
    }

    private func drawBirds(_ ctx: GraphicsContext, _ w: CGFloat, _ horizonY: CGFloat, _ t: Double, _ seed: UInt64) {
        var r = RNGx(seed &+ 21)
        for _ in 0..<3 {
            let baseY = CGFloat(0.15 + r.f()*0.25) * horizonY
            let speed = 8 + r.f()*8
            let phase = r.f()*100
            let x = CGFloat((t*speed + phase).truncatingRemainder(dividingBy: Double(w+80))) - 40
            let flap = sin(t*6 + phase) * 4
            var p = Path()
            p.move(to: CGPoint(x: x-6, y: baseY + CGFloat(flap)))
            p.addLine(to: CGPoint(x: x, y: baseY))
            p.addLine(to: CGPoint(x: x+6, y: baseY + CGFloat(flap)))
            ctx.stroke(p, with: .color(Color.black.opacity(0.35)), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
        }
    }

    private func drawBoat(_ ctx: GraphicsContext, _ w: CGFloat, _ horizonY: CGFloat, _ topY: CGFloat, _ t: Double, _ seed: UInt64) {
        let x = CGFloat((t*6).truncatingRemainder(dividingBy: Double(w+120))) - 60
        let y = (horizonY + topY)/2 - 4
        var hull = Path()
        hull.move(to: CGPoint(x: x-10, y: y)); hull.addLine(to: CGPoint(x: x+10, y: y))
        hull.addLine(to: CGPoint(x: x+6, y: y+5)); hull.addLine(to: CGPoint(x: x-6, y: y+5)); hull.closeSubpath()
        ctx.fill(hull, with: .color(Color.black.opacity(0.4)))
        var sail = Path()
        sail.move(to: CGPoint(x: x, y: y)); sail.addLine(to: CGPoint(x: x, y: y-12)); sail.addLine(to: CGPoint(x: x+7, y: y)); sail.closeSubpath()
        ctx.fill(sail, with: .color(Color.white.opacity(0.55)))
    }

    private func drawShootingStar(_ ctx: GraphicsContext, _ w: CGFloat, _ horizonY: CGFloat, _ t: Double, _ seed: UInt64) {
        let period = 9.0
        let phase = abs(t).truncatingRemainder(dividingBy: period)
        guard phase < 1.0 else { return }
        var r = RNGx(seed &+ UInt64(max(0, abs(t) / period)))
        let startX = CGFloat(0.2 + r.f()*0.5) * w
        let startY = CGFloat(0.1 + r.f()*0.3) * horizonY
        let p = CGFloat(phase)
        let x = startX + p*90, y = startY + p*50
        var tail = Path(); tail.move(to: CGPoint(x: x, y: y)); tail.addLine(to: CGPoint(x: x-24, y: y-13))
        ctx.stroke(tail, with: .color(Color.white.opacity(0.8 * (1 - Double(p)))), style: StrokeStyle(lineWidth: 2, lineCap: .round))
    }
}

// small deterministic RNG for the scene
struct RNGx {
    var s: UInt64
    init(_ seed: UInt64) { s = seed &* 2685821657736338717 &+ 1 }
    mutating func next() -> UInt64 { s ^= s >> 12; s ^= s << 25; s ^= s >> 27; return s &* 2685821657736338717 }
    mutating func f() -> Double { Double(next() >> 11) / Double(1 << 53) }
}
