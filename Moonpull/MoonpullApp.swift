import SwiftUI

@main
struct MoonpullApp: App {
    @StateObject private var store = TideStore()

    var body: some Scene {
        WindowGroup {
            Group {
                if !store.onboardingSeen {
                    OnboardingView {
                        withAnimation(.easeInOut(duration: 0.35)) { store.markOnboardingSeen() }
                    }
                    .environmentObject(store)
                    .preferredColorScheme(.light)
                } else {
                    RootView()
                        .environmentObject(store)
                        .preferredColorScheme(.light)
                }
            }
        }
    }
}
