// Abstract app icon — a pale moon-orb over a deep-sea radial ground with a thin
// tide ring and a couple of sparkles. Opaque RGB, no alpha.
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let cs = CGColorSpaceCreateDeviceRGB()
func rgb(_ r: Double,_ g: Double,_ b: Double,_ a: Double = 1) -> CGColor {
    CGColor(colorSpace: cs, components: [CGFloat(r),CGFloat(g),CGFloat(b),CGFloat(a)])!
}
func hx(_ h: Int,_ a: Double = 1) -> CGColor { rgb(Double((h>>16)&0xff)/255, Double((h>>8)&0xff)/255, Double(h&0xff)/255, a) }

let N = 1024
let ctx = CGContext(data: nil, width: N, height: N, bitsPerComponent: 8, bytesPerRow: 0,
                    space: cs, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
ctx.interpolationQuality = .high
let S = CGFloat(N)

// deep-sea radial background
let bg = CGGradient(colorsSpace: cs, colors: [hx(0x143A54), hx(0x061321)] as CFArray, locations: [0,1])!
ctx.drawRadialGradient(bg, startCenter: CGPoint(x: S*0.5, y: S*0.56), startRadius: 0,
                       endCenter: CGPoint(x: S*0.5, y: S*0.5), endRadius: S*0.72,
                       options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])

let cx = S*0.5, cy = S*0.52

// soft moon glow
let glow = CGGradient(colorsSpace: cs, colors: [hx(0xF3ECD6, 0.55), hx(0xF3ECD6, 0)] as CFArray, locations: [0,1])!
ctx.drawRadialGradient(glow, startCenter: CGPoint(x: cx, y: cy), startRadius: 0,
                       endCenter: CGPoint(x: cx, y: cy), endRadius: S*0.34, options: [])

// thin tide ring around the orb
ctx.setStrokeColor(hx(0x36B7AE, 0.8)); ctx.setLineWidth(S*0.012)
ctx.strokeEllipse(in: CGRect(x: cx - S*0.30, y: cy - S*0.30, width: S*0.60, height: S*0.60))

// moon orb with a gentle shaded gradient
let orbR = S*0.20
let orb = CGGradient(colorsSpace: cs, colors: [hx(0xFBF6E6), hx(0xCFC7AE)] as CFArray, locations: [0,1])!
ctx.saveGState()
ctx.addEllipse(in: CGRect(x: cx-orbR, y: cy-orbR, width: orbR*2, height: orbR*2)); ctx.clip()
ctx.drawRadialGradient(orb, startCenter: CGPoint(x: cx - orbR*0.35, y: cy + orbR*0.35), startRadius: 2,
                       endCenter: CGPoint(x: cx, y: cy), endRadius: orbR*1.5, options: [])
ctx.restoreGState()

// a small gold sweep — a tide crest hugging the lower orb
let crest = CGMutablePath()
crest.move(to: CGPoint(x: cx - orbR*1.1, y: cy - orbR*0.55))
crest.addQuadCurve(to: CGPoint(x: cx + orbR*1.1, y: cy - orbR*0.55),
                   control: CGPoint(x: cx, y: cy - orbR*1.25))
ctx.setStrokeColor(hx(0xE0A94E, 0.9)); ctx.setLineWidth(S*0.02); ctx.setLineCap(.round)
ctx.addPath(crest); ctx.strokePath()

// two small sparkle dots
func dot(_ x: CGFloat,_ y: CGFloat,_ r: CGFloat,_ c: CGColor) {
    ctx.setFillColor(c); ctx.fillEllipse(in: CGRect(x: x-r, y: y-r, width: r*2, height: r*2))
}
dot(cx + S*0.24, cy + S*0.20, S*0.014, hx(0xE0A94E))
dot(cx - S*0.22, cy - S*0.20, S*0.010, hx(0x9DB8CA))
dot(cx + S*0.19, cy - S*0.24, S*0.008, hx(0xF3ECD6))

// export opaque PNG
let outDir = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "."
let url = URL(fileURLWithPath: outDir).appendingPathComponent("AppIcon-1024.png")
if let img = ctx.makeImage(),
   let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) {
    CGImageDestinationAddImage(dest, img, nil)
    CGImageDestinationFinalize(dest)
    print("wrote \(url.path)")
}
