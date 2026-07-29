import SwiftUI

// The Discover hub: Shore Life, Field Guides, Lessons, Quiz and Glossary.
struct LearnView: View {
    @EnvironmentObject var store: TideStore
    @State private var showGlossary = false

    var body: some View {
        ScrollView {
            ContentColumn {
                VStack(alignment: .leading, spacing: 16) {
                    header

                    NavigationLink(destination: LearnDetailView(card: LearnCatalog.ofTheDay())) {
                        LearnFeatureCard(card: LearnCatalog.ofTheDay())
                    }.buttonStyle(PlainButtonStyle())

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 12)], spacing: 12) {
                        NavigationLink(destination: ShoreLifeView()) {
                            hubCard("Shore Life",
                                    "\(ShoreLifeCatalog.all.count) tide-zone creatures · \(store.spottedSpecies.count) spotted",
                                    AnyView(CrabGlyph(size: 26, color: Tide.coral)), Tide.coral)
                        }.buttonStyle(PlainButtonStyle())

                        NavigationLink(destination: GuidesView()) {
                            hubCard("Field Guides",
                                    "\(GuideCatalog.all.count) illustrated guides · \(store.readGuides.count) finished",
                                    AnyView(SatchelGlyph(size: 26, color: Tide.gold)), Tide.gold)
                        }.buttonStyle(PlainButtonStyle())

                        NavigationLink(destination: LessonsListView()) {
                            hubCard("Lessons",
                                    "\(LearnCatalog.all.count) short reads · \(store.readCards.count) read",
                                    AnyView(BookIcon(size: 26, color: Tide.teal)), Tide.teal)
                        }.buttonStyle(PlainButtonStyle())

                        NavigationLink(destination: QuizView()) {
                            hubCard("Tide Quiz",
                                    store.bestQuizScore > 0 ? "Best \(store.bestQuizScore)/10 · fresh set daily"
                                                            : "Ten questions · fresh set daily",
                                    AnyView(QuizIcon(size: 26, color: Tide.primary)), Tide.primary)
                        }.buttonStyle(PlainButtonStyle())

                        Button(action: { showGlossary = true }) {
                            hubCard("Tide Glossary",
                                    "\(Glossary.all.count) terms explained plainly",
                                    AnyView(InfoGlyph(size: 26, color: Tide.moon)), Tide.moon)
                        }.buttonStyle(PlainButtonStyle())
                    }

                    Spacer(minLength: 8)
                }
                .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 24)
            }
        }
        .background(TideBackground())
        .navigationBarHidden(true)
        .sheet(isPresented: $showGlossary) { GlossarySheet() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("Discover").font(Tide.serif(28, .bold)).foregroundColor(Tide.foam)
            Text("Creatures, field craft and the science of the tide.")
                .font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    private func hubCard(_ title: String, _ subtitle: String, _ icon: AnyView, _ tint: Color) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(tint.opacity(0.16)).frame(width: 50, height: 50)
                icon
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Tide.rounded(16, .bold)).foregroundColor(Tide.foam)
                Text(subtitle).font(Tide.rounded(12)).foregroundColor(Tide.textSoft)
                    .lineLimit(2).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            ChevronGlyph(size: 16, color: Tide.textFaint)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 18).fill(Tide.card))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Tide.line, lineWidth: 1))
    }
}

// The full lessons list (moved one level below the Discover hub).
struct LessonsListView: View {
    @EnvironmentObject var store: TideStore

    var body: some View {
        ScrollView {
            ContentColumn {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack { BackChip(); Spacer() }
                        Text("Lessons").font(Tide.serif(28, .bold)).foregroundColor(Tide.foam)
                        Text("\(store.readCards.count) of \(LearnCatalog.all.count) read")
                            .font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
                    }

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 12)], spacing: 12) {
                        ForEach(LearnCatalog.all) { card in
                            NavigationLink(destination: LearnDetailView(card: card)) {
                                LearnRow(card: card, read: store.isRead(card.id))
                            }.buttonStyle(PlainButtonStyle())
                        }
                    }

                    Spacer(minLength: 8)
                }
                .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 24)
            }
        }
        .background(TideBackground())
        .navigationBarHidden(true)
    }
}

