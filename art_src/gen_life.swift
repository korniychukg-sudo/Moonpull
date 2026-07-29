// Moonpull — Shore Life portraits + guide hero art.
// Opaque RGB PNGs (no alpha) via CoreGraphics/ImageIO.
// Build:  swiftc -O gen_life.swift -o gen_life && ./gen_life <outDir>
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// ---- shared helpers --------------------------------------------------------
struct RNG {
    var s: UInt64
    init(_ seed: UInt64) { s = seed &* 2685821657736338717 &+ 1 }
    mutating func next() -> UInt64 { s ^= s >> 12; s ^= s << 25; s ^= s >> 27; return s &* 2685821657736338717 }
    mutating func f() -> Double { Double(next() >> 11) / Double(1 << 53) }
    mutating func range(_ a: Double, _ b: Double) -> Double { a + (b - a) * f() }
    mutating func int(_ a: Int, _ b: Int) -> Int { a + Int(f() * Double(b - a + 1)) }
}

let cs = CGColorSpaceCreateDeviceRGB()
func rgb(_ r: Double,_ g: Double,_ b: Double,_ a: Double = 1) -> CGColor {
    CGColor(colorSpace: cs, components: [CGFloat(r),CGFloat(g),CGFloat(b),CGFloat(a)])!
}
func hx(_ h: Int,_ a: Double = 1) -> CGColor { rgb(Double((h>>16)&0xff)/255, Double((h>>8)&0xff)/255, Double(h&0xff)/255, a) }
func lerp(_ a: Double,_ b: Double,_ t: Double) -> Double { a + (b-a)*t }
func mixHex(_ h1: Int,_ h2: Int,_ t: Double,_ a: Double = 1) -> CGColor {
    rgb(lerp(Double((h1>>16)&0xff),Double((h2>>16)&0xff),t)/255,
        lerp(Double((h1>>8)&0xff),Double((h2>>8)&0xff),t)/255,
        lerp(Double(h1&0xff),Double(h2&0xff),t)/255, a)
}

func makeCtx(_ w: Int, _ h: Int) -> CGContext {
    let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                      space: cs, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    c.interpolationQuality = .high
    c.setAllowsAntialiasing(true)
    return c
}

func save(_ ctx: CGContext, _ dir: String, _ name: String) {
    guard let img = ctx.makeImage() else { return }
    let url = URL(fileURLWithPath: dir).appendingPathComponent("\(name).png")
    guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else { return }
    CGImageDestinationAddImage(dest, img, nil)
    CGImageDestinationFinalize(dest)
    print("  \(name).png")
}

func grain(_ ctx: CGContext, _ w: Int, _ h: Int, _ amount: Double, _ seed: UInt64) {
    var r = RNG(seed)
    let cell = 3
    var y = 0
    while y < h {
        var x = 0
        while x < w {
            let n = (r.f() - 0.5) * amount
            ctx.setFillColor(rgb(0.5+n, 0.5+n, 0.55+n, 0.05))
            ctx.fill(CGRect(x: x, y: y, width: cell, height: cell))
            x += cell
        }
        y += cell
    }
}

// ============================================================================
// SPECIES PORTRAITS — 1024×1024, zone-tinted soft ground + stylised creature
// ============================================================================

let SP = 880
let S = CGFloat(SP)

// zone ambience: (deep bg, mid bg, glow)
func zoneTint(_ zone: String) -> (Int, Int, Int) {
    switch zone {
    case "splash":   return (0x232B38, 0x3A4150, 0x8FA3B8)
    case "high":     return (0x2A2E28, 0x4A4A42, 0xB8AE8F)
    case "mid":      return (0x1F3328, 0x39543F, 0x8FC7A3)
    case "low":      return (0x143D3B, 0x2E5B54, 0x7FD1C5)
    default:         return (0x0E2A3F, 0x1F4A5E, 0x6FB7D8)  // subtidal
    }
}

func speciesGround(_ ctx: CGContext, _ zone: String, _ seed: UInt64) {
    let (deep, mid, glow) = zoneTint(zone)
    // vertical wash
    let g = CGGradient(colorsSpace: cs, colors: [hx(mid), hx(deep)] as CFArray, locations: [0,1])!
    ctx.drawLinearGradient(g, start: CGPoint(x: 0, y: S), end: CGPoint(x: 0, y: 0), options: [])
    // soft center glow behind the subject
    let gl = CGGradient(colorsSpace: cs, colors: [hx(glow, 0.30), hx(glow, 0)] as CFArray, locations: [0,1])!
    ctx.drawRadialGradient(gl, startCenter: CGPoint(x: S*0.5, y: S*0.52), startRadius: 0,
                           endCenter: CGPoint(x: S*0.5, y: S*0.52), endRadius: S*0.46, options: [])
    // drifting light motes
    var r = RNG(seed)
    for _ in 0..<26 {
        let x = r.range(0, Double(SP)), y = r.range(0, Double(SP))
        let s = r.range(2, 7)
        ctx.setFillColor(hx(glow, r.range(0.04, 0.14)))
        ctx.fillEllipse(in: CGRect(x: x, y: y, width: s, height: s))
    }
    // ground shelf at bottom
    ctx.setFillColor(hx(deep, 0.85))
    let p = CGMutablePath()
    p.move(to: CGPoint(x: 0, y: 0)); p.addLine(to: CGPoint(x: 0, y: S*0.2))
    p.addQuadCurve(to: CGPoint(x: S, y: S*0.16), control: CGPoint(x: S*0.5, y: S*0.26))
    p.addLine(to: CGPoint(x: S, y: 0)); p.closeSubpath()
    ctx.addPath(p); ctx.fillPath()
}

// shape helpers
func fillEllipse(_ ctx: CGContext, _ cx: CGFloat, _ cy: CGFloat, _ rx: CGFloat, _ ry: CGFloat, _ c: CGColor) {
    ctx.setFillColor(c); ctx.fillEllipse(in: CGRect(x: cx-rx, y: cy-ry, width: rx*2, height: ry*2))
}
func strokeLine(_ ctx: CGContext, _ pts: [CGPoint], _ c: CGColor, _ w: CGFloat, cap: CGLineCap = .round) {
    guard pts.count > 1 else { return }
    ctx.setStrokeColor(c); ctx.setLineWidth(w); ctx.setLineCap(cap); ctx.setLineJoin(.round)
    ctx.move(to: pts[0]); for p in pts.dropFirst() { ctx.addLine(to: p) }
    ctx.strokePath()
}
func fillPath(_ ctx: CGContext, _ c: CGColor, _ build: (CGMutablePath) -> Void) {
    let p = CGMutablePath(); build(p)
    ctx.setFillColor(c); ctx.addPath(p); ctx.fillPath()
}
func starPath(_ cx: CGFloat, _ cy: CGFloat, _ rOut: CGFloat, _ rIn: CGFloat, _ arms: Int, rot: CGFloat = 0) -> CGMutablePath {
    let p = CGMutablePath()
    for i in 0..<(arms*2) {
        let a = CGFloat(i) * .pi / CGFloat(arms) + rot - .pi/2
        let r = i % 2 == 0 ? rOut : rIn
        let pt = CGPoint(x: cx + cos(a)*r, y: cy + sin(a)*r)
        if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
    }
    p.closeSubpath()
    return p
}

// tentacled anemone disc
func anemone(_ ctx: CGContext, _ cx: CGFloat, _ cy: CGFloat, _ rad: CGFloat, _ body: Int, _ tip: Int, _ count: Int, _ seed: UInt64) {
    var r = RNG(seed)
    // column
    fillEllipse(ctx, cx, cy - rad*0.35, rad*0.55, rad*0.4, hx(body))
    // tentacles
    for i in 0..<count {
        let a = Double(i)/Double(count) * 2 * .pi
        let len = rad * CGFloat(r.range(0.75, 1.1))
        let sway = CGFloat(r.range(-0.2, 0.2))
        let bx = cx + CGFloat(cos(a)) * rad*0.35
        let by = cy - rad*0.1 + CGFloat(sin(a)) * rad*0.18
        let tx = cx + CGFloat(cos(a + Double(sway))) * len
        let ty = cy + rad*0.1 + CGFloat(sin(a + Double(sway))) * len * 0.7 + rad*0.25
        let p = CGMutablePath()
        p.move(to: CGPoint(x: bx, y: by))
        p.addQuadCurve(to: CGPoint(x: tx, y: max(ty, by)), control: CGPoint(x: (bx+tx)/2, y: by + rad*0.5))
        ctx.setStrokeColor(mixHex(body, tip, r.range(0.4, 0.9)))
        ctx.setLineWidth(rad*0.09); ctx.setLineCap(.round)
        ctx.addPath(p); ctx.strokePath()
    }
}

