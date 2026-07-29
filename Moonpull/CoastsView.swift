import SwiftUI
import Combine

struct CoastsView: View {
    @EnvironmentObject var store: TideStore
    @State private var now = Date()
    @State private var query = ""
    private let clock = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    private var filtered: [Coast] {
        guard !query.isEmpty else { return CoastCatalog.all }
        let q = query.lowercased()
        return CoastCatalog.all.filter { $0.name.lowercased().contains(q) || $0.region.lowercased().contains(q) }
    }

    var body: some View {
        ScrollView {
            ContentColumn {
            VStack(alignment: .leading, spacing: 16) {
                header

                NavigationLink(destination: CoastDetailView(coast: CoastCatalog.ofTheDay())) {
                    CoastOfDayCard(coast: CoastCatalog.ofTheDay(), now: now)
                }.buttonStyle(PlainButtonStyle())

                if let homeID = store.homeCoastID {
                    NavigationLink(destination: CoastDetailView(coast: CoastCatalog.by(id: homeID))) {
                        HomeCoastStrip(coast: CoastCatalog.by(id: homeID), now: now)
                    }.buttonStyle(PlainButtonStyle())
                }

                searchField

                SectionLabel(text: "The Tide Atlas — \(store.visitedCoasts.count)/\(CoastCatalog.all.count) visited")
                    .padding(.leading, 4)

                LazyVStack(spacing: 12) {
                    ForEach(filtered) { coast in
                        NavigationLink(destination: CoastDetailView(coast: coast)) {
                            CoastRow(coast: coast, now: now)
                        }.buttonStyle(PlainButtonStyle())
                    }
                }

                Text("Educational model only — an idealised harmonic simulation, not a tide prediction for navigation.")
                    .font(Tide.rounded(11)).foregroundColor(Tide.textFaint)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)

                Spacer(minLength: 8)
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
            .padding(.bottom, 24)
            }
        }
        .background(TideBackground())
        .navigationBarHidden(true)
        .onReceive(clock) { now = $0 }
        .onAppear { now = Date() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("Coasts").font(Tide.serif(28, .bold)).foregroundColor(Tide.foam)
            Text("Twenty real shores, and where each stands in its tide right now.")
                .font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            CompassGlyph(size: 16, color: Tide.textFaint)
            ZStack(alignment: .leading) {
                if query.isEmpty {
                    Text("Search coasts…").font(Tide.rounded(14)).foregroundColor(Tide.textFaint)
                }
                TextField("", text: $query)
                    .font(Tide.rounded(14)).foregroundColor(Tide.foam)
                    .accentColor(Tide.teal)
            }
            if !query.isEmpty {
                Button(action: { query = "" }) { CrossGlyph(size: 14, color: Tide.textFaint) }
                    .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 11)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Tide.card))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Tide.line, lineWidth: 1))
    }
}

// MARK: - Coast row

struct CoastRow: View {
    @EnvironmentObject var store: TideStore
    let coast: Coast
    let now: Date

    var body: some View {
        let st = TideMath.state(coast, at: now)
        return HStack(spacing: 12) {
            ArtImage(name: coast.art)
                .aspectRatio(contentMode: .fill)
                .frame(width: 66, height: 66)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Tide.line, lineWidth: 1))

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(coast.name).font(Tide.rounded(16, .bold)).foregroundColor(Tide.foam)
                    if store.isVisited(coast.id) { CheckGlyph(size: 12, color: Tide.teal) }
                }
                Text(coast.region).font(Tide.rounded(12)).foregroundColor(Tide.textFaint).lineLimit(1)
                HStack(spacing: 6) {
                    TideStatePill(state: st)
                    Text(store.lengthString(coast.meanRange, decimals: 1) + " range")
                        .font(Tide.rounded(11)).foregroundColor(Tide.textSoft)
                }
            }
            Spacer(minLength: 0)
            VStack(spacing: 8) {
                if store.isFavorite(coast.id) { StarGlyph(size: 16, color: Tide.gold) }
                ChevronGlyph(size: 16, color: Tide.textFaint)
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Tide.card))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Tide.line, lineWidth: 1))
    }
}

struct TideStatePill: View {
    let state: TideMath.TideState
    var body: some View {
        HStack(spacing: 4) {
            ArrowGlyph(size: 10, color: Tide.night)
                .rotationEffect(.degrees(state.rising ? 0 : 180))
            Text(state.rising ? "Rising" : "Falling")
                .font(Tide.rounded(10, .bold)).foregroundColor(Tide.night)
        }
        .padding(.horizontal, 7).padding(.vertical, 3)
        .background(Capsule().fill(state.rising ? Tide.teal : Tide.gold))
    }
}

// MARK: - Coast of the day

struct CoastOfDayCard: View {
    let coast: Coast
    let now: Date
    var body: some View {
        let st = TideMath.state(coast, at: now)
        return ZStack(alignment: .bottomLeading) {
            ArtImage(name: coast.art)
                .aspectRatio(contentMode: .fill)
                .frame(height: 180)
                .clipped()
            LinearGradient(colors: [.clear, Tide.nightDeep.opacity(0.9)], startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 4) {
                Text("COAST OF THE DAY").font(Tide.rounded(11, .bold)).foregroundColor(Tide.gold).tracking(1.5)
                Text(coast.name).font(Tide.serif(24, .bold)).foregroundColor(Tide.foam)
                HStack(spacing: 8) {
                    TideStatePill(state: st)
                    Text(nextEventText(st, now: now)).font(Tide.rounded(12, .semibold)).foregroundColor(Tide.foam)
                }
            }
            .padding(16)
        }
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Tide.line, lineWidth: 1))
    }
}

struct HomeCoastStrip: View {
    let coast: Coast
    let now: Date
    var body: some View {
        let st = TideMath.state(coast, at: now)
        return HStack(spacing: 12) {
            ZStack {
                Circle().fill(Tide.teal.opacity(0.18)).frame(width: 44, height: 44)
                HeartGlyph(size: 22, color: Tide.teal)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("YOUR HOME COAST").font(Tide.rounded(10, .bold)).foregroundColor(Tide.teal).tracking(1)
                Text(coast.name).font(Tide.rounded(16, .bold)).foregroundColor(Tide.foam)
                Text(nextEventText(st, now: now)).font(Tide.rounded(12)).foregroundColor(Tide.textSoft)
            }
            Spacer(minLength: 0)
            ChevronGlyph(size: 16, color: Tide.textFaint)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Tide.cardSoft))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Tide.teal.opacity(0.4), lineWidth: 1))
    }
}

// Shared text helper
func nextEventText(_ st: TideMath.TideState, now: Date) -> String {
    if st.rising, let h = st.nextHigh {
        return "High tide " + countdownString(from: now, to: h)
    } else if !st.rising, let l = st.nextLow {
        return "Low tide " + countdownString(from: now, to: l)
    }
    return st.rising ? "Rising" : "Falling"
}

func countdownString(from: Date, to: Date) -> String {
    let secs = max(0, to.timeIntervalSince(from))
    let h = Int(secs) / 3600
    let m = (Int(secs) % 3600) / 60
    if h > 0 { return "in \(h)h \(m)m" }
    return "in \(m)m"
}
