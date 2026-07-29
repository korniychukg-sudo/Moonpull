import SwiftUI

// All custom Shape-based icons — no SF Symbols, no emoji anywhere in the UI.

// MARK: Tab icons

struct ModelIcon: View {   // Earth with a moon orbiting — the tide machine
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            let c = CGPoint(x: s.width/2, y: s.height/2)
            let r = s.width * 0.30
            var globe = Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r*2, height: r*2))
            ctx.stroke(globe, with: .color(color), lineWidth: s.width*0.075)
            // stretched ocean bulge hint
            let er = r * 1.18
            let eh = r * 0.82
            globe = Path(ellipseIn: CGRect(x: c.x - er, y: c.y - eh, width: er*2, height: eh*2))
            ctx.stroke(globe, with: .color(color.opacity(0.55)), lineWidth: s.width*0.045)
            // orbiting moon
            let m = CGPoint(x: c.x + r*1.55, y: c.y - r*0.55)
            let mr = s.width*0.10
            ctx.fill(Path(ellipseIn: CGRect(x: m.x-mr, y: m.y-mr, width: mr*2, height: mr*2)), with: .color(color))
        }
        .frame(width: size, height: size)
    }
}

struct WavesIcon: View {   // coasts / tide clock
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            for row in 0..<3 {
                var p = Path()
                let y = s.height * (0.32 + CGFloat(row) * 0.22)
                let a = s.height * 0.07
                let steps = 40
                for i in 0...steps {
                    let x = s.width * CGFloat(i)/CGFloat(steps)
                    let yy = y + a * sin(CGFloat(i)/CGFloat(steps) * 2 * .pi * 2)
                    if i == 0 { p.move(to: CGPoint(x: x, y: yy)) } else { p.addLine(to: CGPoint(x: x, y: yy)) }
                }
                ctx.stroke(p, with: .color(color.opacity(row == 0 ? 1 : 0.7 - Double(row)*0.15)),
                           style: StrokeStyle(lineWidth: s.width*0.07, lineCap: .round))
            }
        }
        .frame(width: size, height: size)
    }
}

struct BookIcon: View {   // learn
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            let w = s.width, h = s.height
            var p = Path()
            p.move(to: CGPoint(x: w*0.5, y: h*0.24))
            p.addQuadCurve(to: CGPoint(x: w*0.16, y: h*0.28), control: CGPoint(x: w*0.32, y: h*0.18))
            p.addLine(to: CGPoint(x: w*0.16, y: h*0.76))
            p.addQuadCurve(to: CGPoint(x: w*0.5, y: h*0.72), control: CGPoint(x: w*0.32, y: h*0.66))
            ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: w*0.07, lineJoin: .round))
            var q = Path()
            q.move(to: CGPoint(x: w*0.5, y: h*0.24))
            q.addQuadCurve(to: CGPoint(x: w*0.84, y: h*0.28), control: CGPoint(x: w*0.68, y: h*0.18))
            q.addLine(to: CGPoint(x: w*0.84, y: h*0.76))
            q.addQuadCurve(to: CGPoint(x: w*0.5, y: h*0.72), control: CGPoint(x: w*0.68, y: h*0.66))
            ctx.stroke(q, with: .color(color), style: StrokeStyle(lineWidth: w*0.07, lineJoin: .round))
            var spine = Path()
            spine.move(to: CGPoint(x: w*0.5, y: h*0.24))
            spine.addLine(to: CGPoint(x: w*0.5, y: h*0.72))
            ctx.stroke(spine, with: .color(color.opacity(0.6)), lineWidth: w*0.05)
        }
        .frame(width: size, height: size)
    }
}

