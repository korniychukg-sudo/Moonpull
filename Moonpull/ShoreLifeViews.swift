import SwiftUI

// MARK: - Shore Life home (zone explorer entry + species by zone)

struct ShoreLifeView: View {
    @EnvironmentObject var store: TideStore

    var body: some View {
        ScrollView {
            ContentColumn {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack { BackChip(); Spacer() }
                        Text("Shore Life").font(Tide.serif(28, .bold)).foregroundColor(Tide.foam)
                        Text("\(ShoreLifeCatalog.all.count) creatures of the tide — \(store.spottedSpecies.count) spotted.")
                            .font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
                    }

                    NavigationLink(destination: ZoneExplorerView()) {
                        TideCard {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle().fill(Tide.teal.opacity(0.16)).frame(width: 52, height: 52)
                                    ZoneBandsGlyph(size: 30, color: Tide.teal)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Zone Explorer").font(Tide.rounded(17, .bold)).foregroundColor(Tide.foam)
                                    Text("Drag the tide up a living shore and see who appears.")
                                        .font(Tide.rounded(12)).foregroundColor(Tide.textSoft)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                Spacer(minLength: 0)
                                ChevronGlyph(size: 16, color: Tide.textFaint)
                            }
                        }
                    }.buttonStyle(PlainButtonStyle())

                    ForEach(ShoreZone.allCases) { zone in
                        zoneSection(zone)
                    }

                    Text("Portraits are stylised — colours and sizes vary in the wild.")
                        .font(Tide.rounded(11)).foregroundColor(Tide.textFaint)
                        .frame(maxWidth: .infinity).multilineTextAlignment(.center)

                    Spacer(minLength: 8)
                }
                .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 24)
            }
        }
        .background(TideBackground())
        .navigationBarHidden(true)
    }

    private func zoneSection(_ zone: ShoreZone) -> some View {
        let species = ShoreLifeCatalog.inZone(zone)
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                SectionLabel(text: zone.name)
                Spacer()
                Text("\(species.filter { store.spottedSpecies.contains($0.id) }.count)/\(species.count)")
                    .font(Tide.rounded(11, .bold)).foregroundColor(Tide.teal)
            }.padding(.leading, 4)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 156), spacing: 10)], spacing: 10) {
                ForEach(species) { sp in
                    NavigationLink(destination: SpeciesDetailView(species: sp)) {
                        SpeciesCard(species: sp)
                    }.buttonStyle(PlainButtonStyle())
                }
            }
        }
    }
}

struct SpeciesCard: View {
    @EnvironmentObject var store: TideStore
    let species: ShoreSpecies
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                ArtImage(name: species.art)
                    .aspectRatio(1.25, contentMode: .fill)
                    .frame(maxWidth: .infinity)
                    .clipped()
                if store.spottedSpecies.contains(species.id) {
                    ZStack {
                        Circle().fill(Tide.teal).frame(width: 20, height: 20)
                        CheckGlyph(size: 12, color: Tide.night)
                    }.padding(6)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(species.name).font(Tide.rounded(13, .bold)).foregroundColor(Tide.foam)
                    .lineLimit(1).minimumScaleFactor(0.8)
                Text(species.whenToLook).font(Tide.rounded(10)).foregroundColor(Tide.textFaint)
                    .lineLimit(1)
            }
            .padding(.horizontal, 9).padding(.vertical, 7)
        }
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Tide.card))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Tide.line, lineWidth: 1))
    }
}

// MARK: - Species detail

struct SpeciesDetailView: View {
    @EnvironmentObject var store: TideStore
    let species: ShoreSpecies

    var body: some View {
        ScrollView {
            ContentColumn {
                VStack(alignment: .leading, spacing: 16) {
                    ZStack(alignment: .topLeading) {
                        ArtImage(name: species.art)
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 250).frame(maxWidth: .infinity).clipped()
                        LinearGradient(colors: [Tide.nightDeep.opacity(0.5), .clear, Tide.nightDeep.opacity(0.9)],
                                       startPoint: .top, endPoint: .bottom)
                        VStack(alignment: .leading) {
                            BackChip(); Spacer()
                            Text(species.name).font(Tide.serif(26, .bold)).foregroundColor(Tide.foam)
                            HStack(spacing: 8) {
                                pill(species.zone.name, Tide.teal)
                                pill(species.whenToLook, Tide.gold)
                            }
                        }.padding(14)
                    }
                    .frame(height: 250)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Tide.line, lineWidth: 1))

                    HStack(spacing: 10) {
                        infoTile("Size", species.sizeText)
                        infoTile("Zone", species.zone.name)
                    }

                    TideCard(fill: Tide.cardSoft) {
                        HStack(alignment: .top, spacing: 10) {
                            CompassGlyph(size: 20, color: Tide.teal).padding(.top, 2)
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Where to look").font(Tide.rounded(12, .bold)).foregroundColor(Tide.teal)
                                Text(species.where_).font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }

                    TideCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Field notes").font(Tide.rounded(15, .bold)).foregroundColor(Tide.foam)
                            ForEach(Array(species.facts.enumerated()), id: \.offset) { _, f in
                                HStack(alignment: .top, spacing: 10) {
                                    Circle().fill(Tide.teal).frame(width: 6, height: 6).padding(.top, 6)
                                    Text(f).font(Tide.rounded(13)).foregroundColor(Tide.textSoft)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }

                    Button(action: toggleSpotted) {
                        HStack(spacing: 8) {
                            if spotted { CheckGlyph(size: 16, color: Tide.night) }
                            else { StarGlyph(size: 16, color: Tide.teal, filled: false) }
                            Text(spotted ? "Spotted on the shore" : "Mark as spotted")
                                .font(Tide.rounded(15, .semibold))
                                .foregroundColor(spotted ? Tide.night : Tide.teal)
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 13)
                        .background(RoundedRectangle(cornerRadius: 16).fill(spotted ? Tide.teal : Tide.card))
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Tide.teal.opacity(0.5), lineWidth: 1))
                    }.buttonStyle(PlainButtonStyle())

                    Spacer(minLength: 8)
                }
                .padding(.horizontal, 16).padding(.bottom, 24)
            }
        }
        .background(TideBackground())
        .navigationBarHidden(true)
    }

    private var spotted: Bool { store.spottedSpecies.contains(species.id) }
    private func toggleSpotted() {
        store.toggleSpotted(species.id)
        Haptics.tap(store.hapticsOn)
    }

    private func pill(_ text: String, _ color: Color) -> some View {
        Text(text).font(Tide.rounded(11, .bold)).foregroundColor(Tide.night)
            .padding(.horizontal, 9).padding(.vertical, 4)
            .background(Capsule().fill(color))
    }

    private func infoTile(_ label: String, _ value: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(Tide.rounded(14, .bold)).foregroundColor(Tide.teal)
                .lineLimit(1).minimumScaleFactor(0.7)
            Text(label).font(Tide.rounded(11)).foregroundColor(Tide.textFaint)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 13)
        .background(RoundedRectangle(cornerRadius: 16).fill(Tide.card))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Tide.line, lineWidth: 1))
    }
}
