import SwiftUI

struct MoreView: View {
    @EnvironmentObject var store: TideStore
    @State private var showPrivacy = false
    @State private var showBadges = false
    @State private var showPersonal = false

    var body: some View {
        ScrollView {
            ContentColumn {
            VStack(alignment: .leading, spacing: 16) {
                header

                progressCard

                personalCard

                settingsSection

                NavigationLink(destination: JournalView()) {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().fill(Tide.teal.opacity(0.16)).frame(width: 42, height: 42)
                            JournalIcon(size: 22, color: Tide.teal)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Tide Log").font(Tide.rounded(15, .bold)).foregroundColor(Tide.foam)
                            Text("\(store.logs.count) observations logged")
                                .font(Tide.rounded(12)).foregroundColor(Tide.textSoft)
                        }
                        Spacer(); ChevronGlyph(size: 16, color: Tide.textFaint)
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 18).fill(Tide.card))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(Tide.line, lineWidth: 1))
                }.buttonStyle(PlainButtonStyle())

                Button(action: { showBadges = true }) {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().fill(Tide.gold.opacity(0.16)).frame(width: 42, height: 42)
                            StarGlyph(size: 22, color: Tide.gold)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Badges").font(Tide.rounded(15, .bold)).foregroundColor(Tide.foam)
                            Text("\(store.earnedBadges.count) of \(Badges.all.count) earned")
                                .font(Tide.rounded(12)).foregroundColor(Tide.textSoft)
                        }
                        Spacer(); ChevronGlyph(size: 16, color: Tide.textFaint)
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 18).fill(Tide.card))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(Tide.line, lineWidth: 1))
                }.buttonStyle(PlainButtonStyle())

                aboutSection

                footer

                Spacer(minLength: 8)
            }
            .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 24)
            }
        }
        .background(TideBackground())
        .navigationBarHidden(true)
        .sheet(isPresented: $showPrivacy) {
            TidePrivacyView()
        }
        .sheet(isPresented: $showBadges) { BadgesSheet() }
        .sheet(isPresented: $showPersonal) { PersonalSheet() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("More").font(Tide.serif(28, .bold)).foregroundColor(Tide.foam)
            Text("Your progress, your tides, your settings.")
                .font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    private var progressCard: some View {
        TideCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(store.rank.name).font(Tide.rounded(19, .bold)).foregroundColor(Tide.teal)
                        Text("\(store.xp) XP").font(Tide.rounded(13)).foregroundColor(Tide.textSoft)
                    }
                    Spacer()
                    HStack(spacing: 6) {
                        FlameGlyph(size: 20, color: Tide.gold)
                        Text("\(store.streakCount)").font(Tide.rounded(18, .bold)).foregroundColor(Tide.gold)
                        Text("day streak").font(Tide.rounded(11)).foregroundColor(Tide.textFaint)
                    }
                }
                if let nxt = store.nextRank {
                    VStack(alignment: .leading, spacing: 5) {
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Tide.line).frame(height: 8)
                                Capsule().fill(Tide.teal)
                                    .frame(width: max(6, geo.size.width * CGFloat(store.rankProgress)), height: 8)
                            }
                        }.frame(height: 8)
                        Text("\(nxt.minXP - store.xp) XP to \(nxt.name)")
                            .font(Tide.rounded(11)).foregroundColor(Tide.textFaint)
                    }
                } else {
                    Text("Highest rank reached — Master of Tides.")
                        .font(Tide.rounded(12, .semibold)).foregroundColor(Tide.gold)
                }
                HStack(spacing: 10) {
                    miniStat("\(store.visitedCoasts.count)/\(CoastCatalog.all.count)", "Coasts")
                    miniStat("\(store.readCards.count)/\(LearnCatalog.all.count)", "Lessons")
                    miniStat(store.bestQuizScore > 0 ? "\(store.bestQuizScore)/10" : "—", "Best quiz")
                }
            }
        }
    }

    private func miniStat(_ v: String, _ l: String) -> some View {
        VStack(spacing: 3) {
            Text(v).font(Tide.rounded(15, .bold)).foregroundColor(Tide.foam)
            Text(l).font(Tide.rounded(10)).foregroundColor(Tide.textFaint)
        }.frame(maxWidth: .infinity).padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 12).fill(Tide.cardSoft))
    }

    private var personalCard: some View {
        Button(action: { showPersonal = true }) {
            TideCard(fill: Tide.cardSoft) {
                if store.hasPersonal {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Your Tides").font(Tide.rounded(15, .bold)).foregroundColor(Tide.foam)
                            Spacer(); ChevronGlyph(size: 14, color: Tide.textFaint)
                        }
                        ForEach(PersonalStats.lines(store), id: \.0) { line in
                            HStack(alignment: .top, spacing: 10) {
                                MoonGlyph(size: 16).padding(.top, 2)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(line.1).font(Tide.rounded(15, .bold)).foregroundColor(Tide.teal)
                                    Text(line.0).font(Tide.rounded(12)).foregroundColor(Tide.textSoft)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }
                } else {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().fill(Tide.teal.opacity(0.16)).frame(width: 42, height: 42)
                            MoonGlyph(size: 22)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Make it personal").font(Tide.rounded(15, .bold)).foregroundColor(Tide.foam)
                            Text("Add your birth year and weight to see your own tide story.")
                                .font(Tide.rounded(12)).foregroundColor(Tide.textSoft)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0); ChevronGlyph(size: 16, color: Tide.textFaint)
                    }
                }
            }
        }.buttonStyle(PlainButtonStyle())
    }

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(text: "Settings").padding(.leading, 4)
            TideCard {
                VStack(spacing: 0) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Units").font(Tide.rounded(15, .semibold)).foregroundColor(Tide.foam)
                            Text("How tide heights are shown.").font(Tide.rounded(12)).foregroundColor(Tide.textSoft)
                        }
                        Spacer()
                        SegPicker(options: ["Metres", "Feet"],
                                  selected: store.units == .meters ? 0 : 1,
                                  onSelect: { store.setUnits($0 == 0 ? .meters : .feet) })
                    }.padding(.vertical, 6)
                    divider
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Haptics").font(Tide.rounded(15, .semibold)).foregroundColor(Tide.foam)
                            Text("Gentle taps as the tide turns.").font(Tide.rounded(12)).foregroundColor(Tide.textSoft)
                        }
                        Spacer()
                        TideToggle(isOn: Binding(get: { store.hapticsOn }, set: { store.setHaptics($0) }))
                    }.padding(.vertical, 6)
                }
            }
        }
    }

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(text: "About").padding(.leading, 4)
            TideCard {
                VStack(spacing: 0) {
                    Button(action: { showPrivacy = true }) {
                        HStack(spacing: 12) {
                            InfoGlyph(size: 20, color: Tide.foam)
                            Text("Privacy Policy").font(Tide.rounded(15, .medium)).foregroundColor(Tide.foam)
                            Spacer(); ChevronGlyph(size: 16, color: Tide.textFaint)
                        }.padding(.vertical, 6)
                    }.buttonStyle(PlainButtonStyle())
                    divider
                    NavigationLink(destination: MoonpullOnlineView()) {
                        HStack(spacing: 12) {
                            MoonGlyph(size: 20)
                            Text("Moonpull Online").font(Tide.rounded(15, .medium)).foregroundColor(Tide.foam)
                            Spacer(); ChevronGlyph(size: 16, color: Tide.textFaint)
                        }.padding(.vertical, 6)
                    }.buttonStyle(PlainButtonStyle())
                    divider
                    HStack {
                        Text("Version").font(Tide.rounded(15, .medium)).foregroundColor(Tide.foam)
                        Spacer()
                        Text("1.1").font(Tide.rounded(15)).foregroundColor(Tide.textSoft)
                    }.padding(.vertical, 6)
                }
            }
        }
    }

    private var footer: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                MoonGlyph(size: 16)
                Text("Moonpull").font(Tide.serif(14, .semibold)).foregroundColor(Tide.textSoft)
            }
            Text("An educational tide model. Not for navigation.")
                .font(Tide.rounded(12)).foregroundColor(Tide.textFaint)
        }
        .frame(maxWidth: .infinity).padding(.top, 6)
    }

    private var divider: some View { Rectangle().fill(Tide.line).frame(height: 1).padding(.vertical, 4) }
}

