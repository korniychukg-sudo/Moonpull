import SwiftUI

struct MoonpullLaunchVeil: View {
    @State private var swell = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Tide.nightDeep, Tide.night, Tide.sea],
                           startPoint: .top, endPoint: .bottom)
                .edgesIgnoringSafeArea(.all)

            VStack(spacing: 22) {
                ZStack {
                    Circle()
                        .stroke(Tide.teal.opacity(0.35), lineWidth: 2)
                        .frame(width: 92, height: 92)
                        .scaleEffect(swell ? 1.18 : 0.86)
                    Circle()
                        .fill(Tide.moon)
                        .frame(width: 58, height: 58)
                        .scaleEffect(swell ? 1.06 : 0.94)
                }
                .animation(Animation.easeInOut(duration: 1.2).repeatForever(autoreverses: true),
                           value: swell)

                Text("Moonpull")
                    .font(Tide.serif(24, .semibold))
                    .foregroundColor(Tide.foam)
            }
        }
        .onAppear { swell = true }
    }
}
