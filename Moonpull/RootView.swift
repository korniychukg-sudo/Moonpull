import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: TideStore
    @State private var tab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            TideBackground()
            VStack(spacing: 0) {
                Group {
                    switch tab {
                    case 0: NavigationView { TodayView() }.navigationViewStyle(StackNavigationViewStyle())
                    case 1: NavigationView { ModelView() }.navigationViewStyle(StackNavigationViewStyle())
                    case 2: NavigationView { CoastsView() }.navigationViewStyle(StackNavigationViewStyle())
                    case 3: NavigationView { LearnView() }.navigationViewStyle(StackNavigationViewStyle())
                    default: NavigationView { MoreView() }.navigationViewStyle(StackNavigationViewStyle())
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                tabBar
            }

            if let badge = store.freshBadge {
                BadgeToast(badge: badge)
                    .id(badge.id)   // a new badge restarts the toast (and its timer)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .onAppear {
                        let shownID = badge.id
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
                            // only dismiss if this badge is still the one on screen
                            if store.freshBadge?.id == shownID {
                                withAnimation(.easeInOut(duration: 0.3)) { store.clearFreshBadge() }
                            }
                        }
                    }
                    .zIndex(10)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: store.freshBadge?.id)
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            tabButton(0, "Today", AnyView(HomeWaveIcon(size: 24, color: tint(0))))
            tabButton(1, "Machine", AnyView(ModelIcon(size: 24, color: tint(1))))
            tabButton(2, "Coasts", AnyView(WavesIcon(size: 24, color: tint(2))))
            tabButton(3, "Discover", AnyView(BookIcon(size: 24, color: tint(3))))
            tabButton(4, "More", AnyView(MoreDotsIcon(size: 24, color: tint(4))))
        }
        .padding(.top, 9)
        .padding(.bottom, 4)
        .background(
            Tide.card
                .overlay(Rectangle().fill(Tide.line).frame(height: 1), alignment: .top)
                .edgesIgnoringSafeArea(.bottom)
        )
    }

    private func tint(_ i: Int) -> Color { tab == i ? Tide.teal : Tide.textFaint }

    private func tabButton(_ i: Int, _ label: String, _ icon: AnyView) -> some View {
        Button(action: { withAnimation(.easeOut(duration: 0.2)) { tab = i } }) {
            VStack(spacing: 4) {
                icon.frame(height: 26)
                Text(label).font(Tide.rounded(11, .semibold)).foregroundColor(tint(i))
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct BadgeToast: View {
    let badge: Badge
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(Tide.gold.opacity(0.2)).frame(width: 44, height: 44)
                StarGlyph(size: 24, color: Tide.gold)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Badge earned").font(Tide.rounded(11, .bold)).foregroundColor(Tide.gold).tracking(1)
                Text(badge.name).font(Tide.rounded(16, .bold)).foregroundColor(Tide.foam)
                Text(badge.detail).font(Tide.rounded(12)).foregroundColor(Tide.textSoft)
                    .lineLimit(2).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Tide.cardSoft))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Tide.gold.opacity(0.5), lineWidth: 1))
        .shadow(color: .black.opacity(0.4), radius: 14, y: 6)
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .frame(maxHeight: .infinity, alignment: .top)
    }
}