// generic small fish silhouette
func fish(_ ctx: CGContext, _ cx: CGFloat, _ cy: CGFloat, _ len: CGFloat, _ body: Int, _ belly: Int, eye: Bool = true) {
    fillPath(ctx, hx(body)) { p in
        p.move(to: CGPoint(x: cx - len*0.5, y: cy))
        p.addQuadCurve(to: CGPoint(x: cx + len*0.34, y: cy), control: CGPoint(x: cx, y: cy + len*0.30))
        p.addQuadCurve(to: CGPoint(x: cx - len*0.5, y: cy), control: CGPoint(x: cx, y: cy - len*0.30))
        p.closeSubpath()
    }
    // tail
    fillPath(ctx, hx(body)) { p in
        p.move(to: CGPoint(x: cx + len*0.30, y: cy))
        p.addLine(to: CGPoint(x: cx + len*0.52, y: cy + len*0.16))
        p.addLine(to: CGPoint(x: cx + len*0.52, y: cy - len*0.16))
        p.closeSubpath()
    }
    // belly sheen
    fillPath(ctx, hx(belly, 0.5)) { p in
        p.move(to: CGPoint(x: cx - len*0.42, y: cy))
        p.addQuadCurve(to: CGPoint(x: cx + len*0.28, y: cy), control: CGPoint(x: cx, y: cy + len*0.22))
        p.addQuadCurve(to: CGPoint(x: cx - len*0.42, y: cy), control: CGPoint(x: cx, y: cy + len*0.05))
        p.closeSubpath()
    }
    if eye { fillEllipse(ctx, cx - len*0.32, cy - len*0.05, len*0.035, len*0.035, hx(0x0B1420)) }
}

// spiral shell
func spiralShell(_ ctx: CGContext, _ cx: CGFloat, _ cy: CGFloat, _ rad: CGFloat, _ base: Int, _ band: Int) {
    fillEllipse(ctx, cx, cy, rad, rad*0.85, hx(base))
    // whorl
    ctx.setStrokeColor(hx(band, 0.75)); ctx.setLineWidth(rad*0.12); ctx.setLineCap(.round)
    let p = CGMutablePath()
    var a: Double = 0
    var first = true
    while a < 4.6 * .pi {
        let rr = rad * CGFloat(0.12 + 0.18 * a / .pi)
        let pt = CGPoint(x: cx + CGFloat(cos(a)) * rr * 0.9, y: cy + CGFloat(sin(a)) * rr * 0.75)
        if first { p.move(to: pt); first = false } else { p.addLine(to: pt) }
        a += 0.15
    }
    ctx.addPath(p); ctx.strokePath()
}

// crab (generic, tint varies)
func crab(_ ctx: CGContext, _ cx: CGFloat, _ cy: CGFloat, _ rad: CGFloat, _ shell: Int, _ dark: Int) {
    // legs
    for i in 0..<4 {
        for sx: CGFloat in [-1, 1] {
            let sy = cy - rad*0.28 + CGFloat(i) * rad*0.2
            strokeLine(ctx, [CGPoint(x: cx + sx*rad*0.6, y: sy),
                             CGPoint(x: cx + sx*rad*1.15, y: sy - rad*0.18),
                             CGPoint(x: cx + sx*rad*1.45, y: sy - rad*0.55)], hx(dark), rad*0.09)
        }
    }
    // claws
    for sx: CGFloat in [-1, 1] {
        strokeLine(ctx, [CGPoint(x: cx + sx*rad*0.5, y: cy + rad*0.35),
                         CGPoint(x: cx + sx*rad*1.05, y: cy + rad*0.6)], hx(dark), rad*0.13)
        fillEllipse(ctx, cx + sx*rad*1.18, cy + rad*0.78, rad*0.3, rad*0.24, hx(shell))
        // claw notch
        fillPath(ctx, hx(zoneMidFor(shell))) { p in
            p.move(to: CGPoint(x: cx + sx*rad*1.32, y: cy + rad*0.78))
            p.addLine(to: CGPoint(x: cx + sx*rad*1.5, y: cy + rad*0.86))
            p.addLine(to: CGPoint(x: cx + sx*rad*1.32, y: cy + rad*0.94))
            p.closeSubpath()
        }
    }
    // carapace
    fillEllipse(ctx, cx, cy, rad, rad*0.72, hx(shell))
    fillEllipse(ctx, cx, cy + rad*0.12, rad*0.8, rad*0.5, hx(dark, 0.25))
    // eyes
    for sx: CGFloat in [-1, 1] {
        strokeLine(ctx, [CGPoint(x: cx + sx*rad*0.3, y: cy + rad*0.6),
                         CGPoint(x: cx + sx*rad*0.36, y: cy + rad*0.92)], hx(dark), rad*0.06)
        fillEllipse(ctx, cx + sx*rad*0.38, cy + rad*0.98, rad*0.1, rad*0.1, hx(0x0B1420))
    }
}
func zoneMidFor(_ h: Int) -> Int { h } // placeholder tone reuse

// seaweed frond
func frond(_ ctx: CGContext, _ bx: CGFloat, _ by: CGFloat, _ h: CGFloat, _ w: CGFloat, _ col: Int, sway: CGFloat) {
    fillPath(ctx, hx(col)) { p in
        p.move(to: CGPoint(x: bx, y: by))
        p.addQuadCurve(to: CGPoint(x: bx + sway, y: by + h),
                       control: CGPoint(x: bx - w*0.8 + sway*0.4, y: by + h*0.55))
        p.addQuadCurve(to: CGPoint(x: bx, y: by),
                       control: CGPoint(x: bx + w*0.8 + sway*0.4, y: by + h*0.45))
        p.closeSubpath()
    }
}

// ---- the 31 species --------------------------------------------------------
struct Species { let id: String; let zone: String; let seed: UInt64 }
let speciesList: [Species] = [
    Species(id: "lichen", zone: "splash", seed: 501),
    Species(id: "periwinkle", zone: "splash", seed: 502),
    Species(id: "sandhopper", zone: "splash", seed: 503),
    Species(id: "barnacle", zone: "high", seed: 504),
    Species(id: "limpet", zone: "high", seed: 505),
    Species(id: "dogwhelk", zone: "high", seed: 506),
    Species(id: "chiton", zone: "high", seed: 507),
    Species(id: "mussel", zone: "mid", seed: 508),
    Species(id: "shorecrab", zone: "mid", seed: 509),
    Species(id: "beadlet", zone: "mid", seed: 510),
    Species(id: "wrack", zone: "mid", seed: 511),
    Species(id: "prawn", zone: "mid", seed: 512),
    Species(id: "topshell", zone: "mid", seed: 513),
    Species(id: "starfish", zone: "low", seed: 514),
    Species(id: "urchin", zone: "low", seed: 515),
    Species(id: "brittlestar", zone: "low", seed: 516),
    Species(id: "snakelocks", zone: "low", seed: 517),
    Species(id: "blenny", zone: "low", seed: 518),
    Species(id: "hermit", zone: "low", seed: 519),
    Species(id: "cushionstar", zone: "low", seed: 520),
    Species(id: "sealettuce", zone: "low", seed: 521),
    Species(id: "goby", zone: "low", seed: 522),
    Species(id: "kelp", zone: "subtidal", seed: 523),
    Species(id: "octopus", zone: "subtidal", seed: 524),
    Species(id: "spongecrust", zone: "subtidal", seed: 525),
    Species(id: "dahlia", zone: "subtidal", seed: 526),
    Species(id: "seahare", zone: "subtidal", seed: 527),
    Species(id: "oystercatcher", zone: "mid", seed: 528),
    Species(id: "curlew", zone: "low", seed: 529),
    Species(id: "gull", zone: "splash", seed: 530),
    Species(id: "seal", zone: "subtidal", seed: 531),
]

