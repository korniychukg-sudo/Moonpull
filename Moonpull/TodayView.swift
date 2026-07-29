import SwiftUI
import Combine

struct TodayView: View {
    @EnvironmentObject var store: TideStore
    @State private var now = Date()
    @State private var showLog = false
    private let clock = Timer.publish(every: 20, on: .main, in: .common).autoconnect()

    private var coast: Coast {
        if let id = store.homeCoastID { return CoastCatalog.by(id: id) }
        return CoastCatalog.ofTheDay(now)
    }

    var body: some View {
        let c = coast
        let st = TideMath.state(c, at: now)
        return ScrollView {
            ContentColumn {
            VStack(alignment: .leading, spacing: 16) {
                header(c)

                // living scene with overlay
                LivingShoreView(coast: c, height: 300)
                    .overlay(sceneOverlay(c, st), alignment: .bottom)
                    .overlay(sceneTopChips(c, st), alignment: .top)

                quickActions(c)

                windowsSection(c)

                // timeline
                TideCard {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Today's tide").font(Tide.rounded(14, .semibold)).foregroundColor(Tide.foam)
                            Spacer()
                            Text(c.type.label).font(Tide.rounded(11, .semibold)).foregroundColor(Tide.teal)
                        }
                        TideCurveChart(coast: c, now: now).frame(height: 110)
                        HStack {
                            Text(fmt(now)).font(Tide.rounded(10)).foregroundColor(Tide.textFaint)
                            Spacer(); Text("+12h").font(Tide.rounded(10)).foregroundColor(Tide.textFaint)
                            Spacer(); Text("+24h").font(Tide.rounded(10)).foregroundColor(Tide.textFaint)
                        }
                    }
                }

                // tide story
                TideCard(fill: Tide.cardSoft) {
                    HStack(alignment: .top, spacing: 10) {
                        MoonGlyph(size: 20).padding(.top, 2)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Tide note").font(Tide.rounded(11, .bold)).foregroundColor(Tide.teal).tracking(1)
                            Text(story(c, st)).font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
                                .lineSpacing(3).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }

                Text("Educational tide & sun model — approximate, not for navigation.")
                    .font(Tide.rounded(11)).foregroundColor(Tide.textFaint)
                    .frame(maxWidth: .infinity).multilineTextAlignment(.center)

                Spacer(minLength: 8)
            }
            .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 24)
            }
        }
        .background(TideBackground())
        .navigationBarHidden(true)
        .onReceive(clock) { now = $0 }
        .onAppear {
            now = Date()
            let cat = SolarMath.isDaylight(now, latitude: coast.latitude)
            store.noteSceneSeen(isNight: !cat)
        }
        .sheet(isPresented: $showLog) { LogEntrySheet(coast: coast, now: now) }
    }

    // MARK: header

    private func header(_ c: Coast) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 3) {
                Text(greeting()).font(Tide.serif(26, .bold)).foregroundColor(Tide.foam)
                Text(store.homeCoastID != nil ? "Your home coast, right now" : "Today's coast, right now")
                    .font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
            }
            Spacer()
            HStack(spacing: 6) {
                FlameGlyph(size: 18, color: Tide.gold)
                Text("\(store.streakCount)").font(Tide.rounded(16, .bold)).foregroundColor(Tide.gold)
            }
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(Capsule().fill(Tide.card))
        }
    }

    // MARK: scene overlays

    private func sceneOverlay(_ c: Coast, _ st: TideMath.TideState) -> some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 3) {
                Text(c.name).font(Tide.serif(22, .bold)).foregroundColor(Tide.foam)
                HStack(spacing: 8) {
                    TideStatePill(state: st)
                    Text(nextEventText(st, now: now)).font(Tide.rounded(12, .semibold)).foregroundColor(Tide.foam)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(store.lengthString(st.height, decimals: 1)).font(Tide.mono(18, .bold)).foregroundColor(Tide.foam)
                Text("vs mean level").font(Tide.rounded(9)).foregroundColor(Tide.foam.opacity(0.7))
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(LinearGradient(colors: [.clear, Tide.nightDeep.opacity(0.92)], startPoint: .top, endPoint: .bottom))
    }

    private func sceneTopChips(_ c: Coast, _ st: TideMath.TideState) -> some View {
        let spring = TideMath.springStrength(TideMath.moonPhase(now)) > 0.6
        return HStack {
            chip(TideMath.moonPhaseName(TideMath.moonPhase(now)), AnyView(MoonGlyph(size: 12)))
            Spacer()
            chip(spring ? "Spring tide" : "Neap tide", nil)
        }
        .padding(12)
    }

    private func chip(_ text: String, _ glyph: AnyView?) -> some View {
        HStack(spacing: 5) {
            if let g = glyph { g }
            Text(text).font(Tide.rounded(11, .bold)).foregroundColor(Tide.foam)
        }
        .padding(.horizontal, 9).padding(.vertical, 5)
        .background(Capsule().fill(Tide.night.opacity(0.55)))
    }

    // MARK: quick actions

    private func quickActions(_ c: Coast) -> some View {
        HStack(spacing: 10) {
            NavigationLink(destination: CoastDetailView(coast: c)) {
                actionTile("Full tide", AnyView(DialGlyph(size: 20, color: Tide.teal)))
            }.buttonStyle(PlainButtonStyle())
            Button(action: { showLog = true; Haptics.tap(store.hapticsOn) }) {
                actionTile("Log a visit", AnyView(JournalIcon(size: 20, color: Tide.gold)))
            }.buttonStyle(PlainButtonStyle())
            NavigationLink(destination: CoastWindowsView(coast: c)) {
                actionTile("Windows", AnyView(GoldenGlyph(size: 20, color: Tide.coral)))
            }.buttonStyle(PlainButtonStyle())
        }
    }

    private func actionTile(_ label: String, _ icon: AnyView) -> some View {
        VStack(spacing: 7) {
            icon.frame(height: 22)
            Text(label).font(Tide.rounded(12, .semibold)).foregroundColor(Tide.foam)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: 16).fill(Tide.card))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Tide.line, lineWidth: 1))
    }

    // MARK: windows

    private func windowsSection(_ c: Coast) -> some View {
        let windows = TideWindows.upcoming(c, from: now, limit: 3)
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                SectionLabel(text: "Next tide windows")
                Spacer()
                NavigationLink(destination: CoastWindowsView(coast: c)) {
                    Text("See all").font(Tide.rounded(12, .semibold)).foregroundColor(Tide.teal)
                }
            }.padding(.leading, 4)
            if windows.isEmpty {
                TideCard { Text("No standout windows in the next hours — check back later.")
                    .font(Tide.rounded(13)).foregroundColor(Tide.textSoft) }
            } else {
                ForEach(windows) { win in WindowCard(window: win) }
            }
        }
    }

    // MARK: text helpers

    private func greeting() -> String {
        let h = Calendar.current.component(.hour, from: now)
        switch h { case 5..<12: return "Good morning"; case 12..<17: return "Good afternoon"
        case 17..<21: return "Good evening"; default: return "Good night" }
    }
    private func fmt(_ d: Date) -> String { let f = DateFormatter(); f.dateFormat = "HH:mm"; return f.string(from: d) }
    private func story(_ c: Coast, _ st: TideMath.TideState) -> String {
        let phase = TideMath.moonPhaseName(TideMath.moonPhase(now))
        let spring = TideMath.springStrength(TideMath.moonPhase(now)) > 0.6
        let dir = st.rising ? "flooding in" : "draining away"
        let size = spring ? "These are spring tides — the biggest of the fortnight." : "These are gentle neap tides."
        return "The tide at \(c.name) is \(dir) under a \(phase.lowercased()). \(size) \(c.bestActivity)"
    }
}