struct QuizIcon: View {   // quiz — a spark/star question
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            let c = CGPoint(x: s.width/2, y: s.height*0.44)
            let r = s.width*0.26
            let ring = Path(ellipseIn: CGRect(x: c.x-r, y: c.y-r, width: r*2, height: r*2))
            ctx.stroke(ring, with: .color(color), lineWidth: s.width*0.07)
            // question mark stroke
            var q = Path()
            q.move(to: CGPoint(x: c.x - r*0.42, y: c.y - r*0.28))
            q.addQuadCurve(to: CGPoint(x: c.x + r*0.35, y: c.y - r*0.30),
                           control: CGPoint(x: c.x, y: c.y - r*0.95))
            q.addQuadCurve(to: CGPoint(x: c.x, y: c.y + r*0.18),
                           control: CGPoint(x: c.x + r*0.55, y: c.y + r*0.05))
            ctx.stroke(q, with: .color(color), style: StrokeStyle(lineWidth: s.width*0.06, lineCap: .round))
            let dr = s.width*0.045
            ctx.fill(Path(ellipseIn: CGRect(x: c.x-dr, y: c.y+r*0.42, width: dr*2, height: dr*2)), with: .color(color))
        }
        .frame(width: size, height: size)
    }
}

struct MoreDotsIcon: View {
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            let r = s.width*0.08
            for i in 0..<3 {
                let x = s.width * (0.28 + CGFloat(i)*0.22)
                ctx.fill(Path(ellipseIn: CGRect(x: x-r, y: s.height/2-r, width: r*2, height: r*2)), with: .color(color))
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: Small glyphs

struct MoonGlyph: View {
    var size: CGFloat; var color: Color = Tide.moon
    var body: some View {
        Canvas { ctx, s in
            let full = Path(ellipseIn: CGRect(x: s.width*0.1, y: s.height*0.1, width: s.width*0.8, height: s.height*0.8))
            ctx.fill(full, with: .color(color))
            let cut = Path(ellipseIn: CGRect(x: s.width*0.34, y: s.height*0.02, width: s.width*0.8, height: s.height*0.8))
            ctx.blendMode = .destinationOut
            ctx.fill(cut, with: .color(.black))
        }
        .frame(width: size, height: size)
    }
}

struct SunGlyph: View {
    var size: CGFloat; var color: Color = Tide.sun
    var body: some View {
        Canvas { ctx, s in
            let c = CGPoint(x: s.width/2, y: s.height/2)
            let r = s.width*0.24
            ctx.fill(Path(ellipseIn: CGRect(x: c.x-r, y: c.y-r, width: r*2, height: r*2)), with: .color(color))
            for i in 0..<8 {
                let a = Double(i)/8 * 2 * .pi
                var p = Path()
                p.move(to: CGPoint(x: c.x + CGFloat(cos(a))*r*1.5, y: c.y + CGFloat(sin(a))*r*1.5))
                p.addLine(to: CGPoint(x: c.x + CGFloat(cos(a))*r*2.1, y: c.y + CGFloat(sin(a))*r*2.1))
                ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: s.width*0.06, lineCap: .round))
            }
        }
        .frame(width: size, height: size)
    }
}

struct StarGlyph: View {
    var size: CGFloat; var color: Color; var filled: Bool = true
    var body: some View {
        Canvas { ctx, s in
            let p = starPath(rect: CGRect(origin: .zero, size: s), points: 5)
            if filled { ctx.fill(p, with: .color(color)) }
            else { ctx.stroke(p, with: .color(color), lineWidth: s.width*0.08) }
        }
        .frame(width: size, height: size)
    }
    private func starPath(rect: CGRect, points: Int) -> Path {
        var p = Path()
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let ro = rect.width*0.46, ri = rect.width*0.20
        for i in 0..<(points*2) {
            let a = Double(i) * .pi / Double(points) - .pi/2
            let r = i % 2 == 0 ? ro : ri
            let pt = CGPoint(x: c.x + CGFloat(cos(a))*r, y: c.y + CGFloat(sin(a))*r)
            if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
        }
        p.closeSubpath()
        return p
    }
}

