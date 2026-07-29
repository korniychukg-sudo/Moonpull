import SwiftUI

let tideMoods = ["Calm", "Awed", "Curious", "Peaceful", "Restless", "Joyful"]

struct LogEntrySheet: View {
    @EnvironmentObject var store: TideStore
    @Environment(\.presentationMode) var presentation
    let coast: Coast
    let now: Date

    @State private var note = ""
    @State private var mood = "Calm"

    var body: some View {
        let st = TideMath.state(coast, at: now)
        return ZStack {
            TideBackground()
            VStack(spacing: 0) {
                HStack {
                    Text("Log a Visit").font(Tide.serif(22, .bold)).foregroundColor(Tide.foam)
                    Spacer()
                    Button(action: { presentation.wrappedValue.dismiss() }) {
                        CrossGlyph(size: 16, color: Tide.textSoft).padding(8).background(Circle().fill(Tide.card))
                    }.buttonStyle(PlainButtonStyle())
                }.padding(16)

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        TideCard {
                            HStack(spacing: 12) {
                                ArtImage(name: coast.art).aspectRatio(contentMode: .fill)
                                    .frame(width: 54, height: 54)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(coast.name).font(Tide.rounded(16, .bold)).foregroundColor(Tide.foam)
                                    HStack(spacing: 8) {
                                        TideStatePill(state: st)
                                        Text(store.lengthString(st.height, decimals: 1)).font(Tide.rounded(12, .semibold)).foregroundColor(Tide.teal)
                                    }
                                    Text(fmtDateTime(now)).font(Tide.rounded(11)).foregroundColor(Tide.textFaint)
                                }
                                Spacer(minLength: 0)
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("How was it?").font(Tide.rounded(13, .semibold)).foregroundColor(Tide.foam)
                            FlowChips(options: tideMoods, selected: $mood)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("A note").font(Tide.rounded(13, .semibold)).foregroundColor(Tide.foam)
                            ZStack(alignment: .topLeading) {
                                if note.isEmpty {
                                    Text("What did you notice about the tide today?")
                                        .font(Tide.rounded(14)).foregroundColor(Tide.textFaint)
                                        .padding(.horizontal, 14).padding(.top, 12)
                                }
                                TextEditor(text: $note)
                                    .font(Tide.rounded(14)).foregroundColor(Tide.foam)
                                    .frame(height: 120).padding(6)
                                    .background(Color.clear)
                                    .accentColor(Tide.teal)
                                    .onAppear { UITextView.appearance().backgroundColor = .clear }
                            }
                            .background(RoundedRectangle(cornerRadius: 12).fill(Tide.card))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Tide.line, lineWidth: 1))
                        }

                        Button(action: save) { Text("Save to Tide Log") }
                            .buttonStyle(TideButtonStyle(fill: Tide.primary))

                        Spacer(minLength: 20)
                    }.padding(.horizontal, 16).padding(.bottom, 24)
                }
            }
        }
    }

    private func save() {
        let st = TideMath.state(coast, at: now)
        let entry = TideLogEntry(coastID: coast.id, date: now,
                                 stateWord: st.rising ? "Rising" : "Falling",
                                 heightNote: store.lengthString(st.height, decimals: 1),
                                 note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                                 mood: mood)
        store.addLog(entry)
        Haptics.success(store.hapticsOn)
        presentation.wrappedValue.dismiss()
    }
}

struct FlowChips: View {
    let options: [String]
    @Binding var selected: String
    private let cols = [GridItem(.adaptive(minimum: 90), spacing: 8)]
    var body: some View {
        LazyVGrid(columns: cols, alignment: .leading, spacing: 8) {
            ForEach(options, id: \.self) { o in
                Button(action: { selected = o }) {
                    Text(o).font(Tide.rounded(13, .semibold))
                        .foregroundColor(selected == o ? Tide.night : Tide.textSoft)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: 12).fill(selected == o ? Tide.teal : Tide.card))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(selected == o ? Tide.teal : Tide.line, lineWidth: 1))
                }.buttonStyle(PlainButtonStyle())
            }
        }
    }
}

struct JournalView: View {
    @EnvironmentObject var store: TideStore
    var body: some View {
        ScrollView {
            ContentColumn {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Tide Log").font(Tide.serif(26, .bold)).foregroundColor(Tide.foam)
                    Text("\(store.logs.count) observations logged").font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
                }
                if store.logs.isEmpty {
                    TideCard {
                        VStack(spacing: 10) {
                            JournalIcon(size: 44, color: Tide.teal)
                            Text("No entries yet").font(Tide.rounded(16, .bold)).foregroundColor(Tide.foam)
                            Text("Open the Today tab and tap “Log a visit” to start your tide journal.")
                                .font(Tide.rounded(13)).foregroundColor(Tide.textSoft)
                                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                        }.frame(maxWidth: .infinity).padding(.vertical, 8)
                    }
                } else {
                    ForEach(store.logs) { entry in JournalRow(entry: entry) }
                }
                Spacer(minLength: 8)
            }.padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 24)
            }
        }
        .background(TideBackground())
        .navigationBarHidden(true)
    }
}

struct JournalRow: View {
    @EnvironmentObject var store: TideStore
    let entry: TideLogEntry
    var body: some View {
        let coast = CoastCatalog.by(id: entry.coastID)
        return HStack(spacing: 12) {
            ArtImage(name: coast.art).aspectRatio(contentMode: .fill)
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(coast.name).font(Tide.rounded(15, .bold)).foregroundColor(Tide.foam)
                    Text(entry.mood).font(Tide.rounded(10, .bold)).foregroundColor(Tide.night)
                        .padding(.horizontal, 7).padding(.vertical, 2)
                        .background(Capsule().fill(Tide.teal))
                }
                Text("\(entry.stateWord) · \(entry.heightNote) · \(fmtDateTime(entry.date))")
                    .font(Tide.rounded(11)).foregroundColor(Tide.textFaint)
                if !entry.note.isEmpty {
                    Text(entry.note).font(Tide.rounded(13)).foregroundColor(Tide.textSoft)
                        .lineLimit(3).fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 16).fill(Tide.card))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Tide.line, lineWidth: 1))
    }
}

func fmtDateTime(_ d: Date) -> String {
    let f = DateFormatter(); f.dateFormat = "d MMM, HH:mm"; return f.string(from: d)
}
