import SwiftUI
import Combine

struct CoastDetailView: View {
    @EnvironmentObject var store: TideStore
    let coast: Coast
    @State private var now = Date()
    @State private var showLog = false
    private let clock = Timer.publish(every: 20, on: .main, in: .common).autoconnect()

    var body: some View {
        let st = TideMath.state(coast, at: now)
        ScrollView {
            ContentColumn {
            VStack(alignment: .leading, spacing: 16) {
                hero

                // live tide clock
                TideCard {
                    VStack(spacing: 14) {
                        HStack(alignment: .center, spacing: 16) {
                            TideClockDial(state: st).frame(width: 120, height: 120)
                            VStack(alignment: .leading, spacing: 6) {
                                Text(st.rising ? "Tide Rising" : "Tide Falling")
                                    .font(Tide.rounded(18, .bold))
                                    .foregroundColor(st.rising ? Tide.teal : Tide.gold)
                                Text(String(format: "%.0f%% of the way ", (st.rising ? st.fraction : 1 - st.fraction)*100) + (st.rising ? "to high" : "to low"))
                                    .font(Tide.rounded(12)).foregroundColor(Tide.textSoft)
                                Divider().background(Tide.line)
                                eventRow("Next high", st.nextHigh)
                                eventRow("Next low", st.nextLow)
                            }
                            Spacer(minLength: 0)
                        }
                    }
                }

                // 24h curve
                TideCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Modelled tide — next 24 hours")
                            .font(Tide.rounded(14, .semibold)).foregroundColor(Tide.foam)
                        TideCurveChart(coast: coast, now: now)
                            .frame(height: 120)
                        HStack {
                            Text(timeLabel(now)).font(Tide.rounded(10)).foregroundColor(Tide.textFaint)
                            Spacer()
                            Text("+12h").font(Tide.rounded(10)).foregroundColor(Tide.textFaint)
                            Spacer()
                            Text("+24h").font(Tide.rounded(10)).foregroundColor(Tide.textFaint)
                        }
                    }
                }

                // stats row
                HStack(spacing: 10) {
                    statTile("Mean range", store.lengthString(coast.meanRange, decimals: 1))
                    statTile("Pattern", coast.type.label)
                }

                TideCard(fill: Tide.cardSoft) {
                    HStack(alignment: .top, spacing: 10) {
                        DialGlyph(size: 20, color: Tide.teal).padding(.top, 2)
                        Text(coast.type.blurb).font(Tide.rounded(13)).foregroundColor(Tide.textSoft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                // best activity + windows link
                NavigationLink(destination: CoastWindowsView(coast: coast)) {
                    TideCard {
                        HStack(spacing: 12) {
                            ZStack {
                                Circle().fill(Tide.gold.opacity(0.16)).frame(width: 44, height: 44)
                                GoldenGlyph(size: 22, color: Tide.gold)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Tide windows").font(Tide.rounded(15, .bold)).foregroundColor(Tide.foam)
                                Text(coast.bestActivity).font(Tide.rounded(12)).foregroundColor(Tide.textSoft)
                                    .lineLimit(2).fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                            ChevronGlyph(size: 16, color: Tide.textFaint)
                        }
                    }
                }.buttonStyle(PlainButtonStyle())

                NavigationLink(destination: ShoreLifeView()) {
                    TideCard {
                        HStack(spacing: 12) {
                            ZStack {
                                Circle().fill(Tide.coral.opacity(0.16)).frame(width: 44, height: 44)
                                CrabGlyph(size: 24, color: Tide.coral)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Shore life").font(Tide.rounded(15, .bold)).foregroundColor(Tide.foam)
                                Text("Who lives between this coast's tides — zone by zone.")
                                    .font(Tide.rounded(12)).foregroundColor(Tide.textSoft)
                                    .lineLimit(2).fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                            ChevronGlyph(size: 16, color: Tide.textFaint)
                        }
                    }
                }.buttonStyle(PlainButtonStyle())

                Button(action: { showLog = true; Haptics.tap(store.hapticsOn) }) {
                    HStack(spacing: 8) {
                        JournalIcon(size: 18, color: Tide.teal)
                        Text("Log a visit here").font(Tide.rounded(14, .semibold)).foregroundColor(Tide.teal)
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Tide.card))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Tide.teal.opacity(0.4), lineWidth: 1))
                }.buttonStyle(PlainButtonStyle())

                // about + facts
                TideCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("About this coast").font(Tide.rounded(15, .bold)).foregroundColor(Tide.foam)
                        Text(coast.blurb).font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
                            .lineSpacing(3).fixedSize(horizontal: false, vertical: true)
                    }
                }
                TideCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tide notes").font(Tide.rounded(15, .bold)).foregroundColor(Tide.foam)
                        ForEach(Array(coast.facts.enumerated()), id: \.offset) { _, f in
                            HStack(alignment: .top, spacing: 10) {
                                Circle().fill(Tide.teal).frame(width: 6, height: 6).padding(.top, 6)
                                Text(f).font(Tide.rounded(13)).foregroundColor(Tide.textSoft)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }

                actions(st)

                Text("Educational model only — not for navigation.")
                    .font(Tide.rounded(11)).foregroundColor(Tide.textFaint)
                    .frame(maxWidth: .infinity).multilineTextAlignment(.center)

                Spacer(minLength: 8)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
            }
        }
        .background(TideBackground())
        .navigationBarHidden(true)
        .onReceive(clock) { now = $0 }
        .onAppear { now = Date(); store.visit(coast) }
        .sheet(isPresented: $showLog) { LogEntrySheet(coast: coast, now: now) }
    }