struct HeartGlyph: View {
    var size: CGFloat; var color: Color; var filled: Bool = true
    var body: some View {
        Canvas { ctx, s in
            let w = s.width, h = s.height
            var p = Path()
            p.move(to: CGPoint(x: w*0.5, y: h*0.82))
            p.addCurve(to: CGPoint(x: w*0.08, y: h*0.34),
                       control1: CGPoint(x: w*0.22, y: h*0.66), control2: CGPoint(x: w*0.08, y: h*0.5))
            p.addArc(center: CGPoint(x: w*0.29, y: h*0.30), radius: w*0.21,
                     startAngle: .degrees(160), endAngle: .degrees(-20), clockwise: false)
            p.addArc(center: CGPoint(x: w*0.71, y: h*0.30), radius: w*0.21,
                     startAngle: .degrees(200), endAngle: .degrees(20), clockwise: false)
            p.addCurve(to: CGPoint(x: w*0.5, y: h*0.82),
                       control1: CGPoint(x: w*0.92, y: h*0.5), control2: CGPoint(x: w*0.78, y: h*0.66))
            p.closeSubpath()
            if filled { ctx.fill(p, with: .color(color)) }
            else { ctx.stroke(p, with: .color(color), lineWidth: w*0.08) }
        }
        .frame(width: size, height: size)
    }
}

struct InfoGlyph: View {
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            let r = s.width*0.42
            let c = CGPoint(x: s.width/2, y: s.height/2)
            ctx.stroke(Path(ellipseIn: CGRect(x: c.x-r, y: c.y-r, width: r*2, height: r*2)), with: .color(color), lineWidth: s.width*0.08)
            let dr = s.width*0.05
            ctx.fill(Path(ellipseIn: CGRect(x: c.x-dr, y: c.y-r*0.55-dr, width: dr*2, height: dr*2)), with: .color(color))
            var stem = Path()
            stem.move(to: CGPoint(x: c.x, y: c.y - r*0.12))
            stem.addLine(to: CGPoint(x: c.x, y: c.y + r*0.5))
            ctx.stroke(stem, with: .color(color), style: StrokeStyle(lineWidth: s.width*0.09, lineCap: .round))
        }
        .frame(width: size, height: size)
    }
}

struct ChevronGlyph: View {   // points right by default
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            var p = Path()
            p.move(to: CGPoint(x: s.width*0.38, y: s.height*0.26))
            p.addLine(to: CGPoint(x: s.width*0.64, y: s.height*0.5))
            p.addLine(to: CGPoint(x: s.width*0.38, y: s.height*0.74))
            ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: s.width*0.09, lineCap: .round, lineJoin: .round))
        }
        .frame(width: size, height: size)
    }
}

struct ArrowGlyph: View {   // up by default; rotate for down
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            var p = Path()
            p.move(to: CGPoint(x: s.width*0.5, y: s.height*0.2))
            p.addLine(to: CGPoint(x: s.width*0.5, y: s.height*0.8))
            p.move(to: CGPoint(x: s.width*0.26, y: s.height*0.44))
            p.addLine(to: CGPoint(x: s.width*0.5, y: s.height*0.2))
            p.addLine(to: CGPoint(x: s.width*0.74, y: s.height*0.44))
            ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: s.width*0.1, lineCap: .round, lineJoin: .round))
        }
        .frame(width: size, height: size)
    }
}

