import SwiftUI

// Moonpull — a deep, moonlit ocean palette. All custom colors so the app
// looks identical regardless of the device's light/dark setting.
enum Tide {
    static let night      = Color(hex: 0x0A1E30)   // deep sea night
    static let nightDeep  = Color(hex: 0x061321)
    static let sea        = Color(hex: 0x123A54)
    static let seaLight   = Color(hex: 0x1C5B7C)
    static let card       = Color(hex: 0x102A3F)
    static let cardSoft   = Color(hex: 0x16344B)
    static let foam       = Color(hex: 0xEAF4F8)   // near-white text
    static let text       = Color(hex: 0xEAF4F8)
    static let textSoft   = Color(hex: 0x9DB8CA)
    static let textFaint  = Color(hex: 0x6E8C9F)
    static let moon       = Color(hex: 0xF3ECD6)   // pale moonlight
    static let sun        = Color(hex: 0xF4B24A)   // warm sun
    static let teal       = Color(hex: 0x36B7AE)   // living teal accent
    static let tealDeep   = Color(hex: 0x268A83)
    static let primary    = Color(hex: 0x2E93B8)   // action blue
    static let primaryDeep = Color(hex: 0x1F6F8E)
    static let gold       = Color(hex: 0xE0A94E)
    static let coral      = Color(hex: 0xE06B5A)   // low-tide / warning
    static let line       = Color(hex: 0x244B63)
    static let shadow     = Color.black.opacity(0.35)

    static func title(_ s: CGFloat) -> Font { .system(size: s, weight: .bold, design: .serif) }
    static func serif(_ s: CGFloat, _ w: Font.Weight = .regular) -> Font { .system(size: s, weight: w, design: .serif) }
    static func rounded(_ s: CGFloat, _ w: Font.Weight = .regular) -> Font { .system(size: s, weight: w, design: .rounded) }
    static func mono(_ s: CGFloat, _ w: Font.Weight = .regular) -> Font { .system(size: s, weight: w, design: .monospaced) }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xff) / 255,
                  green: Double((hex >> 8) & 0xff) / 255,
                  blue: Double(hex & 0xff) / 255,
                  opacity: 1)
    }
}

// The app's standard background wash — a soft vertical deep-sea gradient.
struct TideBackground: View {
    var body: some View {
        LinearGradient(colors: [Tide.night, Tide.nightDeep],
                       startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}

// A soft rounded card container reused across the app.
struct TideCard<Content: View>: View {
    var padding: CGFloat = 16
    var fill: Color = Tide.card
    @ViewBuilder var content: () -> Content
    var body: some View {
        content()
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(fill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Tide.line, lineWidth: 1)
            )
            .shadow(color: Tide.shadow, radius: 12, x: 0, y: 8)
    }
}

// Primary pill button.
struct TideButtonStyle: ButtonStyle {
    var fill: Color = Tide.primary
    var textColor: Color = .white
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Tide.rounded(17, .semibold))
            .foregroundColor(textColor)
            .padding(.vertical, 14)
            .padding(.horizontal, 26)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous).fill(fill)
            )
            .opacity(configuration.isPressed ? 0.82 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

// Themed toggle (no dependence on system tint).
struct TideToggle: View {
    @Binding var isOn: Bool
    var body: some View {
        Button(action: { withAnimation(.spring(response: 0.28, dampingFraction: 0.7)) { isOn.toggle() } }) {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule().fill(isOn ? Tide.teal : Tide.line)
                    .frame(width: 48, height: 28)
                Circle().fill(Color.white)
                    .frame(width: 22, height: 22)
                    .shadow(color: .black.opacity(0.25), radius: 2, x: 0, y: 1)
                    .padding(3)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// Centers scroll content at a readable width on wide (iPad) layouts.
// On iPhone the frame cap is never reached, so behavior is unchanged.
struct ContentColumn<Content: View>: View {
    @ViewBuilder var content: () -> Content
    var body: some View {
        HStack(spacing: 0) {
            Spacer(minLength: 0)
            content().frame(maxWidth: 760)
            Spacer(minLength: 0)
        }
    }
}

// Small helper — a soft section header used across tabs.
struct SectionLabel: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(Tide.rounded(12, .bold))
            .foregroundColor(Tide.textFaint)
            .tracking(1.2)
    }
}

// Haptics helper, gated by the store's setting.
enum Haptics {
    static func tap(_ on: Bool, style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        guard on else { return }
        let g = UIImpactFeedbackGenerator(style: style); g.impactOccurred()
    }
    static func success(_ on: Bool) {
        guard on else { return }
        let g = UINotificationFeedbackGenerator(); g.notificationOccurred(.success)
    }
}