func drawSpecies(_ sp: Species, _ dir: String) {
    let ctx = makeCtx(SP, SP)
    speciesGround(ctx, sp.zone, sp.seed)
    let cx = S*0.5, cy = S*0.52
    var r = RNG(sp.seed &+ 77)

    switch sp.id {
    case "lichen":
        // orange lichen patches on a grey boulder
        fillEllipse(ctx, cx, cy - S*0.06, S*0.34, S*0.26, hx(0x5A6270))
        fillEllipse(ctx, cx - S*0.1, cy + S*0.16, S*0.2, S*0.1, hx(0x4A5260))
        for _ in 0..<7 {
            let px = cx + CGFloat(r.range(-0.26, 0.26)) * S
            let py = cy + CGFloat(r.range(-0.16, 0.12)) * S
            let pr = CGFloat(r.range(0.04, 0.11)) * S
            fillEllipse(ctx, px, py, pr, pr*0.8, hx(0xD98E3B, 0.9))
            fillEllipse(ctx, px - pr*0.2, py + pr*0.2, pr*0.5, pr*0.4, hx(0xE8A94E, 0.8))
        }
        for _ in 0..<5 {
            let px = cx + CGFloat(r.range(-0.3, 0.3)) * S
            let py = cy + CGFloat(r.range(-0.2, 0.14)) * S
            fillEllipse(ctx, px, py, CGFloat(r.range(0.02, 0.05))*S, CGFloat(r.range(0.015, 0.04))*S, hx(0xB9C4A8, 0.5))
        }
    case "periwinkle":
        spiralShell(ctx, cx, cy, S*0.24, 0x6B5A48, 0x4A3D30)
        fillEllipse(ctx, cx - S*0.02, cy - S*0.2, S*0.1, S*0.05, hx(0x8A785F, 0.7))
    case "sandhopper":
        // curled amphipod
        ctx.setStrokeColor(hx(0xB9A46F)); ctx.setLineWidth(S*0.11); ctx.setLineCap(.round)
        let arc = CGMutablePath()
        arc.addArc(center: CGPoint(x: cx, y: cy), radius: S*0.2, startAngle: -0.4, endAngle: .pi + 0.6, clockwise: false)
        ctx.addPath(arc); ctx.strokePath()
        // segments
        for i in 0..<7 {
            let a = -0.3 + Double(i) * 0.55
            let px = cx + CGFloat(cos(a)) * S*0.2
            let py = cy + CGFloat(sin(a)) * S*0.2
            strokeLine(ctx, [CGPoint(x: px, y: py), CGPoint(x: px + CGFloat(cos(a+1.9))*S*0.05, y: py + CGFloat(sin(a+1.9))*S*0.05)], hx(0x8F7C4E), S*0.02)
        }
        // legs
        for i in 0..<6 {
            let bx = cx - S*0.16 + CGFloat(i)*S*0.06
            strokeLine(ctx, [CGPoint(x: bx, y: cy - S*0.14), CGPoint(x: bx - S*0.03, y: cy - S*0.28)], hx(0x8F7C4E), S*0.018)
        }
        fillEllipse(ctx, cx + S*0.2, cy + S*0.06, S*0.03, S*0.03, hx(0x0B1420))
    case "barnacle":
        // volcano-shaped shells cluster
        for (dx, dy, sc) in [(-0.2, -0.05, 0.7), (0.2, -0.08, 0.65), (0.0, 0.05, 1.0)] {
            let bx = cx + CGFloat(dx)*S, by = cy + CGFloat(dy)*S, sc = CGFloat(sc)
            fillPath(ctx, hx(0x9AA0A0)) { p in
                p.move(to: CGPoint(x: bx - S*0.22*sc, y: by - S*0.12*sc))
                p.addLine(to: CGPoint(x: bx - S*0.09*sc, y: by + S*0.16*sc))
                p.addLine(to: CGPoint(x: bx + S*0.09*sc, y: by + S*0.16*sc))
                p.addLine(to: CGPoint(x: bx + S*0.22*sc, y: by - S*0.12*sc))
                p.closeSubpath()
            }
            // plates
            for k in 0..<4 {
                let px = bx - S*0.16*sc + CGFloat(k)*S*0.107*sc
                strokeLine(ctx, [CGPoint(x: px, y: by - S*0.1*sc), CGPoint(x: px + S*0.03*sc, y: by + S*0.14*sc)], hx(0x6E7676), S*0.012)
            }
            // aperture + feeding cirri on the big one
            fillEllipse(ctx, bx, by + S*0.16*sc, S*0.085*sc, S*0.035*sc, hx(0x3A4148))
            if sc == 1.0 {
                for k in 0..<5 {
                    let a = Double.pi/2 + Double(k - 2) * 0.28
                    let tip = CGPoint(x: bx + CGFloat(cos(a))*S*0.16, y: by + S*0.16 + CGFloat(sin(a))*S*0.16)
                    let p = CGMutablePath()
                    p.move(to: CGPoint(x: bx, y: by + S*0.15))
                    p.addQuadCurve(to: tip, control: CGPoint(x: bx + CGFloat(cos(a))*S*0.05, y: by + S*0.26))
                    ctx.setStrokeColor(hx(0xE0C9A0, 0.85)); ctx.setLineWidth(S*0.014); ctx.addPath(p); ctx.strokePath()
                }
            }
        }
    case "limpet":
        // cone shell from side
        fillPath(ctx, hx(0x9C8B72)) { p in
            p.move(to: CGPoint(x: cx - S*0.3, y: cy - S*0.05))
            p.addQuadCurve(to: CGPoint(x: cx + S*0.02, y: cy + S*0.26), control: CGPoint(x: cx - S*0.16, y: cy + S*0.22))
            p.addQuadCurve(to: CGPoint(x: cx + S*0.3, y: cy - S*0.05), control: CGPoint(x: cx + S*0.2, y: cy + S*0.2))
            p.closeSubpath()
        }
        // ridges radiating from apex
        for i in 0..<9 {
            let t = CGFloat(i)/8
            let ex = cx - S*0.28 + t * S*0.56
            strokeLine(ctx, [CGPoint(x: cx + S*0.02, y: cy + S*0.25), CGPoint(x: ex, y: cy - S*0.04)], hx(0x7A6A52, 0.7), S*0.012)
        }
        fillEllipse(ctx, cx, cy - S*0.06, S*0.31, S*0.05, hx(0x64543E))
    case "dogwhelk":
        spiralShell(ctx, cx, cy, S*0.26, 0xD9CDB8, 0x9C8B72)
        // pointed siphon end
        fillPath(ctx, hx(0xD9CDB8)) { p in
            p.move(to: CGPoint(x: cx - S*0.2, y: cy - S*0.14))
            p.addLine(to: CGPoint(x: cx - S*0.38, y: cy - S*0.26))
            p.addLine(to: CGPoint(x: cx - S*0.12, y: cy - S*0.24))
            p.closeSubpath()
        }
    case "chiton":
        // oval with 8 plates
        fillEllipse(ctx, cx, cy, S*0.3, S*0.2, hx(0x5F5A50))
        for i in 0..<8 {
            let px = cx - S*0.24 + CGFloat(i)*S*0.069
            fillPath(ctx, hx(0x817B6C)) { p in
                p.move(to: CGPoint(x: px, y: cy - S*0.13 + CGFloat(abs(Double(i)-3.5))*S*0.012))
                p.addLine(to: CGPoint(x: px + S*0.05, y: cy - S*0.14 + CGFloat(abs(Double(i)-3.5))*S*0.012))
                p.addLine(to: CGPoint(x: px + S*0.05, y: cy + S*0.14 - CGFloat(abs(Double(i)-3.5))*S*0.012))
                p.addLine(to: CGPoint(x: px, y: cy + S*0.13 - CGFloat(abs(Double(i)-3.5))*S*0.012))
                p.closeSubpath()
            }
        }
        ctx.setStrokeColor(hx(0x453F35)); ctx.setLineWidth(S*0.02)
        ctx.strokeEllipse(in: CGRect(x: cx - S*0.3, y: cy - S*0.2, width: S*0.6, height: S*0.4))
    case "mussel":
        // two mussels leaning
        for (dx, rot) in [(-0.08, -0.25), (0.12, 0.15)] {
            ctx.saveGState()
            ctx.translateBy(x: cx + CGFloat(dx)*S, y: cy)
            ctx.rotate(by: CGFloat(rot))
            fillPath(ctx, hx(0x1F2A44)) { p in
                p.move(to: CGPoint(x: 0, y: -S*0.28))
                p.addQuadCurve(to: CGPoint(x: 0, y: S*0.22), control: CGPoint(x: -S*0.17, y: 0))
                p.addQuadCurve(to: CGPoint(x: 0, y: -S*0.28), control: CGPoint(x: S*0.14, y: -S*0.02))
                p.closeSubpath()
            }
            // growth lines
            for k in 1..<4 {
                let t = CGFloat(k)/4
                ctx.setStrokeColor(hx(0x3A4A6E, 0.6)); ctx.setLineWidth(S*0.008)
                let p = CGMutablePath()
                p.move(to: CGPoint(x: -S*0.14*t, y: -S*0.28 + (S*0.5)*t*0.5))
                p.addQuadCurve(to: CGPoint(x: S*0.11*t, y: -S*0.28 + (S*0.5)*t*0.5),
                               control: CGPoint(x: 0, y: -S*0.28 + (S*0.56)*t*0.5 + S*0.05))
                ctx.addPath(p); ctx.strokePath()
            }
            fillEllipse(ctx, -S*0.03, -S*0.1, S*0.05, S*0.14, hx(0x4A5C86, 0.35))
            ctx.restoreGState()
        }
        // byssus threads
        for k in 0..<5 {
            strokeLine(ctx, [CGPoint(x: cx + CGFloat(k-2)*S*0.03, y: cy - S*0.24),
                             CGPoint(x: cx + CGFloat(k-2)*S*0.09, y: cy - S*0.4)], hx(0xC9B98A, 0.6), S*0.008)
        }
    case "shorecrab":
        crab(ctx, cx, cy, S*0.24, 0x4E6B4A, 0x33472F)
    case "beadlet":
        anemone(ctx, cx, cy, S*0.26, 0xA43C35, 0xD96B5A, 22, sp.seed)
    case "wrack":
        // olive fronds with paired bladders
        for (bx, sway, hgt) in [(-0.14, -30.0, 0.55), (0.02, 20.0, 0.62), (0.18, 45.0, 0.5)] {
            let baseX = cx + CGFloat(bx)*S
            frond(ctx, baseX, cy - S*0.32, S*CGFloat(hgt), S*0.09, 0x5C5A2E, sway: CGFloat(sway))
            for k in 1...3 {
                let t = CGFloat(k)/3.6
                let yy = cy - S*0.32 + S*CGFloat(hgt)*t
                let xx = baseX + CGFloat(sway)*t*0.8
                fillEllipse(ctx, xx - S*0.025, yy, S*0.025, S*0.035, hx(0x8A8342))
                fillEllipse(ctx, xx + S*0.025, yy, S*0.025, S*0.035, hx(0x8A8342))
            }
        }
    case "prawn":
        // translucent prawn
        ctx.setStrokeColor(hx(0xC8D4D0, 0.85)); ctx.setLineWidth(S*0.09); ctx.setLineCap(.round)
        let body = CGMutablePath()
        body.addArc(center: CGPoint(x: cx, y: cy + S*0.05), radius: S*0.2, startAngle: 3.5, endAngle: 6.0, clockwise: false)
        ctx.addPath(body); ctx.strokePath()
        // segments
        for i in 0..<5 {
            let a = 3.7 + Double(i) * 0.45
            let px = cx + CGFloat(cos(a)) * S*0.2
            let py = cy + S*0.05 + CGFloat(sin(a)) * S*0.2
            strokeLine(ctx, [CGPoint(x: px, y: py - S*0.045), CGPoint(x: px, y: py + S*0.045)], hx(0x9FB0AC, 0.5), S*0.012)
        }
        // tail fan
        fillPath(ctx, hx(0xC8D4D0, 0.8)) { p in
            p.move(to: CGPoint(x: cx + S*0.19, y: cy + S*0.13))
            p.addLine(to: CGPoint(x: cx + S*0.32, y: cy + S*0.2))
            p.addLine(to: CGPoint(x: cx + S*0.28, y: cy + S*0.04))
            p.closeSubpath()
        }
        // rostrum + antennae
        strokeLine(ctx, [CGPoint(x: cx - S*0.2, y: cy - S*0.02), CGPoint(x: cx - S*0.3, y: cy - S*0.08)], hx(0xC8D4D0, 0.8), S*0.02)
        for da in [-0.12, 0.06] {
            let p = CGMutablePath()
            p.move(to: CGPoint(x: cx - S*0.26, y: cy - S*0.05))
            p.addQuadCurve(to: CGPoint(x: cx - S*0.45, y: cy + CGFloat(da)*S + S*0.15),
                           control: CGPoint(x: cx - S*0.44, y: cy + CGFloat(da)*S))
            ctx.setStrokeColor(hx(0xB9C6C2, 0.6)); ctx.setLineWidth(S*0.008); ctx.addPath(p); ctx.strokePath()
        }
        // legs
        for i in 0..<5 {
            let bx = cx - S*0.16 + CGFloat(i)*S*0.07
            strokeLine(ctx, [CGPoint(x: bx, y: cy - S*0.1), CGPoint(x: bx + S*0.02, y: cy - S*0.24)], hx(0xB9C6C2, 0.55), S*0.01)
        }
        fillEllipse(ctx, cx - S*0.22, cy - S*0.03, S*0.022, S*0.022, hx(0x1B2430))
    case "topshell":
        // conical banded shell
        fillPath(ctx, hx(0x8A6E8C)) { p in
            p.move(to: CGPoint(x: cx, y: cy + S*0.28))
            p.addLine(to: CGPoint(x: cx - S*0.26, y: cy - S*0.18))
            p.addQuadCurve(to: CGPoint(x: cx + S*0.26, y: cy - S*0.18), control: CGPoint(x: cx, y: cy - S*0.28))
            p.closeSubpath()
        }
        for k in 0..<4 {
            let t = CGFloat(k)/4
            let y = cy + S*0.24 - t * S*0.4
            let w = S*0.05 + t * S*0.2
            strokeLine(ctx, [CGPoint(x: cx - w, y: y), CGPoint(x: cx + w, y: y)], hx(0xC9A8C4, 0.6), S*0.02)
        }
        fillEllipse(ctx, cx - S*0.05, cy + S*0.05, S*0.04, S*0.1, hx(0xE8DCE8, 0.5))
    case "starfish":
        ctx.addPath(starPath(cx, cy, S*0.32, S*0.13, 5, rot: 0.2))
        ctx.setFillColor(hx(0xC96A3F)); ctx.fillPath()
        ctx.addPath(starPath(cx, cy, S*0.24, S*0.1, 5, rot: 0.2))
        ctx.setFillColor(hx(0xE08A55, 0.6)); ctx.fillPath()
        var rr = RNG(sp.seed)
        for _ in 0..<40 {
            let a = rr.range(0, 2 * .pi)
            let d = rr.range(0.03, 0.28)
            fillEllipse(ctx, cx + CGFloat(cos(a)*d)*S, cy + CGFloat(sin(a)*d)*S, S*0.008, S*0.008, hx(0xF2C9A0, 0.8))
        }
    case "urchin":
        fillEllipse(ctx, cx, cy, S*0.2, S*0.17, hx(0x3F6B4F))
        var rr = RNG(sp.seed)
        for i in 0..<64 {
            let a = Double(i)/64 * 2 * .pi
            let len = S * CGFloat(rr.range(0.12, 0.2))
            strokeLine(ctx, [CGPoint(x: cx + CGFloat(cos(a))*S*0.16, y: cy + CGFloat(sin(a))*S*0.14),
                             CGPoint(x: cx + CGFloat(cos(a))*(S*0.16+len), y: cy + CGFloat(sin(a))*(S*0.14+len*0.9))],
                       hx(0x5C8A68, rr.range(0.6, 0.95)), S*0.012)
        }
        for _ in 0..<14 {
            let a = rr.range(0, 2 * .pi), d = rr.range(0, 0.12)
            fillEllipse(ctx, cx + CGFloat(cos(a)*d)*S, cy + CGFloat(sin(a)*d)*S, S*0.008, S*0.008, hx(0xA8C9A8, 0.8))
        }
    case "brittlestar":
        fillEllipse(ctx, cx, cy, S*0.09, S*0.09, hx(0x8A6E52))
        for i in 0..<5 {
            let a = Double(i)/5 * 2 * .pi - .pi/2
            let p = CGMutablePath()
            p.move(to: CGPoint(x: cx + CGFloat(cos(a))*S*0.07, y: cy + CGFloat(sin(a))*S*0.07))
            var aa = a
            var px = cx + CGFloat(cos(a))*S*0.07, py = cy + CGFloat(sin(a))*S*0.07
            for k in 0..<9 {
                aa += (k % 2 == 0 ? 0.28 : -0.22)
                px += CGFloat(cos(aa)) * S*0.045
                py += CGFloat(sin(aa)) * S*0.045
                p.addLine(to: CGPoint(x: px, y: py))
            }
            ctx.setStrokeColor(hx(0xA8875E)); ctx.setLineWidth(S*0.022); ctx.setLineCap(.round)
            ctx.addPath(p); ctx.strokePath()
        }
    case "snakelocks":
        anemone(ctx, cx, cy, S*0.28, 0x5E8A4A, 0x9FD07A, 26, sp.seed)
    case "blenny":
        fish(ctx, cx, cy, S*0.5, 0x6B7A52, 0x9AA878)
        // head crest + big lips
        fillEllipse(ctx, cx - S*0.24, cy - S*0.09, S*0.03, S*0.05, hx(0x6B7A52))
        for i in 0..<5 {
            let bx = cx - S*0.12 + CGFloat(i)*S*0.08
            strokeLine(ctx, [CGPoint(x: bx, y: cy + S*0.13), CGPoint(x: bx + S*0.02, y: cy + S*0.2)], hx(0x55613F, 0.8), S*0.012)
        }
    case "hermit":
        // shell + peeking crab
        spiralShell(ctx, cx + S*0.1, cy + S*0.02, S*0.22, 0xB8A488, 0x8A785F)
        fillEllipse(ctx, cx - S*0.16, cy - S*0.04, S*0.1, S*0.08, hx(0xC0674A))
        for sx: CGFloat in [-1, 1] {
            strokeLine(ctx, [CGPoint(x: cx - S*0.18 + sx*S*0.02, y: cy - S*0.09),
                             CGPoint(x: cx - S*0.2 + sx*S*0.05, y: cy - S*0.2)], hx(0xC0674A), S*0.02)
            fillEllipse(ctx, cx - S*0.2 + sx*S*0.05, cy - S*0.22, S*0.025, S*0.025, hx(0x0B1420))
        }
        for i in 0..<3 {
            strokeLine(ctx, [CGPoint(x: cx - S*0.2, y: cy - S*0.02 + CGFloat(i)*S*0.045),
                             CGPoint(x: cx - S*0.34, y: cy + S*0.02 + CGFloat(i)*S*0.055)], hx(0xC0674A), S*0.022)
        }
        fillEllipse(ctx, cx - S*0.3, cy - S*0.1, S*0.06, S*0.045, hx(0xD98A64))
    case "cushionstar":
        ctx.addPath(starPath(cx, cy, S*0.26, S*0.17, 5, rot: 0.3))
        ctx.setFillColor(hx(0x7A9E6E)); ctx.fillPath()
        fillEllipse(ctx, cx, cy, S*0.1, S*0.1, hx(0x94B886, 0.7))
        var rr = RNG(sp.seed)
        for _ in 0..<26 {
            let a = rr.range(0, 2 * .pi), d = rr.range(0.02, 0.2)
            fillEllipse(ctx, cx + CGFloat(cos(a)*d)*S, cy + CGFloat(sin(a)*d)*S, S*0.006, S*0.006, hx(0xC9DDb8, 0.7))
        }
    case "sealettuce":
        for (bx, sway, hgt) in [(-0.16, -50.0, 0.42), (0.0, 25.0, 0.52), (0.17, 60.0, 0.38)] {
            frond(ctx, cx + CGFloat(bx)*S, cy - S*0.3, S*CGFloat(hgt), S*0.14, 0x5FA843, sway: CGFloat(sway))
        }
        for (bx, sway, hgt) in [(-0.08, 30.0, 0.35), (0.09, -35.0, 0.3)] {
            frond(ctx, cx + CGFloat(bx)*S, cy - S*0.3, S*CGFloat(hgt), S*0.12, 0x83C45E, sway: CGFloat(sway))
        }
    case "goby": // rock goby
        fish(ctx, cx, cy, S*0.52, 0x4A4E5A, 0x6E7484)
        // dorsal fin
        fillPath(ctx, hx(0x5C6170, 0.9)) { p in
            p.move(to: CGPoint(x: cx - S*0.14, y: cy - S*0.13))
            p.addQuadCurve(to: CGPoint(x: cx + S*0.16, y: cy - S*0.12), control: CGPoint(x: cx, y: cy - S*0.24))
            p.addLine(to: CGPoint(x: cx + S*0.14, y: cy - S*0.08))
            p.closeSubpath()
        }
    case "kelp":
        // tall glossy straps from a holdfast
        fillEllipse(ctx, cx, cy - S*0.34, S*0.1, S*0.05, hx(0x4A3D28))
        for (dx, sway) in [(-0.05, -70.0), (0.0, 15.0), (0.05, 75.0), (-0.02, -30.0), (0.03, 45.0)] {
            let p = CGMutablePath()
            let bx = cx + CGFloat(dx)*S
            p.move(to: CGPoint(x: bx, y: cy - S*0.32))
            p.addQuadCurve(to: CGPoint(x: bx + CGFloat(sway/100)*S*0.45, y: cy + S*0.38),
                           control: CGPoint(x: bx + CGFloat(sway/100)*S*0.1, y: cy))
            ctx.setStrokeColor(mixHex(0x5C4A22, 0x8A7434, abs(sway)/80)); ctx.setLineWidth(S*0.05); ctx.setLineCap(.round)
            ctx.addPath(p); ctx.strokePath()
        }
    case "octopus":
        // head + eyes + curling arms
        fillEllipse(ctx, cx, cy + S*0.1, S*0.2, S*0.17, hx(0xA65E48))
        for sx: CGFloat in [-1, 1] {
            fillEllipse(ctx, cx + sx*S*0.09, cy + S*0.13, S*0.045, S*0.05, hx(0xE8D9C0))
            fillEllipse(ctx, cx + sx*S*0.09, cy + S*0.125, S*0.02, S*0.028, hx(0x1B1420))
        }
        for i in 0..<6 {
            let a = Double.pi + Double(i - 3) * 0.42 + 0.2
            let p = CGMutablePath()
            let bx = cx + CGFloat(cos(a))*S*0.14
            let by = cy + S*0.02 + CGFloat(sin(a))*S*0.1
            p.move(to: CGPoint(x: bx, y: by))
            let mx = bx + CGFloat(cos(a))*S*0.22
            let my = by - S*0.18 + CGFloat(sin(a))*S*0.1
            let ex = mx + CGFloat(cos(a + 1.4))*S*0.14
            let ey = my - S*0.06
            p.addQuadCurve(to: CGPoint(x: mx, y: my), control: CGPoint(x: bx + CGFloat(cos(a))*S*0.16, y: by - S*0.02))
            p.addQuadCurve(to: CGPoint(x: ex, y: ey), control: CGPoint(x: mx + CGFloat(cos(a))*S*0.08, y: my - S*0.1))
            ctx.setStrokeColor(hx(0xA65E48)); ctx.setLineWidth(S*0.05 - CGFloat(i % 3)*S*0.008); ctx.setLineCap(.round)
            ctx.addPath(p); ctx.strokePath()
        }
    case "spongecrust":
        // crust with chimneys
        fillEllipse(ctx, cx, cy - S*0.04, S*0.32, S*0.16, hx(0x8A9E4A))
        fillEllipse(ctx, cx - S*0.14, cy + S*0.02, S*0.16, S*0.1, hx(0xA8B85E, 0.8))
        var rr = RNG(sp.seed)
        for _ in 0..<7 {
            let px = cx + CGFloat(rr.range(-0.24, 0.24))*S
            let py = cy + CGFloat(rr.range(-0.1, 0.06))*S
            let pr = CGFloat(rr.range(0.02, 0.045))*S
            fillEllipse(ctx, px, py + pr, pr*1.3, pr*1.6, hx(0x8A9E4A))
            fillEllipse(ctx, px, py + pr*2, pr*0.7, pr*0.5, hx(0x3F4A1F))
        }
    case "dahlia":
        anemone(ctx, cx, cy, S*0.3, 0x9E4A6E, 0xE0A0B8, 30, sp.seed)
        // banded tentacle effect: overlay ring
        fillEllipse(ctx, cx, cy - S*0.02, S*0.12, S*0.07, hx(0xC96A8E))
    case "seahare":
        // plump slug with ear-like rhinophores
        fillPath(ctx, hx(0x6E5A3A)) { p in
            p.move(to: CGPoint(x: cx - S*0.3, y: cy - S*0.05))
            p.addQuadCurve(to: CGPoint(x: cx + S*0.24, y: cy - S*0.02), control: CGPoint(x: cx, y: cy - S*0.3))
            p.addQuadCurve(to: CGPoint(x: cx + S*0.3, y: cy + S*0.14), control: CGPoint(x: cx + S*0.34, y: cy + S*0.02))
            p.addQuadCurve(to: CGPoint(x: cx - S*0.3, y: cy - S*0.05), control: CGPoint(x: cx, y: cy + S*0.22))
            p.closeSubpath()
        }
        // wing folds
        fillPath(ctx, hx(0x8A7449, 0.8)) { p in
            p.move(to: CGPoint(x: cx - S*0.1, y: cy - S*0.16))
            p.addQuadCurve(to: CGPoint(x: cx + S*0.18, y: cy - S*0.08), control: CGPoint(x: cx + S*0.05, y: cy - S*0.22))
            p.addQuadCurve(to: CGPoint(x: cx - S*0.1, y: cy - S*0.16), control: CGPoint(x: cx, y: cy - S*0.06))
            p.closeSubpath()
        }
        // rhinophores
        for dx in [-0.26, -0.18] {
            strokeLine(ctx, [CGPoint(x: cx + CGFloat(dx)*S, y: cy + S*0.02),
                             CGPoint(x: cx + CGFloat(dx)*S - S*0.02, y: cy + S*0.14)], hx(0x6E5A3A), S*0.035)
        }
        fillEllipse(ctx, cx - S*0.24, cy - S*0.01, S*0.02, S*0.02, hx(0x2B2418))
    case "oystercatcher":
        // black bird, orange bill, standing
        // legs
        for dx in [-0.04, 0.05] {
            strokeLine(ctx, [CGPoint(x: cx + CGFloat(dx)*S, y: cy - S*0.3),
                             CGPoint(x: cx + CGFloat(dx)*S, y: cy - S*0.14)], hx(0xC96A6E), S*0.02)
        }
        // body
        fillEllipse(ctx, cx, cy, S*0.24, S*0.16, hx(0x24262B))
        // white belly
        fillPath(ctx, hx(0xE8E4DC)) { p in
            p.move(to: CGPoint(x: cx - S*0.2, y: cy - S*0.08))
            p.addQuadCurve(to: CGPoint(x: cx + S*0.2, y: cy - S*0.1), control: CGPoint(x: cx, y: cy - S*0.2))
            p.addQuadCurve(to: CGPoint(x: cx - S*0.2, y: cy - S*0.08), control: CGPoint(x: cx, y: cy - S*0.04))
            p.closeSubpath()
        }
        // head
        fillEllipse(ctx, cx - S*0.2, cy + S*0.14, S*0.1, S*0.09, hx(0x24262B))
        // bill
        strokeLine(ctx, [CGPoint(x: cx - S*0.28, y: cy + S*0.12), CGPoint(x: cx - S*0.46, y: cy + S*0.06)], hx(0xE0743B), S*0.028)
        fillEllipse(ctx, cx - S*0.22, cy + S*0.16, S*0.018, S*0.018, hx(0xD9463B))
        // tail
        fillPath(ctx, hx(0x24262B)) { p in
            p.move(to: CGPoint(x: cx + S*0.2, y: cy + S*0.04))
            p.addLine(to: CGPoint(x: cx + S*0.34, y: cy + S*0.1))
            p.addLine(to: CGPoint(x: cx + S*0.22, y: cy + S*0.12))
            p.closeSubpath()
        }
    case "curlew":
        for dx in [-0.03, 0.06] {
            strokeLine(ctx, [CGPoint(x: cx + CGFloat(dx)*S, y: cy - S*0.3),
                             CGPoint(x: cx + CGFloat(dx)*S, y: cy - S*0.12)], hx(0x7A8494), S*0.018)
        }
        fillEllipse(ctx, cx, cy, S*0.22, S*0.14, hx(0x8A7A5E))
        var rr = RNG(sp.seed)
        for _ in 0..<24 {
            let px = cx + CGFloat(rr.range(-0.18, 0.18))*S
            let py = cy + CGFloat(rr.range(-0.1, 0.1))*S
            fillEllipse(ctx, px, py, S*0.016, S*0.008, hx(0x5E4F38, 0.7))
        }
        fillEllipse(ctx, cx - S*0.18, cy + S*0.12, S*0.08, S*0.07, hx(0x8A7A5E))
        // long down-curved bill
        let bill = CGMutablePath()
        bill.move(to: CGPoint(x: cx - S*0.25, y: cy + S*0.11))
        bill.addQuadCurve(to: CGPoint(x: cx - S*0.46, y: cy - S*0.02),
                          control: CGPoint(x: cx - S*0.44, y: cy + S*0.1))
        ctx.setStrokeColor(hx(0x4A4034)); ctx.setLineWidth(S*0.02); ctx.setLineCap(.round)
        ctx.addPath(bill); ctx.strokePath()
        fillEllipse(ctx, cx - S*0.19, cy + S*0.14, S*0.015, S*0.015, hx(0x1B1420))
    case "gull":
        // white gull with grey wings
        fillEllipse(ctx, cx, cy, S*0.24, S*0.15, hx(0xE8E6E0))
        fillPath(ctx, hx(0x9AA4AC)) { p in
            p.move(to: CGPoint(x: cx - S*0.12, y: cy + S*0.05))
            p.addQuadCurve(to: CGPoint(x: cx + S*0.26, y: cy + S*0.02), control: CGPoint(x: cx + S*0.1, y: cy + S*0.16))
            p.addLine(to: CGPoint(x: cx + S*0.16, y: cy - S*0.02))
            p.closeSubpath()
        }
        fillEllipse(ctx, cx - S*0.2, cy + S*0.12, S*0.09, S*0.08, hx(0xE8E6E0))
        strokeLine(ctx, [CGPoint(x: cx - S*0.28, y: cy + S*0.11), CGPoint(x: cx - S*0.38, y: cy + S*0.1)], hx(0xE0B23B), S*0.026)
        fillEllipse(ctx, cx - S*0.36, cy + S*0.095, S*0.012, S*0.02, hx(0xC96A3B))
        fillEllipse(ctx, cx - S*0.22, cy + S*0.15, S*0.016, S*0.016, hx(0x1B1420))
        for dx in [-0.02, 0.06] {
            strokeLine(ctx, [CGPoint(x: cx + CGFloat(dx)*S, y: cy - S*0.26),
                             CGPoint(x: cx + CGFloat(dx)*S, y: cy - S*0.13)], hx(0xE0B23B), S*0.016)
        }
    case "seal":
        // hauled-out harbour seal on a rock
        fillEllipse(ctx, cx, cy - S*0.16, S*0.36, S*0.1, hx(0x3A4150))
        fillPath(ctx, hx(0x8A8C94)) { p in
            p.move(to: CGPoint(x: cx - S*0.34, y: cy - S*0.04))
            p.addQuadCurve(to: CGPoint(x: cx + S*0.2, y: cy + S*0.06), control: CGPoint(x: cx - S*0.05, y: cy + S*0.2))
            p.addQuadCurve(to: CGPoint(x: cx + S*0.38, y: cy - S*0.02), control: CGPoint(x: cx + S*0.32, y: cy + S*0.08))
            p.addQuadCurve(to: CGPoint(x: cx - S*0.34, y: cy - S*0.04), control: CGPoint(x: cx, y: cy - S*0.14))
            p.closeSubpath()
        }
        // head raised
        fillEllipse(ctx, cx - S*0.3, cy + S*0.08, S*0.09, S*0.08, hx(0x8A8C94))
        // tail flippers up
        fillPath(ctx, hx(0x7A7C86)) { p in
            p.move(to: CGPoint(x: cx + S*0.34, y: cy))
            p.addLine(to: CGPoint(x: cx + S*0.46, y: cy + S*0.1))
            p.addLine(to: CGPoint(x: cx + S*0.42, y: cy - S*0.04))
            p.closeSubpath()
        }
        var rr = RNG(sp.seed)
        for _ in 0..<22 {
            let px = cx + CGFloat(rr.range(-0.26, 0.16))*S
            let py = cy + CGFloat(rr.range(-0.06, 0.1))*S
            fillEllipse(ctx, px, py, S*0.012, S*0.012, hx(0x5E606A, 0.7))
        }
        fillEllipse(ctx, cx - S*0.32, cy + S*0.1, S*0.014, S*0.014, hx(0x14161B))
        // whisker dots
        for k in 0..<3 {
            fillEllipse(ctx, cx - S*0.37 + CGFloat(k)*S*0.012, cy + S*0.06, S*0.004, S*0.004, hx(0x3A3C44))
        }
    default:
        break
    }
    _ = r.f()
    grain(ctx, SP, SP, 0.5, sp.seed &+ 900)
    save(ctx, dir, "life_\(sp.id)")
}