struct FlameGlyph: View {   // streak
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            let w = s.width, h = s.height
            var p = Path()
            p.move(to: CGPoint(x: w*0.5, y: h*0.12))
            p.addCurve(to: CGPoint(x: w*0.82, y: h*0.62),
                       control1: CGPoint(x: w*0.7, y: h*0.3), control2: CGPoint(x: w*0.82, y: h*0.44))
            p.addArc(center: CGPoint(x: w*0.5, y: h*0.62), radius: w*0.32,
                     startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false)
            p.addCurve(to: CGPoint(x: w*0.5, y: h*0.12),
                       control1: CGPoint(x: w*0.18, y: h*0.44), control2: CGPoint(x: w*0.3, y: h*0.3))
            p.closeSubpath()
            ctx.fill(p, with: .color(color))
            var inner = Path()
            inner.move(to: CGPoint(x: w*0.5, y: h*0.42))
            inner.addArc(center: CGPoint(x: w*0.5, y: h*0.68), radius: w*0.17,
                         startAngle: .degrees(-60), endAngle: .degrees(240), clockwise: false)
            inner.closeSubpath()
            ctx.fill(inner, with: .color(Tide.night.opacity(0.55)))
        }
        .frame(width: size, height: size)
    }
}

struct CompassGlyph: View {
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            let c = CGPoint(x: s.width/2, y: s.height/2)
            let r = s.width*0.42
            ctx.stroke(Path(ellipseIn: CGRect(x: c.x-r, y: c.y-r, width: r*2, height: r*2)), with: .color(color), lineWidth: s.width*0.07)
            var p = Path()
            p.move(to: CGPoint(x: c.x, y: c.y - r*0.62))
            p.addLine(to: CGPoint(x: c.x + r*0.34, y: c.y + r*0.5))
            p.addLine(to: CGPoint(x: c.x, y: c.y + r*0.2))
            p.addLine(to: CGPoint(x: c.x - r*0.34, y: c.y + r*0.5))
            p.closeSubpath()
            ctx.fill(p, with: .color(color))
        }
        .frame(width: size, height: size)
    }
}

struct CheckGlyph: View {
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            var p = Path()
            p.move(to: CGPoint(x: s.width*0.22, y: s.height*0.52))
            p.addLine(to: CGPoint(x: s.width*0.42, y: s.height*0.72))
            p.addLine(to: CGPoint(x: s.width*0.78, y: s.height*0.28))
            ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: s.width*0.12, lineCap: .round, lineJoin: .round))
        }
        .frame(width: size, height: size)
    }
}

struct CrossGlyph: View {
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            var p = Path()
            p.move(to: CGPoint(x: s.width*0.28, y: s.height*0.28))
            p.addLine(to: CGPoint(x: s.width*0.72, y: s.height*0.72))
            p.move(to: CGPoint(x: s.width*0.72, y: s.height*0.28))
            p.addLine(to: CGPoint(x: s.width*0.28, y: s.height*0.72))
            ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: s.width*0.11, lineCap: .round))
        }
        .frame(width: size, height: size)
    }
}

// Activity icon dispatched by window kind.
struct ActivityIcon: View {
    var kind: WindowKind; var size: CGFloat; var color: Color
    var body: some View {
        switch kind {
        case .tidepool: PoolGlyph(size: size, color: color)
        case .walk:     WalkGlyph(size: size, color: color)
        case .golden:   GoldenGlyph(size: size, color: color)
        case .surf:     BoardGlyph(size: size, color: color)
        case .fishing:  FishGlyph(size: size, color: color)
        }
    }
}

struct PoolGlyph: View {
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            // a little rock arch with a pool below
            var arc = Path()
            arc.addArc(center: CGPoint(x: s.width*0.5, y: s.height*0.62), radius: s.width*0.26,
                       startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
            ctx.stroke(arc, with: .color(color), style: StrokeStyle(lineWidth: s.width*0.08, lineCap: .round))
            for i in 0..<3 {
                let x = s.width*(0.34 + Double(i)*0.16)
                ctx.fill(Path(ellipseIn: CGRect(x: x-s.width*0.02, y: s.height*0.72, width: s.width*0.04, height: s.width*0.04)),
                         with: .color(color.opacity(0.7)))
            }
        }.frame(width: size, height: size)
    }
}