    private var hero: some View {
        ZStack(alignment: .topLeading) {
            ArtImage(name: coast.art)
                .aspectRatio(contentMode: .fill)
                .frame(height: 210)
                .frame(maxWidth: .infinity)
                .clipped()
            LinearGradient(colors: [Tide.nightDeep.opacity(0.55), .clear, Tide.nightDeep.opacity(0.85)],
                           startPoint: .top, endPoint: .bottom)
            VStack(alignment: .leading) {
                BackChip()
                Spacer()
                Text(coast.name).font(Tide.serif(26, .bold)).foregroundColor(Tide.foam)
                Text(coast.region).font(Tide.rounded(13)).foregroundColor(Tide.foam.opacity(0.85))
            }
            .padding(14)
        }
        .frame(height: 210)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Tide.line, lineWidth: 1))
    }

    private func actions(_ st: TideMath.TideState) -> some View {
        HStack(spacing: 10) {
            Button(action: { store.toggleFavorite(coast.id); Haptics.tap(store.hapticsOn) }) {
                HStack(spacing: 8) {
                    StarGlyph(size: 16, color: store.isFavorite(coast.id) ? Tide.night : Tide.gold,
                              filled: store.isFavorite(coast.id))
                    Text(store.isFavorite(coast.id) ? "Favourited" : "Favourite")
                        .font(Tide.rounded(14, .semibold))
                        .foregroundColor(store.isFavorite(coast.id) ? Tide.night : Tide.gold)
                }
                .frame(maxWidth: .infinity).padding(.vertical, 12)
                .background(RoundedRectangle(cornerRadius: 16).fill(store.isFavorite(coast.id) ? Tide.gold : Tide.card))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Tide.gold.opacity(0.5), lineWidth: 1))
            }.buttonStyle(PlainButtonStyle())

            Button(action: {
                store.setHome(store.homeCoastID == coast.id ? nil : coast.id); Haptics.tap(store.hapticsOn)
            }) {
                HStack(spacing: 8) {
                    HeartGlyph(size: 16, color: store.homeCoastID == coast.id ? Tide.night : Tide.teal,
                               filled: store.homeCoastID == coast.id)
                    Text(store.homeCoastID == coast.id ? "Home coast" : "Set home")
                        .font(Tide.rounded(14, .semibold))
                        .foregroundColor(store.homeCoastID == coast.id ? Tide.night : Tide.teal)
                }
                .frame(maxWidth: .infinity).padding(.vertical, 12)
                .background(RoundedRectangle(cornerRadius: 16).fill(store.homeCoastID == coast.id ? Tide.teal : Tide.card))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Tide.teal.opacity(0.5), lineWidth: 1))
            }.buttonStyle(PlainButtonStyle())
        }
    }

    private func eventRow(_ label: String, _ date: Date?) -> some View {
        HStack {
            Text(label).font(Tide.rounded(12)).foregroundColor(Tide.textFaint)
            Spacer()
            Text(date != nil ? timeLabel(date!) + "  ·  " + countdownString(from: now, to: date!) : "—")
                .font(Tide.rounded(12, .semibold)).foregroundColor(Tide.foam)
        }
    }

    private func statTile(_ label: String, _ value: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(Tide.rounded(18, .bold)).foregroundColor(Tide.teal)
            Text(label).font(Tide.rounded(11)).foregroundColor(Tide.textFaint)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: 16).fill(Tide.card))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Tide.line, lineWidth: 1))
    }

    private func timeLabel(_ d: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "HH:mm"; return f.string(from: d)
    }
}

