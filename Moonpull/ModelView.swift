import SwiftUI
import Combine

struct ModelView: View {
    @EnvironmentObject var store: TideStore

    @State private var moonAngle: Double = -0.5
    @State private var sunAngle: Double = -0.5 + .pi   // start near full moon (opposite)
    @State private var observerAngle: Double = 0
    @State private var playing = true
    @State private var moonTravel: Double = 0
    @State private var lastMoon: Double = -0.5
    @State private var lastHighState: Bool = false

    private let ticker = Timer.publish(every: 0.03, on: .main, in: .common).autoconnect()
    private let sunFactor = 0.46

    var body: some View {
        ScrollView {
            ContentColumn {
            VStack(alignment: .leading, spacing: 16) {
                header

                TideCard(padding: 12) {
                    VStack(spacing: 10) {
                        machine
                            .aspectRatio(1, contentMode: .fit)
                        Text("Drag the Moon on its inner ring, and the Sun on the outer ring.")
                            .font(Tide.rounded(12))
                            .foregroundColor(Tide.textFaint)
                            .multilineTextAlignment(.center)
                    }
                }

                phaseReadout

                dayControls

                shorePanel

                observerCurve

                explainer

                Spacer(minLength: 8)
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
            .padding(.bottom, 24)
            }
        }
        .background(TideBackground())
        .navigationBarHidden(true)
        .onAppear { store.noteModelOpened() }
        .onReceive(ticker) { _ in
            guard playing else { return }
            observerAngle += 0.012
            if observerAngle > 2 * .pi { observerAngle -= 2 * .pi }
            checkTideCrossing()
        }
    }

    // MARK: header

    private var header: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("Tide Machine")
                .font(Tide.serif(28, .bold)).foregroundColor(Tide.foam)
            Text("Move the Moon and Sun. Watch the ocean answer.")
                .font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: the interactive machine

    private var machine: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            Canvas { ctx, size in
                let c = CGPoint(x: size.width/2, y: size.height/2)
                let baseR = side * 0.16
                let bulge = side * 0.055
                let rMoon = side * 0.30
                let rSun  = side * 0.44

                // faint orbit rings
                stroke(ctx, ring(c, rMoon), Tide.line.opacity(0.6), 1)
                stroke(ctx, ring(c, rSun), Tide.line.opacity(0.4), 1)

                // ocean bulge shape
                var ocean = Path()
                let steps = 90
                for i in 0...steps {
                    let a = Double(i)/Double(steps) * 2 * .pi
                    let r = baseR + bulge * tideTerm(a)
                    let p = CGPoint(x: c.x + CGFloat(cos(a) * r), y: c.y + CGFloat(sin(a) * r))
                    if i == 0 { ocean.move(to: p) } else { ocean.addLine(to: p) }
                }
                ocean.closeSubpath()
                ctx.fill(ocean, with: .radialGradient(
                    Gradient(colors: [Tide.seaLight.opacity(0.85), Tide.sea.opacity(0.5)]),
                    center: c, startRadius: baseR*0.4, endRadius: baseR + bulge*2))
                ctx.stroke(ocean, with: .color(Tide.teal.opacity(0.7)), lineWidth: 1.4)

                // crest spray at the two bulge tips
                drawSpray(ctx, c, baseR, bulge)

                // solid earth
                let earth = ring(c, baseR)
                ctx.fill(earth, with: .radialGradient(
                    Gradient(colors: [Tide.sea, Tide.nightDeep]),
                    center: CGPoint(x: c.x - baseR*0.3, y: c.y - baseR*0.3),
                    startRadius: 2, endRadius: baseR*1.6))
                // stylised continents, slowly turning with the day
                drawContinents(ctx, c, baseR, spin: observerAngle * 0.3)
                ctx.stroke(earth, with: .color(Tide.tealDeep.opacity(0.5)), lineWidth: 1)

                // observer dot on the surface
                let obs = CGPoint(x: c.x + CGFloat(cos(observerAngle))*baseR,
                                  y: c.y + CGFloat(sin(observerAngle))*baseR)
                let od = side*0.026
                ctx.fill(Path(ellipseIn: CGRect(x: obs.x-od, y: obs.y-od, width: od*2, height: od*2)),
                         with: .color(Tide.gold))
                // a little ray from center through observer to show its water column
                let outR = baseR + bulge * tideTerm(observerAngle)
                let outP = CGPoint(x: c.x + CGFloat(cos(observerAngle))*outR,
                                   y: c.y + CGFloat(sin(observerAngle))*outR)
                var ray = Path(); ray.move(to: obs); ray.addLine(to: outP)
                ctx.stroke(ray, with: .color(Tide.gold.opacity(0.8)),
                           style: StrokeStyle(lineWidth: 2, dash: [3,3]))

                // Moon
                let mp = CGPoint(x: c.x + CGFloat(cos(moonAngle))*rMoon,
                                 y: c.y + CGFloat(sin(moonAngle))*rMoon)
                drawBody(ctx, mp, side*0.05, Tide.moon, glow: Tide.moon.opacity(0.35))
                // pull line moon->earth
                dashLine(ctx, mp, c, Tide.moon.opacity(0.25))

                // Sun
                let sp = CGPoint(x: c.x + CGFloat(cos(sunAngle))*rSun,
                                 y: c.y + CGFloat(sin(sunAngle))*rSun)
                drawSun(ctx, sp, side*0.055)
                dashLine(ctx, sp, c, Tide.sun.opacity(0.22))
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let c = CGPoint(x: side/2, y: side/2)
                        let dx = value.location.x - c.x
                        let dy = value.location.y - c.y
                        let dist = sqrt(dx*dx + dy*dy)
                        let ang = atan2(dy, dx)
                        let rMoon = side * 0.30
                        let rSun  = side * 0.44
                        // choose body by nearest ring
                        if abs(dist - rSun) < abs(dist - rMoon) {
                            sunAngle = ang
                        } else {
                            let prev = moonAngle
                            moonAngle = ang
                            moonTravel += angularDelta(prev, ang)
                            if moonTravel >= 2 * .pi { store.noteMoonCircled() }
                        }
                        classifyTide()
                        Haptics.tap(store.hapticsOn, style: .light)
                    }
            )
        }
    }

    // MARK: phase / spring-neap readout

    private var phaseReadout: some View {
        let delta = normalize(moonAngle - sunAngle)
        let reinforce = cos(2 * delta)           // 1 spring, -1 neap
        let amp = sqrt(1 + sunFactor*sunFactor + 2*sunFactor*reinforce)
        let range = amp / (1 + sunFactor)        // 0..1 relative to max spring
        let kind = tideKind(reinforce)
        return TideCard {
            HStack(spacing: 14) {
                phaseDial(delta: delta)
                    .frame(width: 66, height: 66)
                VStack(alignment: .leading, spacing: 4) {
                    Text(moonPhaseLabel(delta))
                        .font(Tide.rounded(17, .bold)).foregroundColor(Tide.foam)
                    Text(kind.0)
                        .font(Tide.rounded(14, .semibold)).foregroundColor(kind.1)
                    Text(kind.2)
                        .font(Tide.rounded(12)).foregroundColor(Tide.textSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                VStack(spacing: 2) {
                    Text("\(Int(range*100))%")
                        .font(Tide.mono(20, .bold)).foregroundColor(Tide.teal)
                    Text("of max range").font(Tide.rounded(10)).foregroundColor(Tide.textFaint)
                }
            }
        }
    }

    private func phaseDial(delta: Double) -> some View {
        Canvas { ctx, size in
            let c = CGPoint(x: size.width/2, y: size.height/2)
            let r = size.width*0.44
            ctx.stroke(Path(ellipseIn: CGRect(x: c.x-r, y: c.y-r, width: r*2, height: r*2)),
                       with: .color(Tide.line), lineWidth: 2)
            // earth center
            ctx.fill(Path(ellipseIn: CGRect(x: c.x-5, y: c.y-5, width: 10, height: 10)), with: .color(Tide.sea))
            // moon & sun little markers
            let mp = CGPoint(x: c.x + CGFloat(cos(moonAngle))*r, y: c.y + CGFloat(sin(moonAngle))*r)
            let sp = CGPoint(x: c.x + CGFloat(cos(sunAngle))*r, y: c.y + CGFloat(sin(sunAngle))*r)
            ctx.fill(Path(ellipseIn: CGRect(x: mp.x-5, y: mp.y-5, width: 10, height: 10)), with: .color(Tide.moon))
            ctx.fill(Path(ellipseIn: CGRect(x: sp.x-6, y: sp.y-6, width: 12, height: 12)), with: .color(Tide.sun))
        }
    }

    // MARK: the day controls

    private var dayControls: some View {
        TideCard {
            VStack(spacing: 12) {
                HStack {
                    Text("Earth's spin — the day")
                        .font(Tide.rounded(14, .semibold)).foregroundColor(Tide.foam)
                    Spacer()
                    Button(action: { playing.toggle(); Haptics.tap(store.hapticsOn) }) {
                        HStack(spacing: 6) {
                            if playing { PauseGlyph(size: 12, color: .white) }
                            else { PlayGlyph(size: 12, color: .white) }
                            Text(playing ? "Pause" : "Play")
                                .font(Tide.rounded(13, .semibold)).foregroundColor(.white)
                        }
                        .padding(.horizontal, 14).padding(.vertical, 7)
                        .background(Capsule().fill(Tide.primary))
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                // scrub
                TideSlider(value: Binding(
                    get: { observerAngle / (2 * .pi) },
                    set: { observerAngle = $0 * 2 * .pi; checkTideCrossing() }),
                    tint: Tide.gold)
                Text("As Earth turns, your gold observer passes through both ocean bulges — two high tides a day.")
                    .font(Tide.rounded(12)).foregroundColor(Tide.textFaint)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: shore flood/drain panel

    private var shorePanel: some View {
        let n = normalizedHeight(observerAngle)   // -1..1
        let level = 0.5 + 0.42 * n
        return TideCard(padding: 0) {
            ZStack(alignment: .bottom) {
                ZStack(alignment: .bottom) {
                    // sky
                    LinearGradient(colors: [Tide.night, Tide.sea.opacity(0.4)],
                                   startPoint: .top, endPoint: .bottom)
                    // water
                    WaterFill(level: level)
                        .fill(LinearGradient(colors: [Tide.seaLight.opacity(0.9), Tide.tealDeep],
                                             startPoint: .top, endPoint: .bottom))
                        .animation(.easeInOut(duration: 0.2), value: level)
                    // beach slope silhouette
                    BeachShape()
                        .fill(Tide.card.opacity(0.9))
                }
                .frame(height: 150)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                HStack {
                    Text(tideStateWord(observerAngle))
                        .font(Tide.rounded(13, .bold)).foregroundColor(Tide.foam)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(Capsule().fill(Tide.night.opacity(0.6)))
                    Spacer()
                    Text(String(format: "water %+.0f%%", n*100))
                        .font(Tide.mono(12, .semibold)).foregroundColor(Tide.gold)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(Capsule().fill(Tide.night.opacity(0.6)))
                }
                .padding(12)
            }
        }
    }

    // MARK: observer curve (tide over a day)

    private var observerCurve: some View {
        TideCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Your observer's tide over one day")
                    .font(Tide.rounded(14, .semibold)).foregroundColor(Tide.foam)
                Canvas { ctx, size in
                    let w = size.width, h = size.height
                    // zero line
                    var zero = Path(); zero.move(to: CGPoint(x: 0, y: h/2)); zero.addLine(to: CGPoint(x: w, y: h/2))
                    ctx.stroke(zero, with: .color(Tide.line), lineWidth: 1)
                    // curve of height vs day fraction
                    var path = Path()
                    let steps = 120
                    for i in 0...steps {
                        let frac = Double(i)/Double(steps)
                        let theta = frac * 2 * .pi
                        let n = normalizedHeight(theta)
                        let x = w * CGFloat(frac)
                        let y = h/2 - CGFloat(n) * h * 0.42
                        if i == 0 { path.move(to: CGPoint(x: x, y: y)) } else { path.addLine(to: CGPoint(x: x, y: y)) }
                    }
                    ctx.stroke(path, with: .color(Tide.teal), style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))
                    // marker at current observer
                    let frac = observerAngle / (2 * .pi)
                    let n = normalizedHeight(observerAngle)
                    let mx = w * CGFloat(frac)
                    let my = h/2 - CGFloat(n) * h * 0.42
                    ctx.fill(Path(ellipseIn: CGRect(x: mx-4, y: my-4, width: 8, height: 8)), with: .color(Tide.gold))
                    var v = Path(); v.move(to: CGPoint(x: mx, y: 0)); v.addLine(to: CGPoint(x: mx, y: h))
                    ctx.stroke(v, with: .color(Tide.gold.opacity(0.3)), lineWidth: 1)
                }
                .frame(height: 90)
                HStack {
                    Text("high").font(Tide.rounded(10)).foregroundColor(Tide.textFaint)
                    Spacer(); Text("low").font(Tide.rounded(10)).foregroundColor(Tide.textFaint)
                    Spacer(); Text("high").font(Tide.rounded(10)).foregroundColor(Tide.textFaint)
                }
            }
        }
    }

    private var explainer: some View {
        let delta = normalize(moonAngle - sunAngle)
        let reinforce = cos(2*delta)
        return TideCard(fill: Tide.cardSoft) {
            HStack(alignment: .top, spacing: 10) {
                InfoGlyph(size: 20, color: Tide.teal).padding(.top, 2)
                Text(explainText(reinforce))
                    .font(Tide.rounded(13)).foregroundColor(Tide.textSoft)
                    .lineSpacing(3).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: tide math helpers

    private func tideTerm(_ a: Double) -> Double {
        cos(2*(a - moonAngle)) + sunFactor * cos(2*(a - sunAngle))
    }
    private func normalizedHeight(_ theta: Double) -> Double {
        tideTerm(theta) / (1 + sunFactor)   // -1..1
    }
    private func tideStateWord(_ theta: Double) -> String {
        let n = normalizedHeight(theta)
        let slope = normalizedHeight(theta + 0.03) - n
        if n > 0.75 { return "High Tide" }
        if n < -0.75 { return "Low Tide" }
        return slope > 0 ? "Flooding — water rising" : "Ebbing — water falling"
    }
    private func checkTideCrossing() {
        let n = normalizedHeight(observerAngle)
        let high = n > 0.9
        if high != lastHighState && high {
            Haptics.tap(store.hapticsOn, style: .medium)
        }
        lastHighState = high
    }
    private func classifyTide() {
        let delta = normalize(moonAngle - sunAngle)
        let reinforce = cos(2*delta)
        if reinforce > 0.7 { store.noteSpring() }
        if reinforce < -0.7 { store.noteNeap() }
    }
    private func tideKind(_ reinforce: Double) -> (String, Color, String) {
        if reinforce > 0.6 { return ("Spring tide", Tide.gold, "Sun and Moon pull together — the largest range.") }
        if reinforce < -0.6 { return ("Neap tide", Tide.teal, "Sun and Moon pull crosswise — the gentlest range.") }
        return ("Between spring & neap", Tide.textSoft, "The Sun is partly reinforcing the Moon's tide.")
    }
    private func moonPhaseLabel(_ delta: Double) -> String {
        let d = abs(delta)
        if d < 0.35 { return "New Moon" }
        if d > .pi - 0.35 { return "Full Moon" }
        if abs(d - .pi/2) < 0.4 { return "Quarter Moon" }
        return d < .pi/2 ? "Crescent Moon" : "Gibbous Moon"
    }
    private func explainText(_ reinforce: Double) -> String {
        if reinforce > 0.6 {
            return "Right now the Sun and Moon are lined up, so their tidal pulls add together. Coasts see their highest highs and lowest lows — a spring tide. This happens at new and full moon."
        } else if reinforce < -0.6 {
            return "The Sun now sits at right angles to the Moon, so it cancels part of the Moon's pull. The tide is gentle — a neap tide — as it is at the quarter moons."
        }
        return "Slide the Sun toward the Moon (or opposite it) to build a spring tide, or set it a quarter-turn away for a neap. The ocean's two bulges always point along the combined pull."
    }

    // MARK: geometry drawing helpers

    private func ring(_ c: CGPoint, _ r: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: c.x-r, y: c.y-r, width: r*2, height: r*2))
    }
    private func stroke(_ ctx: GraphicsContext, _ p: Path, _ color: Color, _ w: CGFloat) {
        ctx.stroke(p, with: .color(color), lineWidth: w)
    }
    private func dashLine(_ ctx: GraphicsContext, _ a: CGPoint, _ b: CGPoint, _ color: Color) {
        var p = Path(); p.move(to: a); p.addLine(to: b)
        ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: 1.5, dash: [4,4]))
    }
    private func drawBody(_ ctx: GraphicsContext, _ p: CGPoint, _ r: CGFloat, _ color: Color, glow: Color) {
        ctx.fill(Path(ellipseIn: CGRect(x: p.x-r*1.7, y: p.y-r*1.7, width: r*3.4, height: r*3.4)), with: .color(glow))
        ctx.fill(Path(ellipseIn: CGRect(x: p.x-r, y: p.y-r, width: r*2, height: r*2)), with: .color(color))
    }
    private func drawContinents(_ ctx: GraphicsContext, _ c: CGPoint, _ baseR: CGFloat, spin: Double) {
        var g = ctx
        g.clip(to: Path(ellipseIn: CGRect(x: c.x-baseR, y: c.y-baseR, width: baseR*2, height: baseR*2)))
        let land = Color(hex: 0x2F6B52)
        let blobs: [(Double, Double, Double)] = [(0.4, 0.5, 0.34), (2.2, 0.62, 0.26), (3.7, 0.4, 0.32), (5.0, 0.58, 0.22), (1.3, 0.2, 0.24)]
        for b in blobs {
            let a = b.0 + spin
            let cx = c.x + CGFloat(cos(a) * Double(baseR) * b.1)
            let cy = c.y + CGFloat(sin(a) * Double(baseR) * b.1)
            let rr = baseR * CGFloat(b.2)
            g.fill(Path(ellipseIn: CGRect(x: cx-rr, y: cy-rr*0.85, width: rr*2, height: rr*1.7)),
                   with: .color(land.opacity(0.62)))
        }
    }

    private func drawSpray(_ ctx: GraphicsContext, _ c: CGPoint, _ baseR: CGFloat, _ bulge: CGFloat) {
        for base in [moonAngle, moonAngle + .pi] {
            let r = baseR + bulge * tideTerm(base)
            for i in 0..<6 {
                let a = base + Double(i - 3) * 0.05
                let rr = r + CGFloat(i % 3) * 3 + 2
                let p = CGPoint(x: c.x + CGFloat(cos(a))*rr, y: c.y + CGFloat(sin(a))*rr)
                let s = CGFloat(1.5 + Double(i % 3))
                ctx.fill(Path(ellipseIn: CGRect(x: p.x-s/2, y: p.y-s/2, width: s, height: s)),
                         with: .color(Tide.teal.opacity(0.55)))
            }
        }
    }

    private func drawSun(_ ctx: GraphicsContext, _ p: CGPoint, _ r: CGFloat) {
        ctx.fill(Path(ellipseIn: CGRect(x: p.x-r*1.8, y: p.y-r*1.8, width: r*3.6, height: r*3.6)),
                 with: .color(Tide.sun.opacity(0.3)))
        for i in 0..<10 {
            let a = Double(i)/10 * 2 * .pi
            var ray = Path()
            ray.move(to: CGPoint(x: p.x + CGFloat(cos(a))*r*1.3, y: p.y + CGFloat(sin(a))*r*1.3))
            ray.addLine(to: CGPoint(x: p.x + CGFloat(cos(a))*r*1.9, y: p.y + CGFloat(sin(a))*r*1.9))
            ctx.stroke(ray, with: .color(Tide.sun), lineWidth: 2)
        }
        ctx.fill(Path(ellipseIn: CGRect(x: p.x-r, y: p.y-r, width: r*2, height: r*2)), with: .color(Tide.sun))
    }

    private func normalize(_ a: Double) -> Double {
        var x = a.truncatingRemainder(dividingBy: 2 * .pi)
        if x > .pi { x -= 2 * .pi }
        if x < -.pi { x += 2 * .pi }
        return x
    }
    private func angularDelta(_ a: Double, _ b: Double) -> Double { abs(normalize(b - a)) }
}

// MARK: - small shapes used by the model

struct WaterFill: Shape {
    var level: Double   // 0 bottom .. 1 top
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let y = rect.height * (1 - CGFloat(level))
        p.move(to: CGPoint(x: 0, y: y))
        // gentle wave top
        let steps = 30
        for i in 0...steps {
            let x = rect.width * CGFloat(i)/CGFloat(steps)
            let yy = y + 3 * sin(CGFloat(i)/CGFloat(steps) * 4 * .pi)
            p.addLine(to: CGPoint(x: x, y: yy))
        }
        p.addLine(to: CGPoint(x: rect.width, y: rect.height))
        p.addLine(to: CGPoint(x: 0, y: rect.height))
        p.closeSubpath()
        return p
    }
    var animatableData: Double { get { level } set { level = newValue } }
}

struct BeachShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.width*0.62, y: rect.height))
        p.addLine(to: CGPoint(x: rect.width, y: rect.height*0.5))
        p.addLine(to: CGPoint(x: rect.width, y: rect.height))
        p.closeSubpath()
        return p
    }
}