struct WalkGlyph: View {
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            for i in 0..<3 {
                let x = s.width*(0.26 + Double(i)*0.2)
                let y = s.height*(i % 2 == 0 ? 0.4 : 0.6)
                let r = s.width*0.06
                ctx.fill(Path(ellipseIn: CGRect(x: x-r, y: y-r*1.3, width: r*2, height: r*2.6)), with: .color(color.opacity(0.9 - Double(i)*0.2)))
            }
        }.frame(width: size, height: size)
    }
}

struct GoldenGlyph: View {   // sun over horizon
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            let c = CGPoint(x: s.width*0.5, y: s.height*0.6)
            ctx.fill(Path(ellipseIn: CGRect(x: c.x-s.width*0.18, y: c.y-s.width*0.18, width: s.width*0.36, height: s.width*0.36)), with: .color(color))
            var line = Path(); line.move(to: CGPoint(x: s.width*0.12, y: s.height*0.6)); line.addLine(to: CGPoint(x: s.width*0.88, y: s.height*0.6))
            ctx.stroke(line, with: .color(color), style: StrokeStyle(lineWidth: s.width*0.06, lineCap: .round))
            for i in 0..<5 {
                let a = Double(i)/4 * .pi + .pi
                var ray = Path()
                ray.move(to: CGPoint(x: c.x + CGFloat(cos(a))*s.width*0.24, y: c.y + CGFloat(sin(a))*s.width*0.24))
                ray.addLine(to: CGPoint(x: c.x + CGFloat(cos(a))*s.width*0.32, y: c.y + CGFloat(sin(a))*s.width*0.32))
                ctx.stroke(ray, with: .color(color), style: StrokeStyle(lineWidth: s.width*0.04, lineCap: .round))
            }
        }.frame(width: size, height: size)
    }
}

struct BoardGlyph: View {   // surfboard
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            ctx.drawLayer { l in
                l.translateBy(x: s.width*0.5, y: s.height*0.5)
                l.rotate(by: .degrees(-35))
                let r = CGRect(x: -s.width*0.09, y: -s.height*0.34, width: s.width*0.18, height: s.height*0.68)
                l.fill(Path(roundedRect: r, cornerRadius: s.width*0.09), with: .color(color))
                var line = Path(); line.move(to: CGPoint(x: 0, y: -s.height*0.3)); line.addLine(to: CGPoint(x: 0, y: s.height*0.3))
                l.stroke(line, with: .color(Tide.night.opacity(0.4)), lineWidth: s.width*0.02)
            }
        }.frame(width: size, height: size)
    }
}

struct FishGlyph: View {
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            var fishShape = Path()
            fishShape.move(to: CGPoint(x: s.width*0.2, y: s.height*0.5))
            fishShape.addQuadCurve(to: CGPoint(x: s.width*0.7, y: s.height*0.5), control: CGPoint(x: s.width*0.45, y: s.height*0.28))
            fishShape.addQuadCurve(to: CGPoint(x: s.width*0.2, y: s.height*0.5), control: CGPoint(x: s.width*0.45, y: s.height*0.72))
            ctx.fill(fishShape, with: .color(color))
            var tail = Path()
            tail.move(to: CGPoint(x: s.width*0.68, y: s.height*0.5))
            tail.addLine(to: CGPoint(x: s.width*0.86, y: s.height*0.36))
            tail.addLine(to: CGPoint(x: s.width*0.86, y: s.height*0.64))
            tail.closeSubpath()
            ctx.fill(tail, with: .color(color))
            ctx.fill(Path(ellipseIn: CGRect(x: s.width*0.3, y: s.height*0.44, width: s.width*0.05, height: s.width*0.05)), with: .color(Tide.night))
        }.frame(width: size, height: size)
    }
}