private struct MoonpullOnlineView: View {
    var body: some View {
        TideWebPanel(urlString: MoonLink.source)
            .edgesIgnoringSafeArea(.all)
            .navigationBarTitle("Moonpull Online", displayMode: .inline)
    }
}

// MARK: - Segmented picker (custom)

struct SegPicker: View {
    let options: [String]
    let selected: Int
    let onSelect: (Int) -> Void
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<options.count, id: \.self) { i in
                Button(action: { onSelect(i) }) {
                    Text(options[i])
                        .font(Tide.rounded(13, .semibold))
                        .foregroundColor(i == selected ? Tide.night : Tide.textSoft)
                        .padding(.horizontal, 14).padding(.vertical, 7)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(i == selected ? Tide.teal : Color.clear)
                        )
                }.buttonStyle(PlainButtonStyle())
            }
        }
        .padding(3)
        .background(RoundedRectangle(cornerRadius: 13).fill(Tide.cardSoft))
    }
}

// MARK: - Badges sheet

struct BadgesSheet: View {
    @EnvironmentObject var store: TideStore
    @Environment(\.presentationMode) var presentation
    private let cols = [GridItem(.flexible()), GridItem(.flexible())]
    var body: some View {
        ZStack {
            TideBackground()
            VStack(spacing: 0) {
                HStack {
                    Text("Badges").font(Tide.serif(22, .bold)).foregroundColor(Tide.foam)
                    Spacer()
                    Button(action: { presentation.wrappedValue.dismiss() }) {
                        CrossGlyph(size: 16, color: Tide.textSoft).padding(8).background(Circle().fill(Tide.card))
                    }.buttonStyle(PlainButtonStyle())
                }.padding(16)
                ScrollView {
                    LazyVGrid(columns: cols, spacing: 12) {
                        ForEach(Badges.all) { b in
                            let earned = store.earnedBadges.contains(b.id)
                            VStack(spacing: 8) {
                                ZStack {
                                    Circle().fill(earned ? Tide.gold.opacity(0.18) : Tide.cardSoft)
                                        .frame(width: 56, height: 56)
                                    StarGlyph(size: 28, color: earned ? Tide.gold : Tide.line, filled: earned)
                                }
                                Text(b.name).font(Tide.rounded(13, .bold))
                                    .foregroundColor(earned ? Tide.foam : Tide.textFaint)
                                    .multilineTextAlignment(.center)
                                Text(b.detail).font(Tide.rounded(11))
                                    .foregroundColor(Tide.textFaint)
                                    .multilineTextAlignment(.center)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity).padding(.vertical, 14).padding(.horizontal, 8)
                            .background(RoundedRectangle(cornerRadius: 16).fill(Tide.card))
                            .overlay(RoundedRectangle(cornerRadius: 16)
                                .stroke(earned ? Tide.gold.opacity(0.4) : Tide.line, lineWidth: 1))
                        }
                    }.padding(.horizontal, 16).padding(.bottom, 24)
                }
            }
        }
    }
}