// MARK: - Tide clock dial

struct TideClockDial: View {
    let state: TideMath.TideState
    var body: some View {
        Canvas { ctx, size in
            let c = CGPoint(x: size.width/2, y: size.height/2)
            let r = size.width*0.44
            // outer ring
            ctx.stroke(Path(ellipseIn: CGRect(x: c.x-r, y: c.y-r, width: r*2, height: r*2)),
                       with: .color(Tide.line), lineWidth: 3)
            // A tide clock: HIGH at the top marker, LOW at the bottom marker. The
            // hand sweeps down the right side as the tide falls and back up the
            // left side as it rises, so it always points at the real water level.
            // a = angle from top (clockwise +). fraction 1 (high) -> 0 (top);
            // fraction 0 (low) -> ±pi (bottom).
            let a: Double = state.rising ? -(1 - state.fraction) * .pi
                                         :  (1 - state.fraction) * .pi
            // markers
            ctx.fill(Path(ellipseIn: CGRect(x: c.x-4, y: c.y-r-4, width: 8, height: 8)), with: .color(Tide.teal)) // high top
            ctx.fill(Path(ellipseIn: CGRect(x: c.x-4, y: c.y+r-4, width: 8, height: 8)), with: .color(Tide.gold)) // low bottom
            // hand
            let hx = c.x + CGFloat(sin(a)) * r * 0.8
            let hy = c.y - CGFloat(cos(a)) * r * 0.8
            var hand = Path(); hand.move(to: c); hand.addLine(to: CGPoint(x: hx, y: hy))
            ctx.stroke(hand, with: .color(state.rising ? Tide.teal : Tide.gold),
                       style: StrokeStyle(lineWidth: 4, lineCap: .round))
            ctx.fill(Path(ellipseIn: CGRect(x: c.x-6, y: c.y-6, width: 12, height: 12)),
                     with: .color(Tide.foam))
        }
    }
}

// MARK: - 24h curve chart

struct TideCurveChart: View {
    let coast: Coast
    let now: Date
    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            let samples = 140
            let span = 24.0
            let vals = TideMath.curve(coast, from: now, hoursSpan: span, samples: samples)
            let lo = vals.min() ?? -1, hi = vals.max() ?? 1
            let rng = max(0.001, hi - lo)
            func pt(_ i: Int) -> CGPoint {
                let x = w * CGFloat(i)/CGFloat(samples)
                let norm = (vals[i] - lo)/rng
                let y = h * (1 - CGFloat(norm)) * 0.86 + h*0.07
                return CGPoint(x: x, y: y)
            }
            // filled area
            var area = Path()
            area.move(to: CGPoint(x: 0, y: h))
            for i in 0...samples { area.addLine(to: pt(i)) }
            area.addLine(to: CGPoint(x: w, y: h)); area.closeSubpath()
            ctx.fill(area, with: .linearGradient(
                Gradient(colors: [Tide.teal.opacity(0.35), Tide.teal.opacity(0.02)]),
                startPoint: CGPoint(x: 0, y: 0), endPoint: CGPoint(x: 0, y: h)))
            // line
            var line = Path()
            for i in 0...samples { if i == 0 { line.move(to: pt(i)) } else { line.addLine(to: pt(i)) } }
            ctx.stroke(line, with: .color(Tide.teal), style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))
            // now marker at x=0
            ctx.fill(Path(ellipseIn: CGRect(x: pt(0).x-4, y: pt(0).y-4, width: 8, height: 8)), with: .color(Tide.gold))
            // gridlines at 6/12/18h
            for f in [0.25, 0.5, 0.75] {
                var g = Path(); g.move(to: CGPoint(x: w*CGFloat(f), y: 0)); g.addLine(to: CGPoint(x: w*CGFloat(f), y: h))
                ctx.stroke(g, with: .color(Tide.line.opacity(0.5)), lineWidth: 1)
            }
        }
    }
}

// MARK: - a small back chip for hero headers

struct BackChip: View {
    @Environment(\.presentationMode) var presentation
    var body: some View {
        Button(action: { presentation.wrappedValue.dismiss() }) {
            HStack(spacing: 4) {
                ChevronGlyph(size: 14, color: Tide.foam).rotationEffect(.degrees(180))
                Text("Back").font(Tide.rounded(13, .semibold)).foregroundColor(Tide.foam)
            }
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(Capsule().fill(Tide.night.opacity(0.5)))
        }
        .buttonStyle(PlainButtonStyle())
    }
}
