import SwiftUI

// MARK: - Guides list

struct GuidesView: View {
    @EnvironmentObject var store: TideStore

    var body: some View {
        ScrollView {
            ContentColumn {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack { BackChip(); Spacer() }
                        Text("Field Guides").font(Tide.serif(28, .bold)).foregroundColor(Tide.foam)
                        Text("\(GuideCatalog.all.count) illustrated guides — \(store.readGuides.count) finished.")
                            .font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
                    }

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 12)], spacing: 12) {
                        ForEach(GuideCatalog.all) { guide in
                            NavigationLink(destination: GuideDetailView(guide: guide)) {
                                GuideCard(guide: guide, finished: store.readGuides.contains(guide.id))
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

struct GuideCard: View {
    let guide: FieldGuide
    let finished: Bool
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            ArtImage(name: guide.art)
                .aspectRatio(contentMode: .fill)
                .frame(height: 150).frame(maxWidth: .infinity).clipped()
            LinearGradient(colors: [.clear, Tide.nightDeep.opacity(0.92)], startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text("\(guide.minutes) MIN READ").font(Tide.rounded(10, .bold)).foregroundColor(Tide.gold)
                    if finished {
                        HStack(spacing: 3) {
                            CheckGlyph(size: 10, color: Tide.teal)
                            Text("FINISHED").font(Tide.rounded(10, .bold)).foregroundColor(Tide.teal)
                        }
                    }
                }
                Text(guide.title).font(Tide.serif(19, .bold)).foregroundColor(Tide.foam)
                Text(guide.subtitle).font(Tide.rounded(12)).foregroundColor(Tide.foam.opacity(0.8))
            }.padding(13)
        }
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Tide.line, lineWidth: 1))
    }
}

// MARK: - Guide detail

struct GuideDetailView: View {
    @EnvironmentObject var store: TideStore
    let guide: FieldGuide

    var body: some View {
        ScrollView {
            ContentColumn {
                VStack(alignment: .leading, spacing: 16) {
                    ZStack(alignment: .topLeading) {
                        ArtImage(name: guide.art)
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 230).frame(maxWidth: .infinity).clipped()
                        LinearGradient(colors: [Tide.nightDeep.opacity(0.5), .clear, Tide.nightDeep.opacity(0.9)],
                                       startPoint: .top, endPoint: .bottom)
                        VStack(alignment: .leading) {
                            BackChip(); Spacer()
                            Text(guide.title).font(Tide.serif(25, .bold)).foregroundColor(Tide.foam)
                            Text(guide.subtitle).font(Tide.rounded(13)).foregroundColor(Tide.foam.opacity(0.85))
                        }.padding(14)
                    }
                    .frame(height: 230)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Tide.line, lineWidth: 1))

                    Text(guide.intro).font(Tide.rounded(15)).foregroundColor(Tide.textSoft)
                        .lineSpacing(4).fixedSize(horizontal: false, vertical: true)

                    ForEach(Array(guide.sections.enumerated()), id: \.offset) { idx, section in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 10) {
                                ZStack {
                                    Circle().fill(Tide.teal.opacity(0.16)).frame(width: 30, height: 30)
                                    Text("\(idx + 1)").font(Tide.rounded(14, .bold)).foregroundColor(Tide.teal)
                                }
                                Text(section.title).font(Tide.rounded(17, .bold)).foregroundColor(Tide.foam)
                            }
                            ForEach(Array(section.paragraphs.enumerated()), id: \.offset) { _, p in
                                Text(p).font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
                                    .lineSpacing(4).fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(.top, 4)
                    }

                    if !guide.checklist.isEmpty {
                        checklistCard
                    }

                    if let safety = guide.safety {
                        TideCard(fill: Tide.cardSoft) {
                            HStack(alignment: .top, spacing: 10) {
                                InfoGlyph(size: 20, color: Tide.coral).padding(.top, 2)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Stay safe").font(Tide.rounded(12, .bold)).foregroundColor(Tide.coral)
                                    Text(safety).font(Tide.rounded(13)).foregroundColor(Tide.textSoft)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }

                    finishButton

                    Spacer(minLength: 8)
                }
                .padding(.horizontal, 16).padding(.bottom, 24)
            }
        }
        .background(TideBackground())
        .navigationBarHidden(true)
    }

    // MARK: checklist

    private var checklistCard: some View {
        TideCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Checklist").font(Tide.rounded(15, .bold)).foregroundColor(Tide.foam)
                    Spacer()
                    Text("\(checkedCount)/\(guide.checklist.count)")
                        .font(Tide.rounded(12, .bold)).foregroundColor(Tide.teal)
                }
                ForEach(Array(guide.checklist.enumerated()), id: \.offset) { _, item in
                    let key = guide.id + "|" + item
                    Button(action: { store.toggleChecklistItem(key); Haptics.tap(store.hapticsOn) }) {
                        HStack(spacing: 10) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(store.checkedItems.contains(key) ? Tide.teal : Tide.line, lineWidth: 2)
                                    .frame(width: 22, height: 22)
                                if store.checkedItems.contains(key) {
                                    RoundedRectangle(cornerRadius: 6).fill(Tide.teal).frame(width: 22, height: 22)
                                    CheckGlyph(size: 13, color: Tide.night)
                                }
                            }
                            Text(item).font(Tide.rounded(14))
                                .foregroundColor(store.checkedItems.contains(key) ? Tide.textFaint : Tide.foam)
                                .strikethrough(store.checkedItems.contains(key), color: Tide.textFaint)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                        }
                        .contentShape(Rectangle())
                    }.buttonStyle(PlainButtonStyle())
                }
            }
        }
    }

    private var checkedCount: Int {
        guide.checklist.filter { store.checkedItems.contains(guide.id + "|" + $0) }.count
    }

    // MARK: finish

    private var finished: Bool { store.readGuides.contains(guide.id) }

    private var finishButton: some View {
        Button(action: {
            if !finished { store.markGuideRead(guide.id); Haptics.success(store.hapticsOn) }
        }) {
            HStack(spacing: 8) {
                if finished { CheckGlyph(size: 16, color: Tide.night) }
                Text(finished ? "Guide finished" : "Mark guide as finished")
                    .font(Tide.rounded(15, .semibold))
                    .foregroundColor(finished ? Tide.night : .white)
            }
            .frame(maxWidth: .infinity).padding(.vertical, 14)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(finished ? Tide.teal : Tide.primary))
        }.buttonStyle(PlainButtonStyle())
    }
}
