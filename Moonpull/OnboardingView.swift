import SwiftUI

struct OnboardingView: View {
    var onDone: () -> Void
    @State private var page = 0
    @State private var wave: CGFloat = 0

    private let pages: [(String, String)] = [
        ("Feel the pull of the Moon",
         "Moonpull is a hands-on model of why the sea rises and falls. Drag the Moon around Earth and watch two great bulges of ocean follow it."),
        ("Line up the Sun",
         "Bring the Sun into line for towering spring tides, or set it crosswise for gentle neaps. See the fortnightly rhythm with your own hands."),
        ("Tides around the world",
         "Visit twenty real coasts — from the giant Bay of Fundy to a one-a-day diurnal gulf — and see where each stands in its cycle right now."),
        ("Learn as you explore",
         "Illustrated cards, a tide quiz, and a personal profile turn the whole ocean into something you can read at a glance.")
    ]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Tide.night, Tide.nightDeep], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 12)
                artwork
                    .frame(height: 260)
                Spacer(minLength: 8)

                VStack(spacing: 14) {
                    Text(pages[page].0)
                        .font(Tide.serif(26, .bold))
                        .foregroundColor(Tide.foam)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(pages[page].1)
                        .font(Tide.rounded(15))
                        .foregroundColor(Tide.textSoft)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 8)
                }
                .padding(.horizontal, 28)
                .frame(minHeight: 150, alignment: .top)

                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { i in
                        Capsule()
                            .fill(i == page ? Tide.teal : Tide.line)
                            .frame(width: i == page ? 22 : 8, height: 8)
                            .animation(.easeOut(duration: 0.2), value: page)
                    }
                }
                .padding(.top, 18)

                Spacer(minLength: 12)

                Button(action: advance) {
                    Text(page < pages.count - 1 ? "Next" : "Begin")
                }
                .buttonStyle(TideButtonStyle(fill: Tide.primary))
                .padding(.horizontal, 30)

                Button(action: onDone) {
                    Text("Skip")
                        .font(Tide.rounded(14, .medium))
                        .foregroundColor(Tide.textFaint)
                }
                .padding(.top, 12)
                .padding(.bottom, 18)
                .opacity(page < pages.count - 1 ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) { wave = 1 }
        }
    }

    private func advance() {
        if page < pages.count - 1 { withAnimation(.easeInOut(duration: 0.3)) { page += 1 } }
        else { onDone() }
    }

    @ViewBuilder private var artwork: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height)
            ZStack {
                // earth with tidal bulge + moon, a static mini preview of the model
                Canvas { ctx, size in
                    let c = CGPoint(x: size.width/2, y: size.height/2)
                    let r = s * 0.20
                    // ocean bulge ellipse toward moon (upper-right)
                    let ang = -0.6
                    ctx.drawLayer { layer in
                        layer.translateBy(x: c.x, y: c.y)
                        layer.rotate(by: Angle(radians: ang))
                        let er = r * 1.28, eh = r * 0.86
                        let ellipse = Path(ellipseIn: CGRect(x: -er, y: -eh, width: er*2, height: eh*2))
                        layer.fill(ellipse, with: .color(Tide.seaLight.opacity(0.55)))
                    }
                    // earth
                    let globe = Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r*2, height: r*2))
                    ctx.fill(globe, with: .radialGradient(
                        Gradient(colors: [Tide.sea, Tide.night]),
                        center: CGPoint(x: c.x - r*0.3, y: c.y - r*0.3), startRadius: 2, endRadius: r*1.6))
                    ctx.stroke(globe, with: .color(Tide.teal.opacity(0.5)), lineWidth: 1.5)
                    // moon
                    let mp = CGPoint(x: c.x + CGFloat(cos(ang))*r*2.6, y: c.y + CGFloat(sin(ang))*r*2.6)
                    let mr = s*0.06
                    ctx.fill(Path(ellipseIn: CGRect(x: mp.x-mr, y: mp.y-mr, width: mr*2, height: mr*2)),
                             with: .color(Tide.moon))
                }
            }
        }
    }
}