// ============================================================================
// GUIDE HEROES — 1500×1140 scene compositions
// ============================================================================

let GW = 1500, GH = 1140
let GWf = CGFloat(GW), GHf = CGFloat(GH)

func guideGround(_ ctx: CGContext, _ top: Int, _ mid: Int, _ bottom: Int) {
    let g = CGGradient(colorsSpace: cs, colors: [hx(bottom), hx(mid), hx(top)] as CFArray, locations: [0, 0.5, 1])!
    ctx.drawLinearGradient(g, start: CGPoint(x: 0, y: 0), end: CGPoint(x: 0, y: GHf), options: [])
}

func drawGuide(_ id: String, _ dir: String) {
    let ctx = makeCtx(GW, GH)
    var r = RNG(UInt64(abs(id.count * 733)) &+ 41)
    switch id {
    case "safety":
        guideGround(ctx, 0x2A4E5E, 0x1C3B4C, 0x0E2432)
        // big tide pool with rope of safety margin — a pool, a figure at safe distance
        fillEllipse(ctx, GWf*0.5, GHf*0.34, GWf*0.3, GHf*0.14, hx(0x1C5B7C))
        fillEllipse(ctx, GWf*0.5, GHf*0.35, GWf*0.26, GHf*0.11, hx(0x2E7D9E))
        fillEllipse(ctx, GWf*0.42, GHf*0.38, GWf*0.07, GHf*0.03, hx(0x8FD1C5, 0.4))
        // rocks around
        for _ in 0..<8 {
            let px = GWf * CGFloat(r.range(0.1, 0.9))
            let py = GHf * CGFloat(r.range(0.2, 0.52))
            fillEllipse(ctx, px, py, CGFloat(r.range(0.03, 0.07))*GWf, CGFloat(r.range(0.015, 0.03))*GHf, hx(0x33424E))
        }
        // watching figure silhouette on high rock
        fillEllipse(ctx, GWf*0.82, GHf*0.6, GWf*0.05, GHf*0.03, hx(0x1B2732))
        fillEllipse(ctx, GWf*0.82, GHf*0.66, GWf*0.012, GHf*0.028, hx(0x14202B))
        fillEllipse(ctx, GWf*0.82, GHf*0.71, GWf*0.008, GHf*0.01, hx(0x14202B))
        // horizon + safe sun
        fillEllipse(ctx, GWf*0.25, GHf*0.78, GWf*0.05, GWf*0.05, hx(0xF3ECD6, 0.9))
    case "kit":
        guideGround(ctx, 0x3A4A56, 0x2A3742, 0x18242E)
        // satchel with items laid out
        let bx = GWf*0.38, by = GHf*0.44
        fillPath(ctx, hx(0x8A6E4A)) { p in
            p.move(to: CGPoint(x: bx - GWf*0.14, y: by - GHf*0.12))
            p.addLine(to: CGPoint(x: bx + GWf*0.14, y: by - GHf*0.12))
            p.addLine(to: CGPoint(x: bx + GWf*0.12, y: by + GHf*0.14))
            p.addLine(to: CGPoint(x: bx - GWf*0.12, y: by + GHf*0.14))
            p.closeSubpath()
        }
        fillPath(ctx, hx(0xA6875E)) { p in
            p.move(to: CGPoint(x: bx - GWf*0.14, y: by + GHf*0.02))
            p.addLine(to: CGPoint(x: bx + GWf*0.14, y: by + GHf*0.02))
            p.addLine(to: CGPoint(x: bx + GWf*0.14, y: by + GHf*0.12))
            p.addLine(to: CGPoint(x: bx - GWf*0.14, y: by + GHf*0.12))
            p.closeSubpath()
        }
        fillEllipse(ctx, bx, by + GHf*0.02, GWf*0.02, GWf*0.02, hx(0xE0A94E))
        // items: jar, torch, boot
        fillEllipse(ctx, GWf*0.66, GHf*0.5, GWf*0.045, GHf*0.075, hx(0x9FCBD8, 0.85))
        fillEllipse(ctx, GWf*0.66, GHf*0.435, GWf*0.047, GHf*0.012, hx(0xC9DDE4))
        fillPath(ctx, hx(0xE0B23B)) { p in
            p.move(to: CGPoint(x: GWf*0.72, y: GHf*0.36))
            p.addLine(to: CGPoint(x: GWf*0.78, y: GHf*0.36))
            p.addLine(to: CGPoint(x: GWf*0.78, y: GHf*0.32))
            p.addLine(to: CGPoint(x: GWf*0.72, y: GHf*0.32))
            p.closeSubpath()
        }
        fillPath(ctx, hx(0x4A5C68)) { p in   // boot
            p.move(to: CGPoint(x: GWf*0.2, y: GHf*0.3))
            p.addLine(to: CGPoint(x: GWf*0.26, y: GHf*0.3))
            p.addLine(to: CGPoint(x: GWf*0.26, y: GHf*0.42))
            p.addLine(to: CGPoint(x: GWf*0.31, y: GHf*0.42))
            p.addLine(to: CGPoint(x: GWf*0.31, y: GHf*0.37))
            p.addLine(to: CGPoint(x: GWf*0.2, y: GHf*0.37))
            p.closeSubpath()
        }
    case "reading":
        guideGround(ctx, 0x3E5E74, 0x2A4356, 0x14232E)
        // beach cross bands: strandlines
        for (t, col) in [(0.55, 0x5E6E5A), (0.44, 0x6E5E48), (0.34, 0x8A7455), (0.22, 0x2E5B6E)] {
            fillPath(ctx, hx(col)) { p in
                p.move(to: CGPoint(x: 0, y: GHf*CGFloat(t)))
                p.addQuadCurve(to: CGPoint(x: GWf, y: GHf*CGFloat(t - 0.05)),
                               control: CGPoint(x: GWf*0.5, y: GHf*CGFloat(t + 0.03)))
                p.addLine(to: CGPoint(x: GWf, y: 0)); p.addLine(to: CGPoint(x: 0, y: 0))
                p.closeSubpath()
            }
        }
        // scattered wrack on the strandline
        for _ in 0..<16 {
            let px = GWf*CGFloat(r.range(0.05, 0.95))
            let py = GHf*CGFloat(r.range(0.4, 0.47))
            fillEllipse(ctx, px, py, CGFloat(r.range(0.008, 0.02))*GWf, CGFloat(r.range(0.004, 0.008))*GHf, hx(0x4A4A2A, 0.85))
        }
        // moon reading the shore
        fillEllipse(ctx, GWf*0.78, GHf*0.8, GWf*0.045, GWf*0.045, hx(0xF3ECD6))
    case "etiquette":
        guideGround(ctx, 0x2E5B54, 0x1F443F, 0x102A28)
        // a pool with a starfish + gentle hand hovering (not touching)
        fillEllipse(ctx, GWf*0.5, GHf*0.4, GWf*0.26, GHf*0.13, hx(0x1C5B6E))
        fillEllipse(ctx, GWf*0.5, GHf*0.41, GWf*0.22, GHf*0.1, hx(0x2E7D8E))
        ctx.addPath(starPath(GWf*0.5, GHf*0.4, GWf*0.06, GWf*0.025, 5, rot: 0.3))
        ctx.setFillColor(hx(0xC96A3F)); ctx.fillPath()
        // hand silhouette above
        fillEllipse(ctx, GWf*0.5, GHf*0.62, GWf*0.06, GHf*0.035, hx(0x18242A))
        for k in 0..<4 {
            let fx = GWf*0.45 + CGFloat(k)*GWf*0.033
            fillEllipse(ctx, fx, GHf*0.585, GWf*0.012, GHf*0.028, hx(0x18242A))
        }
    case "beachcombing":
        guideGround(ctx, 0x4A5568, 0x333D4E, 0x1C2430)
        // flat-lay finds: mermaid's purse, sea glass, shell, driftwood
        // driftwood
        fillPath(ctx, hx(0x6E5E48)) { p in
            p.move(to: CGPoint(x: GWf*0.16, y: GHf*0.6))
            p.addQuadCurve(to: CGPoint(x: GWf*0.5, y: GHf*0.68), control: CGPoint(x: GWf*0.33, y: GHf*0.58))
            p.addLine(to: CGPoint(x: GWf*0.5, y: GHf*0.64))
            p.addQuadCurve(to: CGPoint(x: GWf*0.16, y: GHf*0.56), control: CGPoint(x: GWf*0.33, y: GHf*0.54))
            p.closeSubpath()
        }
        // mermaid's purse
        fillPath(ctx, hx(0x3A342A)) { p in
            p.move(to: CGPoint(x: GWf*0.62, y: GHf*0.52))
            p.addLine(to: CGPoint(x: GWf*0.74, y: GHf*0.52))
            p.addLine(to: CGPoint(x: GWf*0.73, y: GHf*0.38))
            p.addLine(to: CGPoint(x: GWf*0.63, y: GHf*0.38))
            p.closeSubpath()
        }
        for (dx, dy) in [(-0.005, 0.0), (0.125, 0.0), (-0.005, 0.14), (0.125, 0.14)] {
            let sx = GWf*(0.625 + CGFloat(dx)), sy = GHf*(0.38 + CGFloat(dy))
            strokeLine(ctx, [CGPoint(x: sx, y: sy), CGPoint(x: sx + GWf*0.02*(dx < 0.05 ? -1 : 1), y: sy + GHf*0.03*(dy < 0.05 ? -1 : 1))], hx(0x3A342A), GWf*0.006)
        }
        // sea glass pieces
        for (px, py, col) in [(0.3, 0.36, 0x7FD1B8), (0.38, 0.3, 0x9FC8E0), (0.25, 0.28, 0xD9E8DD)] {
            fillEllipse(ctx, GWf*CGFloat(px), GHf*CGFloat(py), GWf*0.025, GWf*0.02, hx(col, 0.9))
        }
        // spiral shell
        // (reuse species helper at smaller scale)
        ctx.saveGState()
        ctx.translateBy(x: GWf*0.55, y: GHf*0.25)
        ctx.scaleBy(x: 0.6, y: 0.6)
        // inline small spiral
        fillEllipse(ctx, 0, 0, GWf*0.06, GWf*0.05, hx(0xD9CDB8))
        ctx.restoreGState()
    case "photo":
        guideGround(ctx, 0xB07A6E, 0x37415F, 0x0E1E33)
        // sunset over mirror-wet sand, camera-frame corners
        fillEllipse(ctx, GWf*0.5, GHf*0.58, GWf*0.06, GWf*0.06, hx(0xF4B24A))
        fillPath(ctx, hx(0x1C3B4C)) { p in
            p.move(to: CGPoint(x: 0, y: GHf*0.5)); p.addLine(to: CGPoint(x: GWf, y: GHf*0.52))
            p.addLine(to: CGPoint(x: GWf, y: 0)); p.addLine(to: CGPoint(x: 0, y: 0)); p.closeSubpath()
        }
        // sun glint column on wet sand
        var yy = GHf*0.48
        var i = 0
        while yy > GHf*0.1 {
            let w = GWf*0.05 * (yy/GHf)
            ctx.setFillColor(hx(0xF4B24A, 0.25 * Double(yy/GHf)))
            ctx.fill(CGRect(x: GWf*0.5 - w/2, y: yy, width: w, height: 4))
            yy -= 22; i += 1
        }
        _ = i
        // frame corners
        ctx.setStrokeColor(hx(0xEAF4F8, 0.85)); ctx.setLineWidth(GWf*0.008); ctx.setLineCap(.round)
        for (fx, fy, sx, sy) in [(0.12, 0.88, 1.0, -1.0), (0.88, 0.88, -1.0, -1.0), (0.12, 0.12, 1.0, 1.0), (0.88, 0.12, -1.0, 1.0)] {
            let px = GWf*CGFloat(fx), py = GHf*CGFloat(fy)
            ctx.move(to: CGPoint(x: px + GWf*0.06*CGFloat(sx), y: py))
            ctx.addLine(to: CGPoint(x: px, y: py))
            ctx.addLine(to: CGPoint(x: px, y: py + GHf*0.06*CGFloat(sy)))
            ctx.strokePath()
        }
    case "planning":
        guideGround(ctx, 0x2A4E5E, 0x1C3B4C, 0x0E2432)
        // a tide curve as a path with waypoint pins
        let p = CGMutablePath()
        var first = true
        var px: CGFloat = 0
        while px <= GWf {
            let t = px / GWf
            let y = GHf*0.45 + GHf*0.18 * sin(t * 2 * .pi * 1.5 + 1)
            if first { p.move(to: CGPoint(x: px, y: y)); first = false } else { p.addLine(to: CGPoint(x: px, y: y)) }
            px += 12
        }
        ctx.setStrokeColor(hx(0x36B7AE)); ctx.setLineWidth(GWf*0.008); ctx.setLineCap(.round)
        ctx.addPath(p); ctx.strokePath()
        // waypoints
        for t in [0.2, 0.47, 0.74] {
            let x = GWf*CGFloat(t)
            let y = GHf*0.45 + GHf*0.18 * sin(CGFloat(t) * 2 * .pi * 1.5 + 1)
            fillEllipse(ctx, x, y, GWf*0.016, GWf*0.016, hx(0xE0A94E))
            strokeLine(ctx, [CGPoint(x: x, y: y + GWf*0.016), CGPoint(x: x, y: y + GWf*0.05)], hx(0xE0A94E), GWf*0.005)
        }
        // moon + sun marking the day
        fillEllipse(ctx, GWf*0.2, GHf*0.8, GWf*0.035, GWf*0.035, hx(0xF3ECD6))
        fillEllipse(ctx, GWf*0.8, GHf*0.8, GWf*0.04, GWf*0.04, hx(0xF4B24A))
    default:
        break
    }
    grain(ctx, GW, GH, 0.5, UInt64(abs(id.count * 977)) &+ 13)
    save(ctx, dir, "guide_\(id)")
}

// ---- main ------------------------------------------------------------------
let args = CommandLine.arguments
let outDir = args.count > 1 ? args[1] : "."
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)
print("Rendering species portraits:")
for sp in speciesList { drawSpecies(sp, outDir) }
print("Rendering guide heroes:")
for g in ["safety", "kit", "reading", "etiquette", "beachcombing", "photo", "planning"] { drawGuide(g, outDir) }
print("done")