// MARK: - Personal sheet

struct PersonalSheet: View {
    @EnvironmentObject var store: TideStore
    @Environment(\.presentationMode) var presentation
    @State private var birthText = ""
    @State private var weightText = ""

    var body: some View {
        ZStack {
            TideBackground()
            VStack(spacing: 0) {
                HStack {
                    Text("Your Tides").font(Tide.serif(22, .bold)).foregroundColor(Tide.foam)
                    Spacer()
                    Button(action: { presentation.wrappedValue.dismiss() }) {
                        CrossGlyph(size: 16, color: Tide.textSoft).padding(8).background(Circle().fill(Tide.card))
                    }.buttonStyle(PlainButtonStyle())
                }.padding(16)
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Everything stays on your device. Add either value — or both.")
                            .font(Tide.rounded(13)).foregroundColor(Tide.textSoft)

                        field("Birth year", "e.g. 1990", $birthText)
                        field("Body weight (kg)", "e.g. 70", $weightText)

                        Button(action: save) { Text("Save") }
                            .buttonStyle(TideButtonStyle(fill: Tide.primary))

                        if store.hasPersonal {
                            VStack(alignment: .leading, spacing: 12) {
                                SectionLabel(text: "Your tide story")
                                ForEach(PersonalStats.lines(store), id: \.0) { line in
                                    HStack(alignment: .top, spacing: 12) {
                                        ZStack { Circle().fill(Tide.teal.opacity(0.15)).frame(width: 38, height: 38); MoonGlyph(size: 18) }
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(line.1).font(Tide.rounded(17, .bold)).foregroundColor(Tide.teal)
                                            Text(line.0).font(Tide.rounded(12)).foregroundColor(Tide.textSoft)
                                                .fixedSize(horizontal: false, vertical: true)
                                        }
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading).padding(12)
                                    .background(RoundedRectangle(cornerRadius: 14).fill(Tide.card))
                                }
                            }.padding(.top, 4)
                        }
                        Spacer(minLength: 20)
                    }.padding(.horizontal, 16).padding(.bottom, 24)
                }
            }
        }
        .onAppear {
            if store.birthYear > 0 { birthText = "\(store.birthYear)" }
            if store.bodyWeightKg > 0 { weightText = "\(store.bodyWeightKg)" }
        }
    }

    private func field(_ label: String, _ placeholder: String, _ text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(Tide.rounded(13, .semibold)).foregroundColor(Tide.foam)
            ZStack(alignment: .leading) {
                if text.wrappedValue.isEmpty {
                    Text(placeholder).font(Tide.rounded(15)).foregroundColor(Tide.textFaint)
                }
                TextField("", text: text)
                    .keyboardType(.numberPad)
                    .font(Tide.rounded(15)).foregroundColor(Tide.foam).accentColor(Tide.teal)
            }
            .padding(.horizontal, 14).padding(.vertical, 12)
            .background(RoundedRectangle(cornerRadius: 12).fill(Tide.card))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Tide.line, lineWidth: 1))
        }
    }

    private func save() {
        let by = Int(birthText.trimmingCharacters(in: .whitespaces)) ?? 0
        let w = Int(weightText.trimmingCharacters(in: .whitespaces)) ?? 0
        let year = Calendar.current.component(.year, from: Date())
        let safeBy = (by >= 1900 && by <= year) ? by : 0
        let safeW = (w > 0 && w < 500) ? w : 0
        store.setPersonal(birthYear: safeBy, weightKg: safeW)
        Haptics.success(store.hapticsOn)
    }
}

