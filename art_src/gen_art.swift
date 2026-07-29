// Moonpull — original illustration generator.
// Renders opaque RGB PNGs (no alpha) via CoreGraphics/ImageIO.
// Build:  swiftc -O gen_art.swift -o gen_art && ./gen_art <outDir>
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// ---- deterministic RNG -----------------------------------------------------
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
    let r = lerp(Double((h1>>16)&0xff), Double((h2>>16)&0xff), t)
    let g = lerp(Double((h1>>8)&0xff), Double((h2>>8)&0xff), t)
    let b = lerp(Double(h1&0xff), Double(h2&0xff), t)
    return rgb(r/255,g/255,b/255,a)
}

let W = 1500, H = 1140
let FW = CGFloat(W), FH = CGFloat(H)

func newCtx() -> CGContext {
    let c = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0,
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

func vgrad(_ ctx: CGContext, _ colors: [CGColor], _ locs: [CGFloat], _ rect: CGRect) {
    let g = CGGradient(colorsSpace: cs, colors: colors as CFArray, locations: locs)!
    ctx.saveGState(); ctx.clip(to: rect)
    ctx.drawLinearGradient(g, start: CGPoint(x: 0, y: rect.maxY), end: CGPoint(x: 0, y: rect.minY), options: [])
    ctx.restoreGState()
}

// grain to add texture and defeat flat-PNG compression
func grain(_ ctx: CGContext, _ amount: Double, _ seed: UInt64) {
    var r = RNG(seed)
    let cell = 3
    var y = 0
    while y < H {
        var x = 0
        while x < W {
            let n = (r.f() - 0.5) * amount
            ctx.setFillColor(rgb(0.5+n,0.5+n,0.55+n, 0.05))
            ctx.fill(CGRect(x: x, y: y, width: cell, height: cell))
            x += cell
        }
        y += cell
    }
}

func stars(_ ctx: CGContext, _ count: Int, _ maxY: CGFloat, _ seed: UInt64) {
    var r = RNG(seed)
    for _ in 0..<count {
        let x = r.range(0, Double(W))
        let y = r.range(Double(maxY), Double(H))
        let s = r.range(0.6, 2.6)
        let b = r.range(0.5, 1.0)
        ctx.setFillColor(rgb(b,b,b*0.95, r.range(0.3,0.9)))
        ctx.fillEllipse(in: CGRect(x: x, y: y, width: s, height: s))
    }
}

// soft round body (moon/sun) with glow
func body(_ ctx: CGContext, _ cx: CGFloat, _ cy: CGFloat, _ rad: CGFloat, _ core: CGColor, _ glow: CGColor) {
    let g = CGGradient(colorsSpace: cs, colors: [glow, rgb(0,0,0,0)] as CFArray, locations: [0,1])!
    ctx.drawRadialGradient(g, startCenter: CGPoint(x: cx, y: cy), startRadius: 0,
                           endCenter: CGPoint(x: cx, y: cy), endRadius: rad*3.4, options: [])
    ctx.setFillColor(core)
    ctx.fillEllipse(in: CGRect(x: cx-rad, y: cy-rad, width: rad*2, height: rad*2))
}

// a ridge silhouette from left to right at a given base height
func ridge(_ ctx: CGContext, _ baseY: CGFloat, _ amp: CGFloat, _ color: CGColor, _ seed: UInt64, jag: Double = 0.5) {
    var r = RNG(seed)
    let p = CGMutablePath()
    p.move(to: CGPoint(x: 0, y: 0))
    p.addLine(to: CGPoint(x: 0, y: baseY))
    var x: CGFloat = 0
    let step: CGFloat = 40
    var y = baseY
    while x <= FW {
        y = baseY + CGFloat(r.range(-Double(amp), Double(amp))) * CGFloat(jag)
        p.addLine(to: CGPoint(x: x, y: y))
        x += step
    }
    p.addLine(to: CGPoint(x: FW, y: 0))
    p.closeSubpath()
    ctx.setFillColor(color); ctx.addPath(p); ctx.fillPath()
}

// sea with horizontal shimmer lines + a glint column under a light source
func sea(_ ctx: CGContext, _ topY: CGFloat, _ deep: Int, _ light: Int, _ glintX: CGFloat, _ seed: UInt64) {
    vgrad(ctx, [hx(deep), mixHex(deep, light, 0.55)], [0,1], CGRect(x: 0, y: 0, width: FW, height: topY))
    var r = RNG(seed)
    var y: CGFloat = 12
    while y < topY {
        let a = 0.05 + 0.10 * r.f()
        let h = 1.5 + 2.5 * r.f()
        ctx.setFillColor(mixHex(deep, light, 0.5, a))
        ctx.fill(CGRect(x: 0, y: y, width: FW, height: h))
        y += CGFloat(6 + 10 * r.f())
    }
    // glint column
    var yy: CGFloat = 6
    while yy < topY {
        let w = CGFloat(6 + 40 * r.f()) * (1 - yy/topY)
        let a = 0.10 * (1 - yy/topY)
        ctx.setFillColor(hx(light, Double(a)))
        ctx.fill(CGRect(x: glintX - w/2, y: yy, width: w, height: 3))
        yy += CGFloat(8 + 6 * r.f())
    }
}

func clouds(_ ctx: CGContext, _ count: Int, _ minY: CGFloat, _ color: CGColor, _ seed: UInt64) {
    var r = RNG(seed)
    let comps = color.components ?? [1,1,1,1]
    let cr = Double(comps[0]), cg = Double(comps[1]), cb = Double(comps[2])
    for _ in 0..<count {
        let cx = r.range(0, Double(W))
        let cy = r.range(Double(minY), Double(H)-40)
        let w = r.range(180, 460), h = r.range(24, 60)
        let a = r.range(0.05, 0.16)
        ctx.setFillColor(rgb(cr, cg, cb, a))
        let blobs = r.int(3,5)
        for _ in 0..<blobs {
            let bx = cx + r.range(-w/2, w/2)
            let bh = h * r.range(0.6,1.2)
            ctx.fillEllipse(in: CGRect(x: bx, y: cy, width: r.range(w*0.4,w*0.7), height: bh))
        }
    }
}

// ---- coast definitions -----------------------------------------------------
enum Mode { case night, dusk, dawn, day }
struct CoastArt { let id: String; let mode: Mode; let deep: Int; let light: Int; let seed: UInt64 }

let coasts: [CoastArt] = [
    CoastArt(id: "coast_fundy", mode: .dusk, deep: 0x123A54, light: 0xE0A94E, seed: 11),
    CoastArt(id: "coast_montsaintmichel", mode: .dawn, deep: 0x244B63, light: 0xF0C77A, seed: 22),
    CoastArt(id: "coast_severn", mode: .day, deep: 0x1C5B7C, light: 0xBFE3EA, seed: 33),
    CoastArt(id: "coast_ungava", mode: .night, deep: 0x0A2436, light: 0xC7D6E0, seed: 44),
    CoastArt(id: "coast_cookinlet", mode: .dusk, deep: 0x2A4A5A, light: 0xD9C39A, seed: 55),
    CoastArt(id: "coast_gallegos", mode: .day, deep: 0x1F5E6E, light: 0xCFE7E0, seed: 66),
    CoastArt(id: "coast_incheon", mode: .dawn, deep: 0x3A4A66, light: 0xE7B98C, seed: 77),
    CoastArt(id: "coast_khambhat", mode: .day, deep: 0x2E6E74, light: 0xF2D9A0, seed: 88),
    CoastArt(id: "coast_kingsound", mode: .dusk, deep: 0x244057, light: 0xE68A5C, seed: 99),
    CoastArt(id: "coast_qiantang", mode: .day, deep: 0x356B6E, light: 0xC9E4D6, seed: 111),
    CoastArt(id: "coast_puget", mode: .dawn, deep: 0x2A4E5E, light: 0xB7D3D8, seed: 122),
    CoastArt(id: "coast_capecod", mode: .day, deep: 0x1E5A78, light: 0xCDE8EE, seed: 133),
    CoastArt(id: "coast_sfbay", mode: .dusk, deep: 0x2C4664, light: 0xE7A15A, seed: 144),
    CoastArt(id: "coast_hoek", mode: .day, deep: 0x33627A, light: 0xC3DCE2, seed: 155),
    CoastArt(id: "coast_sydney", mode: .day, deep: 0x1C6E86, light: 0xCFEAF0, seed: 166),
    CoastArt(id: "coast_wellington", mode: .dawn, deep: 0x315A6E, light: 0xC9D9DA, seed: 177),
    CoastArt(id: "coast_venice", mode: .dusk, deep: 0x3A4A64, light: 0xE6C77A, seed: 188),
    CoastArt(id: "coast_galveston", mode: .day, deep: 0x2E7080, light: 0xDDEBD6, seed: 199),
    CoastArt(id: "coast_karumba", mode: .dusk, deep: 0x2A5560, light: 0xE89A4C, seed: 211),
    CoastArt(id: "coast_doson", mode: .dawn, deep: 0x33566E, light: 0xE7B07C, seed: 222),
]

func skyColors(_ m: Mode) -> (Int, Int, Int) {
    switch m {
    case .night: return (0x05101E, 0x0B1D30, 0x123047)
    case .dusk:  return (0x0B1B2E, 0x2A2E4A, 0x6E3F52)
    case .dawn:  return (0x0E1E33, 0x37415F, 0xB07A6E)
    case .day:   return (0x0E2A44, 0x1E5378, 0x5FA6C0)
    }
}

func drawCoast(_ c: CoastArt, _ dir: String) {
    let ctx = newCtx()
    let (top, mid, bot) = skyColors(c.mode)
    let horizonY = FH * 0.46
    // sky
    vgrad(ctx, [hx(bot), hx(mid), hx(top)], [0, 0.5, 1],
          CGRect(x: 0, y: horizonY, width: FW, height: FH - horizonY))
    if c.mode == .night || c.mode == .dusk { stars(ctx, c.mode == .night ? 260 : 150, horizonY + 40, c.seed &+ 7) }
    // celestial body
    var r = RNG(c.seed)
    let bx = CGFloat(r.range(0.25, 0.75)) * FW
    let by = horizonY + CGFloat(r.range(0.22, 0.42)) * (FH - horizonY)
    switch c.mode {
    case .day:
        body(ctx, bx, by, 66, hx(0xFFF3D2), hx(0xFDE7A6, 0.5))
    case .dawn, .dusk:
        body(ctx, bx, by, 78, hx(c.light), hx(c.light, 0.45))
    case .night:
        body(ctx, bx, by, 62, hx(0xF3ECD6), hx(0xF3ECD6, 0.4))
    }
    clouds(ctx, 5, horizonY + 30, hx(c.light), c.seed &+ 3)
    // distant ridges
    ridge(ctx, horizonY + 70, 46, mixHex(top, 0x000000, 0.35), c.seed &+ 21, jag: 0.7)
    ridge(ctx, horizonY + 24, 34, mixHex(top, 0x000000, 0.55), c.seed &+ 22, jag: 0.6)
    // sea
    sea(ctx, horizonY, c.deep, c.light, bx, c.seed &+ 31)
    // foreground shore — a dark sweeping headland bottom-corner
    let p = CGMutablePath()
    let side = r.f() > 0.5
    if side {
        p.move(to: CGPoint(x: FW, y: 0)); p.addLine(to: CGPoint(x: FW, y: horizonY*0.9))
        p.addCurve(to: CGPoint(x: FW*0.45, y: 0),
                   control1: CGPoint(x: FW*0.8, y: horizonY*0.5), control2: CGPoint(x: FW*0.7, y: 0))
    } else {
        p.move(to: CGPoint(x: 0, y: 0)); p.addLine(to: CGPoint(x: 0, y: horizonY*0.9))
        p.addCurve(to: CGPoint(x: FW*0.55, y: 0),
                   control1: CGPoint(x: FW*0.2, y: horizonY*0.5), control2: CGPoint(x: FW*0.3, y: 0))
    }
    p.closeSubpath()
    ctx.setFillColor(mixHex(c.deep, 0x000000, 0.6)); ctx.addPath(p); ctx.fillPath()
    // wet-sand sheen band just above 0
    vgrad(ctx, [mixHex(c.deep, c.light, 0.3), hx(c.deep, 0)], [0,1], CGRect(x: 0, y: 0, width: FW, height: 90))
    grain(ctx, 0.5, c.seed &+ 900)
    save(ctx, dir, c.id)
}

// ---- learn illustrations ---------------------------------------------------
struct LearnArt { let id: String; let motif: String; let deep: Int; let light: Int; let seed: UInt64 }
let learns: [LearnArt] = [
    LearnArt(id: "learn_twobulges", motif: "bulges", deep: 0x0B1D30, light: 0xF3ECD6, seed: 301),
    LearnArt(id: "learn_springneap", motif: "align", deep: 0x0E1E33, light: 0xE0A94E, seed: 302),
    LearnArt(id: "learn_tidalday", motif: "clock", deep: 0x102A3F, light: 0x36B7AE, seed: 303),
    LearnArt(id: "learn_range", motif: "range", deep: 0x123A54, light: 0xE0A94E, seed: 304),
    LearnArt(id: "learn_bore", motif: "wave", deep: 0x134A4A, light: 0xC9E4D6, seed: 305),
    LearnArt(id: "learn_currents", motif: "wave", deep: 0x123A54, light: 0xE06B5A, seed: 306),
    LearnArt(id: "learn_kingtides", motif: "bulges", deep: 0x0B1B2E, light: 0xF0C77A, seed: 307),
    LearnArt(id: "learn_intertidal", motif: "range", deep: 0x14523F, light: 0x8FD1B0, seed: 308),
    LearnArt(id: "learn_phases", motif: "phases", deep: 0x0A1E30, light: 0xF3ECD6, seed: 309),
    LearnArt(id: "learn_energy", motif: "clock", deep: 0x123A54, light: 0x36B7AE, seed: 310),
    LearnArt(id: "learn_spin", motif: "align", deep: 0x0E1E33, light: 0xE0A94E, seed: 311),
    LearnArt(id: "learn_amphidromic", motif: "spiral", deep: 0x102A3F, light: 0x36B7AE, seed: 312),
    LearnArt(id: "learn_types", motif: "wave", deep: 0x1C5B7C, light: 0xCFEAF0, seed: 313),
    LearnArt(id: "learn_reading", motif: "clock", deep: 0x123A54, light: 0xE0A94E, seed: 314),
    LearnArt(id: "learn_perigee", motif: "phases", deep: 0x0B1B2E, light: 0xF0C77A, seed: 315),
    LearnArt(id: "learn_solartide", motif: "align", deep: 0x0E1E33, light: 0xF4B24A, seed: 316),
    LearnArt(id: "learn_friction", motif: "spiral", deep: 0x102A3F, light: 0x36B7AE, seed: 317),
    LearnArt(id: "learn_safety", motif: "wave", deep: 0x134A4A, light: 0xE06B5A, seed: 318),
]

func bgWash(_ ctx: CGContext, _ deep: Int) {
    vgrad(ctx, [mixHex(deep, 0x000000, 0.35), hx(deep), mixHex(deep, 0x1C5B7C, 0.4)], [0,0.5,1],
          CGRect(x: 0, y: 0, width: FW, height: FH))
}

func drawEarthBulges(_ ctx: CGContext, _ cx: CGFloat, _ cy: CGFloat, _ er: CGFloat, _ deep: Int, _ light: Int, _ ang: Double) {
    // ocean ellipse
    ctx.saveGState()
    ctx.translateBy(x: cx, y: cy); ctx.rotate(by: CGFloat(ang))
    let g = CGGradient(colorsSpace: cs, colors: [hx(light, 0.45), hx(light, 0.08)] as CFArray, locations: [0,1])!
    ctx.saveGState()
    ctx.scaleBy(x: 1.32, y: 0.86)
    ctx.addEllipse(in: CGRect(x: -er, y: -er, width: er*2, height: er*2)); ctx.clip()
    ctx.drawRadialGradient(g, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: er*1.4, options: [])
    ctx.restoreGState()
    ctx.restoreGState()
    // earth
    let ge = CGGradient(colorsSpace: cs, colors: [hx(0x1C5B7C), hx(deep)] as CFArray, locations: [0,1])!
    ctx.saveGState()
    ctx.addEllipse(in: CGRect(x: cx-er, y: cy-er, width: er*2, height: er*2)); ctx.clip()
    ctx.drawRadialGradient(ge, startCenter: CGPoint(x: cx-er*0.3, y: cy+er*0.3), startRadius: 2,
                           endCenter: CGPoint(x: cx, y: cy), endRadius: er*1.5, options: [])
    ctx.restoreGState()
    ctx.setStrokeColor(hx(0x36B7AE, 0.6)); ctx.setLineWidth(3)
    ctx.strokeEllipse(in: CGRect(x: cx-er, y: cy-er, width: er*2, height: er*2))
}

func drawLearn(_ l: LearnArt, _ dir: String) {
    let ctx = newCtx()
    bgWash(ctx, l.deep)
    stars(ctx, 140, 0, l.seed &+ 5)
    let cx = FW*0.5, cy = FH*0.52
    var r = RNG(l.seed)
    switch l.motif {
    case "bulges":
        let ang = -0.5
        drawEarthBulges(ctx, cx, cy, 210, l.deep, l.light, ang)
        // moon
        body(ctx, cx + CGFloat(cos(ang))*430, cy + CGFloat(sin(ang))*430, 54, hx(0xF3ECD6), hx(0xF3ECD6,0.4))
    case "align":
        drawEarthBulges(ctx, cx, cy, 170, l.deep, l.light, 0)
        body(ctx, cx + 360, cy, 46, hx(0xF3ECD6), hx(0xF3ECD6,0.4))       // moon
        body(ctx, cx - 470, cy, 78, hx(0xFFE9A8), hx(l.light,0.5))        // sun opposite
        ctx.setStrokeColor(hx(l.light,0.4)); ctx.setLineWidth(3)
        ctx.setLineDash(phase: 0, lengths: [14,12])
        ctx.move(to: CGPoint(x: cx-470, y: cy)); ctx.addLine(to: CGPoint(x: cx+360, y: cy)); ctx.strokePath()
        ctx.setLineDash(phase: 0, lengths: [])
    case "clock":
        ctx.setStrokeColor(hx(l.light, 0.9)); ctx.setLineWidth(10)
        ctx.strokeEllipse(in: CGRect(x: cx-220, y: cy-220, width: 440, height: 440))
        for i in 0..<12 {
            let a = Double(i)/12 * 2 * .pi
            let x1 = cx + CGFloat(cos(a))*200, y1 = cy + CGFloat(sin(a))*200
            let x2 = cx + CGFloat(cos(a))*220, y2 = cy + CGFloat(sin(a))*220
            ctx.setStrokeColor(hx(l.light, 0.6)); ctx.setLineWidth(5)
            ctx.move(to: CGPoint(x: x1, y: y1)); ctx.addLine(to: CGPoint(x: x2, y: y2)); ctx.strokePath()
        }
        ctx.setStrokeColor(hx(0xF3ECD6, 0.95)); ctx.setLineWidth(9)
        ctx.move(to: CGPoint(x: cx, y: cy)); ctx.addLine(to: CGPoint(x: cx+120, y: cy+90)); ctx.strokePath()
        ctx.setFillColor(hx(0xF3ECD6)); ctx.fillEllipse(in: CGRect(x: cx-12, y: cy-12, width: 24, height: 24))
    case "range":
        // tall vs short columns of water
        let baseY = FH*0.28
        for (i, hh) in [0.55, 0.22, 0.7, 0.35].enumerated() {
            let x = FW * (0.2 + Double(i)*0.18)
            let colH = CGFloat(hh) * FH * 0.5
            vgrad(ctx, [hx(l.light, 0.7), hx(l.deep, 0.2)], [0,1],
                  CGRect(x: CGFloat(x)-70, y: baseY, width: 140, height: colH))
            ctx.setStrokeColor(hx(l.light,0.5)); ctx.setLineWidth(3)
            ctx.stroke(CGRect(x: CGFloat(x)-70, y: baseY, width: 140, height: colH))
        }
        ctx.setFillColor(hx(l.deep)); ctx.fill(CGRect(x: 0, y: 0, width: FW, height: baseY))
    case "wave":
        for row in 0..<5 {
            let baseY = FH * (0.3 + Double(row)*0.12)
            let p = CGMutablePath(); p.move(to: CGPoint(x: 0, y: baseY))
            var x: CGFloat = 0
            while x <= FW {
                let y = baseY + 40 * CGFloat(sin(Double(x)/140 + Double(row)))
                p.addLine(to: CGPoint(x: x, y: y)); x += 12
            }
            ctx.setStrokeColor(hx(l.light, 0.7 - Double(row)*0.1)); ctx.setLineWidth(CGFloat(9 - row))
            ctx.addPath(p); ctx.strokePath()
        }
    case "phases":
        let n = 7
        for i in 0..<n {
            let x = FW * (0.14 + Double(i)/Double(n-1)*0.72)
            let rad: CGFloat = 62
            ctx.setFillColor(hx(0x1A2A3A)); ctx.fillEllipse(in: CGRect(x: x-rad, y: cy-rad, width: rad*2, height: rad*2))
            let lit = Double(i)/Double(n-1)
            ctx.saveGState()
            ctx.addEllipse(in: CGRect(x: x-rad, y: cy-rad, width: rad*2, height: rad*2)); ctx.clip()
            ctx.setFillColor(hx(0xF3ECD6))
            let off = CGFloat((lit-0.5)*2) * rad*2
            ctx.fillEllipse(in: CGRect(x: x-rad+off, y: cy-rad, width: rad*2, height: rad*2))
            ctx.restoreGState()
        }
    case "spiral":
        ctx.setStrokeColor(hx(l.light, 0.8))
        for k in 0..<3 {
            ctx.setLineWidth(CGFloat(8 - k*2))
            let p = CGMutablePath()
            var a = 0.0; var first = true
            while a < 6 * .pi {
                let rad = 20 + a*26 + Double(k)*18
                let x = cx + CGFloat(cos(a + Double(k)))*CGFloat(rad)
                let y = cy + CGFloat(sin(a + Double(k)))*CGFloat(rad)
                if first { p.move(to: CGPoint(x: x, y: y)); first = false } else { p.addLine(to: CGPoint(x: x, y: y)) }
                a += 0.12
            }
            ctx.addPath(p); ctx.strokePath()
        }
        ctx.setFillColor(hx(0xF3ECD6)); ctx.fillEllipse(in: CGRect(x: cx-14, y: cy-14, width: 28, height: 28))
    default:
        break
    }
    _ = r.f()
    grain(ctx, 0.5, l.seed &+ 700)
    save(ctx, dir, l.id)
}

// ---- main ------------------------------------------------------------------
let args = CommandLine.arguments
let outDir = args.count > 1 ? args[1] : "."
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)
print("Rendering coasts:")
for c in coasts { drawCoast(c, outDir) }
print("Rendering learn cards:")
for l in learns { drawLearn(l, outDir) }
print("done")