struct JournalIcon: View {   // pencil over a page
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            let r = CGRect(x: s.width*0.24, y: s.height*0.18, width: s.width*0.4, height: s.height*0.64)
            ctx.stroke(Path(roundedRect: r, cornerRadius: s.width*0.05), with: .color(color), lineWidth: s.width*0.06)
            for i in 0..<3 {
                let y = s.height*(0.34 + Double(i)*0.14)
                var line = Path(); line.move(to: CGPoint(x: s.width*0.32, y: y)); line.addLine(to: CGPoint(x: s.width*0.54, y: y))
                ctx.stroke(line, with: .color(color.opacity(0.7)), lineWidth: s.width*0.035)
            }
            // pencil
            ctx.drawLayer { l in
                l.translateBy(x: s.width*0.66, y: s.height*0.6); l.rotate(by: .degrees(45))
                l.fill(Path(CGRect(x: -s.width*0.03, y: -s.height*0.22, width: s.width*0.06, height: s.height*0.4)), with: .color(color))
                var tip = Path(); tip.move(to: CGPoint(x: -s.width*0.03, y: s.height*0.18)); tip.addLine(to: CGPoint(x: s.width*0.03, y: s.height*0.18)); tip.addLine(to: CGPoint(x: 0, y: s.height*0.24)); tip.closeSubpath()
                l.fill(tip, with: .color(Tide.gold))
            }
        }.frame(width: size, height: size)
    }
}

struct HomeWaveIcon: View {   // Today tab — a sun/moon over waves
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            ctx.fill(Path(ellipseIn: CGRect(x: s.width*0.36, y: s.height*0.2, width: s.width*0.28, height: s.width*0.28)), with: .color(color))
            for row in 0..<2 {
                var p = Path()
                let y = s.height*(0.62 + Double(row)*0.16)
                let steps = 30
                for i in 0...steps {
                    let x = s.width*CGFloat(i)/CGFloat(steps)
                    let yy = y + s.height*0.05*sin(CGFloat(i)/CGFloat(steps)*2 * .pi*2)
                    if i == 0 { p.move(to: CGPoint(x: x, y: yy)) } else { p.addLine(to: CGPoint(x: x, y: yy)) }
                }
                ctx.stroke(p, with: .color(color.opacity(row == 0 ? 1 : 0.6)), style: StrokeStyle(lineWidth: s.width*0.06, lineCap: .round))
            }
        }.frame(width: size, height: size)
    }
}

// Zone Explorer — stacked shore bands with a waterline.
struct ZoneBandsGlyph: View {
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            for i in 0..<4 {
                let y = s.height * (0.2 + CGFloat(i) * 0.18)
                var band = Path()
                band.move(to: CGPoint(x: s.width*0.14, y: y + s.height*0.06))
                band.addLine(to: CGPoint(x: s.width*0.86, y: y - s.height*0.02))
                ctx.stroke(band, with: .color(color.opacity(1 - Double(i)*0.18)),
                           style: StrokeStyle(lineWidth: s.width*0.07, lineCap: .round))
            }
            let wy = s.height*0.5
            var wave = Path()
            let steps = 24
            for i in 0...steps {
                let x = s.width*(0.1 + 0.8*CGFloat(i)/CGFloat(steps))
                let y = wy + s.height*0.04*sin(CGFloat(i)/CGFloat(steps)*2 * .pi*2)
                if i == 0 { wave.move(to: CGPoint(x: x, y: y)) } else { wave.addLine(to: CGPoint(x: x, y: y)) }
            }
            ctx.stroke(wave, with: .color(Tide.gold), style: StrokeStyle(lineWidth: s.width*0.06, lineCap: .round))
        }.frame(width: size, height: size)
    }
}