// MARK: - Window card

struct WindowCard: View {
    @EnvironmentObject var store: TideStore
    let window: TideWindow
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(color.opacity(0.16)).frame(width: 44, height: 44)
                ActivityIcon(kind: window.kind, size: 24, color: color)
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(window.kind.title).font(Tide.rounded(15, .bold)).foregroundColor(Tide.foam)
                    Circle().fill(window.good ? Tide.teal : Tide.gold).frame(width: 7, height: 7)
                }
                Text(range).font(Tide.rounded(12, .semibold)).foregroundColor(color)
                Text(window.why).font(Tide.rounded(11)).foregroundColor(Tide.textSoft)
                    .lineLimit(2).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 16).fill(Tide.card))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Tide.line, lineWidth: 1))
        .onAppear { store.noteWindowOpened() }
    }
    private var color: Color {
        switch window.kind {
        case .tidepool: return Tide.teal
        case .walk: return Tide.primary
        case .golden: return Tide.sun
        case .surf: return Tide.tealDeep
        case .fishing: return Tide.gold
        }
    }
    private var range: String {
        let f = DateFormatter(); f.dateFormat = "HH:mm"
        return f.string(from: window.start) + " – " + f.string(from: window.end)
    }
}

// MARK: - All windows for a coast

struct CoastWindowsView: View {
    @EnvironmentObject var store: TideStore
    let coast: Coast
    @State private var now = Date()
    var body: some View {
        let windows = TideWindows.forDay(coast, date: now)
        return ScrollView {
            ContentColumn {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack { BackChip(); Spacer() }
                    Text("Tide Windows").font(Tide.serif(26, .bold)).foregroundColor(Tide.foam)
                    Text(coast.name + " · today").font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
                }
                ForEach(windows) { win in WindowCard(window: win) }
                Text("Windows are estimated from an idealised tide model and an approximate sun position. Always check official local tide tables before heading out.")
                    .font(Tide.rounded(11)).foregroundColor(Tide.textFaint)
                    .multilineTextAlignment(.center).frame(maxWidth: .infinity).padding(.top, 4)
                Spacer(minLength: 8)
            }
            .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 24)
            }
        }
        .background(TideBackground())
        .navigationBarHidden(true)
        .onAppear { now = Date(); store.notePlannerExplored() }
    }
}