// Computes the personal, Orrery-style tide facts.
enum PersonalStats {
    static func lines(_ store: TideStore) -> [(String, String)] {
        var out: [(String, String)] = []
        let year = Calendar.current.component(.year, from: Date())
        if store.birthYear > 0 {
            let age = max(0, year - store.birthYear)
            let tides = Double(age) * 705.0   // ~705 high tides per year
            out.append(("high tides have risen and fallen since you were born",
                        formatBig(tides)))
            let daysAlive = age * 365
            out.append(("days you have lived beneath the Moon's pull", formatBig(Double(daysAlive))))
        }
        if store.bodyWeightKg > 0 {
            let m = Double(store.bodyWeightKg)
            let G = 6.674e-11, Mmoon = 7.342e22, d = 3.844e8
            let force = G * Mmoon * m / (d*d)      // newtons
            let grams = force / 9.81 * 1000.0      // grams-force
            out.append(("the weight the Moon tugs on you with right now — like a few grains of rice",
                        String(format: "%.2f g", grams)))
            let Msun = 1.989e30, ds = 1.496e11
            let fsun = G * Msun * m / (ds*ds)
            let gsun = fsun / 9.81 * 1000.0
            out.append(("the Sun's pull on you — far stronger, yet its tide is smaller",
                        String(format: "%.0f g", gsun)))
        }
        if out.isEmpty {
            out.append(("Add your details to see your tide story", "—"))
        }
        return out
    }

    static func formatBig(_ n: Double) -> String {
        if n >= 1_000_000 { return String(format: "%.1fM", n/1_000_000) }
        if n >= 1_000 {
            let f = NumberFormatter(); f.numberStyle = .decimal; f.maximumFractionDigits = 0
            return f.string(from: NSNumber(value: Int(n))) ?? "\(Int(n))"
        }
        return "\(Int(n))"
    }
}

private struct TidePrivacyView: View {
    @Environment(\.presentationMode) private var presentationMode

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    policySection("Overview",
                                  "Moonpull works entirely on your device. The app does not require an account, does not connect to the internet and does not send any information anywhere.")
                    policySection("What is stored",
                                  "Your progress, XP, streaks, badges and settings are saved only in the app's private storage on this device. Nothing is uploaded or shared.")
                    policySection("Analytics & tracking",
                                  "Moonpull contains no analytics, no advertising and no third-party code that collects data. The app never tracks you across other apps or websites.")
                    policySection("Your control",
                                  "You can erase everything at any time by deleting the app. Removing the app removes all of its data.")
                }
                .padding(16)
            }
            .background(TideBackground())
            .navigationBarTitle("Privacy Policy", displayMode: .inline)
            .navigationBarItems(trailing: Button("Done") {
                presentationMode.wrappedValue.dismiss()
            })
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private func policySection(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(Tide.rounded(15, .semibold))
                .foregroundColor(Tide.foam)
            Text(text)
                .font(Tide.rounded(13))
                .foregroundColor(Tide.textSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