struct LearnFeatureCard: View {
    let card: LearnCard
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            ArtImage(name: card.art).aspectRatio(contentMode: .fill).frame(height: 170).clipped()
            LinearGradient(colors: [.clear, Tide.nightDeep.opacity(0.92)], startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 3) {
                Text("LESSON OF THE DAY").font(Tide.rounded(11, .bold)).foregroundColor(Tide.gold).tracking(1.5)
                Text(card.title).font(Tide.serif(22, .bold)).foregroundColor(Tide.foam)
                Text(card.subtitle).font(Tide.rounded(13)).foregroundColor(Tide.foam.opacity(0.85))
            }.padding(16)
        }
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Tide.line, lineWidth: 1))
    }
}

struct LearnRow: View {
    let card: LearnCard
    let read: Bool
    var body: some View {
        HStack(spacing: 12) {
            ArtImage(name: card.art)
                .aspectRatio(contentMode: .fill).frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Tide.line, lineWidth: 1))
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(card.title).font(Tide.rounded(15, .bold)).foregroundColor(Tide.foam)
                    if read { CheckGlyph(size: 12, color: Tide.teal) }
                }
                Text(card.subtitle).font(Tide.rounded(12)).foregroundColor(Tide.textSoft)
                    .lineLimit(2).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            ChevronGlyph(size: 16, color: Tide.textFaint)
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 18).fill(Tide.card))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Tide.line, lineWidth: 1))
    }
}

struct LearnDetailView: View {
    @EnvironmentObject var store: TideStore
    let card: LearnCard
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ZStack(alignment: .topLeading) {
                    ArtImage(name: card.art).aspectRatio(contentMode: .fill).frame(height: 220).frame(maxWidth: .infinity).clipped()
                    LinearGradient(colors: [Tide.nightDeep.opacity(0.5), .clear, Tide.nightDeep.opacity(0.85)],
                                   startPoint: .top, endPoint: .bottom)
                    VStack(alignment: .leading) {
                        BackChip(); Spacer()
                        Text(card.title).font(Tide.serif(26, .bold)).foregroundColor(Tide.foam)
                        Text(card.subtitle).font(Tide.rounded(13)).foregroundColor(Tide.foam.opacity(0.85))
                    }.padding(14)
                }
                .frame(height: 220)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Tide.line, lineWidth: 1))

                ForEach(Array(card.body.enumerated()), id: \.offset) { _, para in
                    Text(para).font(Tide.rounded(15)).foregroundColor(Tide.textSoft)
                        .lineSpacing(4).fixedSize(horizontal: false, vertical: true)
                }

                TideCard(fill: Tide.cardSoft) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 8) {
                            StarGlyph(size: 16, color: Tide.gold)
                            Text("Good to know").font(Tide.rounded(14, .bold)).foregroundColor(Tide.foam)
                        }
                        ForEach(Array(card.facts.enumerated()), id: \.offset) { _, f in
                            HStack(alignment: .top, spacing: 10) {
                                Circle().fill(Tide.gold).frame(width: 6, height: 6).padding(.top, 6)
                                Text(f).font(Tide.rounded(13)).foregroundColor(Tide.textSoft)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }
                Spacer(minLength: 8)
            }
            .padding(.horizontal, 16).padding(.bottom, 24)
        }
        .background(TideBackground())
        .navigationBarHidden(true)
        .onAppear { store.markRead(card.id) }
    }
}

struct GlossarySheet: View {
    @Environment(\.presentationMode) var presentation
    var body: some View {
        ZStack {
            TideBackground()
            VStack(spacing: 0) {
                HStack {
                    Text("Tide Glossary").font(Tide.serif(22, .bold)).foregroundColor(Tide.foam)
                    Spacer()
                    Button(action: { presentation.wrappedValue.dismiss() }) {
                        CrossGlyph(size: 16, color: Tide.textSoft)
                            .padding(8).background(Circle().fill(Tide.card))
                    }.buttonStyle(PlainButtonStyle())
                }.padding(16)
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(Glossary.all) { t in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(t.term).font(Tide.rounded(15, .bold)).foregroundColor(Tide.teal)
                                Text(t.meaning).font(Tide.rounded(13)).foregroundColor(Tide.textSoft)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Tide.card))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Tide.line, lineWidth: 1))
                        }
                    }.padding(.horizontal, 16).padding(.bottom, 24)
                }
            }
        }
    }
}