struct PlayGlyph: View {
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            var p = Path()
            p.move(to: CGPoint(x: s.width*0.28, y: s.height*0.2))
            p.addLine(to: CGPoint(x: s.width*0.8, y: s.height*0.5))
            p.addLine(to: CGPoint(x: s.width*0.28, y: s.height*0.8))
            p.closeSubpath()
            ctx.fill(p, with: .color(color))
        }.frame(width: size, height: size)
    }
}
struct PauseGlyph: View {
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            ctx.fill(Path(CGRect(x: s.width*0.28, y: s.height*0.2, width: s.width*0.16, height: s.height*0.6)), with: .color(color))
            ctx.fill(Path(CGRect(x: s.width*0.56, y: s.height*0.2, width: s.width*0.16, height: s.height*0.6)), with: .color(color))
        }.frame(width: size, height: size)
    }
}

// A simple custom slider so the app doesn't depend on system tint.
struct TideSlider: View {
    @Binding var value: Double   // 0..1
    var tint: Color = Tide.primary
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .leading) {
                Capsule().fill(Tide.line).frame(height: 6)
                Capsule().fill(tint).frame(width: max(0, min(w, w * CGFloat(value))), height: 6)
                Circle().fill(.white)
                    .frame(width: 20, height: 20)
                    .shadow(color: .black.opacity(0.3), radius: 2, y: 1)
                    .offset(x: max(0, min(w-20, w * CGFloat(value) - 10)))
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { v in
                value = max(0, min(1, Double(v.location.x / w)))
            })
        }
        .frame(height: 24)
    }
}