// Shore Life — a small crab silhouette.
struct CrabGlyph: View {
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            let c = CGPoint(x: s.width*0.5, y: s.height*0.56)
            // body
            ctx.fill(Path(ellipseIn: CGRect(x: c.x - s.width*0.22, y: c.y - s.height*0.15,
                                            width: s.width*0.44, height: s.height*0.3)), with: .color(color))
            // eyes
            for dx in [-0.08, 0.08] {
                let ex = c.x + s.width*CGFloat(dx)
                var stalk = Path(); stalk.move(to: CGPoint(x: ex, y: c.y - s.height*0.13))
                stalk.addLine(to: CGPoint(x: ex, y: c.y - s.height*0.24))
                ctx.stroke(stalk, with: .color(color), lineWidth: s.width*0.035)
                ctx.fill(Path(ellipseIn: CGRect(x: ex - s.width*0.035, y: c.y - s.height*0.3,
                                                width: s.width*0.07, height: s.width*0.07)), with: .color(color))
            }
            // claws
            for sx in [-1.0, 1.0] {
                let bx = c.x + s.width*0.26*CGFloat(sx)
                var arm = Path(); arm.move(to: CGPoint(x: c.x + s.width*0.18*CGFloat(sx), y: c.y - s.height*0.05))
                arm.addLine(to: CGPoint(x: bx, y: c.y - s.height*0.16))
                ctx.stroke(arm, with: .color(color), style: StrokeStyle(lineWidth: s.width*0.05, lineCap: .round))
                ctx.fill(Path(ellipseIn: CGRect(x: bx - s.width*0.07, y: c.y - s.height*0.26,
                                                width: s.width*0.14, height: s.width*0.12)), with: .color(color))
            }
            // legs
            for i in 0..<3 {
                for sx in [-1.0, 1.0] {
                    var leg = Path()
                    let sy = c.y + s.height*(0.02 + CGFloat(i)*0.06)
                    leg.move(to: CGPoint(x: c.x + s.width*0.16*CGFloat(sx), y: sy))
                    leg.addLine(to: CGPoint(x: c.x + s.width*0.32*CGFloat(sx), y: sy + s.height*0.09))
                    ctx.stroke(leg, with: .color(color), style: StrokeStyle(lineWidth: s.width*0.035, lineCap: .round))
                }
            }
        }.frame(width: size, height: size)
    }
}

// Guides — a satchel/backpack.
struct SatchelGlyph: View {
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            let r = CGRect(x: s.width*0.22, y: s.height*0.3, width: s.width*0.56, height: s.height*0.5)
            ctx.stroke(Path(roundedRect: r, cornerRadius: s.width*0.09), with: .color(color), lineWidth: s.width*0.06)
            // flap
            var flap = Path()
            flap.move(to: CGPoint(x: s.width*0.22, y: s.height*0.44))
            flap.addLine(to: CGPoint(x: s.width*0.78, y: s.height*0.44))
            ctx.stroke(flap, with: .color(color), lineWidth: s.width*0.05)
            // handle
            var handle = Path()
            handle.addArc(center: CGPoint(x: s.width*0.5, y: s.height*0.3), radius: s.width*0.13,
                          startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
            ctx.stroke(handle, with: .color(color), style: StrokeStyle(lineWidth: s.width*0.05, lineCap: .round))
            // buckle
            ctx.fill(Path(ellipseIn: CGRect(x: s.width*0.46, y: s.height*0.5, width: s.width*0.08, height: s.width*0.08)),
                     with: .color(color))
        }.frame(width: size, height: size)
    }
}

// A small tide-clock badge glyph (dial with a hand).
struct DialGlyph: View {
    var size: CGFloat; var color: Color
    var body: some View {
        Canvas { ctx, s in
            let c = CGPoint(x: s.width/2, y: s.height/2)
            let r = s.width*0.42
            ctx.stroke(Path(ellipseIn: CGRect(x: c.x-r, y: c.y-r, width: r*2, height: r*2)), with: .color(color), lineWidth: s.width*0.07)
            var hand = Path()
            hand.move(to: c)
            hand.addLine(to: CGPoint(x: c.x + r*0.5, y: c.y - r*0.4))
            ctx.stroke(hand, with: .color(color), style: StrokeStyle(lineWidth: s.width*0.07, lineCap: .round))
        }
        .frame(width: size, height: size)
    }
}
