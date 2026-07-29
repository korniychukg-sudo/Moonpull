import SwiftUI

// An interactive cross-section of a rocky shore. Drag the water level up and
// down: zone bands flood and drain, and the species visible at that level are
// listed below. "Now" snaps the level to the current modelled tide at the
// user's focus coast.
struct ZoneExplorerView: View {
    @EnvironmentObject var store: TideStore

    // 0 = lowest water (everything bared) .. 1 = highest (all flooded)
    @State private var level: Double = 0.45
    @State private var reachedTop = false
    @State private var reachedBottom = false
    @State private var selectedZone: ShoreZone? = nil

    private var focusCoast: Coast {
        if let id = store.homeCoastID { return CoastCatalog.by(id: id) }
        return CoastCatalog.ofTheDay()
    }

    var body: some View {
        ScrollView {
            ContentColumn {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack { BackChip(); Spacer() }
                        Text("Zone Explorer").font(Tide.serif(28, .bold)).foregroundColor(Tide.foam)
                        Text("Drag the water. Watch the shore change hands.")
                            .font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
                    }

                    TideCard(padding: 10) {
                        VStack(spacing: 10) {
                            shoreCanvas
                                .frame(height: 340)
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            HStack {
                                Text(levelLabel).font(Tide.rounded(13, .bold)).foregroundColor(Tide.teal)
                                Spacer()
                                Button(action: snapToNow) {
                                    HStack(spacing: 5) {
                                        DialGlyph(size: 13, color: .white)
                                        Text("Set to now").font(Tide.rounded(12, .semibold)).foregroundColor(.white)
                                    }
                                    .padding(.horizontal, 12).padding(.vertical, 6)
                                    .background(Capsule().fill(Tide.primary))
                                }.buttonStyle(PlainButtonStyle())
                            }
                        }
                    }

                    // zone info for the band at the waterline
                    let zone = zoneAtWaterline
                    TideCard(fill: Tide.cardSoft) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(zone.name).font(Tide.rounded(16, .bold)).foregroundColor(Tide.foam)
                            Text(zone.blurb).font(Tide.rounded(13)).foregroundColor(Tide.textSoft)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    SectionLabel(text: "Visible at this water level").padding(.leading, 4)
                    let visible = visibleSpecies
                    if visible.isEmpty {
                        TideCard {
                            Text("The water covers the whole shore — everything is feeding beneath the surface.")
                                .font(Tide.rounded(13)).foregroundColor(Tide.textSoft)
                        }
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 10)], spacing: 10) {
                            ForEach(visible) { sp in
                                NavigationLink(destination: SpeciesDetailView(species: sp)) {
                                    SpeciesChip(species: sp)
                                }.buttonStyle(PlainButtonStyle())
                            }
                        }
                    }

                    Spacer(minLength: 8)
                }
                .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 24)
            }
        }
        .background(TideBackground())
        .navigationBarHidden(true)
        .onAppear { snapToNow() }
    }

    // MARK: canvas

    private var shoreCanvas: some View {
        GeometryReader { geo in
            let h = geo.size.height
            Canvas { ctx, size in
                drawShore(ctx, size)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { v in
                        let newLevel = 1 - Double(v.location.y / h)
                        level = max(0, min(1, newLevel))
                        if level > 0.97 && !reachedTop { reachedTop = true; Haptics.tap(store.hapticsOn, style: .medium) }
                        if level < 0.03 && !reachedBottom { reachedBottom = true; Haptics.tap(store.hapticsOn, style: .medium) }
                        if reachedTop && reachedBottom { store.noteZoneMastered() }
                    }
            )
        }
    }

    private func drawShore(_ ctx: GraphicsContext, _ size: CGSize) {
        let w = size.width, h = size.height
        // sky backdrop
        ctx.fill(Path(CGRect(origin: .zero, size: size)),
                 with: .linearGradient(Gradient(colors: [Tide.night, Tide.sea.opacity(0.5)]),
                                       startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
        // zone bands on a sloping rock face (left = sea, right = land)
        for zone in ShoreZone.allCases {
            let r = zone.bandRange
            let yTop = h * CGFloat(1 - r.high)
            let yBot = h * CGFloat(1 - r.low)
            var band = Path()
            band.move(to: CGPoint(x: 0, y: yBot + (yBot - yTop)))
            band.addLine(to: CGPoint(x: w, y: yBot - (yBot - yTop) * 0.2))
            band.addLine(to: CGPoint(x: w, y: yTop - (yBot - yTop) * 0.2))
            band.addLine(to: CGPoint(x: 0, y: yTop + (yBot - yTop)))
            band.closeSubpath()
            ctx.fill(band, with: .color(bandColor(zone)))
            // band label
            let labelY = (yTop + yBot) / 2 + (yBot - yTop) * 0.4
            let flooded = Double(1 - (labelY / h)) < level
            ctx.draw(Text(zone.name)
                        .font(Tide.rounded(11, .bold))
                        .foregroundColor(flooded ? Tide.foam.opacity(0.5) : Tide.foam.opacity(0.95)),
                     at: CGPoint(x: w * 0.72, y: labelY))
        }
        // water overlay up to level
        let waterTop = h * CGFloat(1 - level)
        var water = Path()
        let amp: CGFloat = 4
        water.move(to: CGPoint(x: 0, y: waterTop))
        let steps = 40
        for i in 0...steps {
            let x = w * CGFloat(i)/CGFloat(steps)
            let y = waterTop + amp * sin(CGFloat(i)/CGFloat(steps) * 5 * .pi)
            water.addLine(to: CGPoint(x: x, y: y))
        }
        water.addLine(to: CGPoint(x: w, y: h)); water.addLine(to: CGPoint(x: 0, y: h)); water.closeSubpath()
        ctx.fill(water, with: .linearGradient(
            Gradient(colors: [Tide.seaLight.opacity(0.65), Tide.tealDeep.opacity(0.85)]),
            startPoint: CGPoint(x: 0, y: waterTop), endPoint: CGPoint(x: 0, y: h)))
        // waterline foam
        var foam = Path()
        for i in 0...steps {
            let x = w * CGFloat(i)/CGFloat(steps)
            let y = waterTop + amp * sin(CGFloat(i)/CGFloat(steps) * 5 * .pi)
            if i == 0 { foam.move(to: CGPoint(x: x, y: y)) } else { foam.addLine(to: CGPoint(x: x, y: y)) }
        }
        ctx.stroke(foam, with: .color(Color.white.opacity(0.5)), lineWidth: 2)
        // drag hint handle
        ctx.fill(Path(ellipseIn: CGRect(x: w*0.06 - 10, y: waterTop - 10, width: 20, height: 20)),
                 with: .color(Tide.gold))
        ctx.stroke(Path(ellipseIn: CGRect(x: w*0.06 - 10, y: waterTop - 10, width: 20, height: 20)),
                   with: .color(.white.opacity(0.8)), lineWidth: 2)
    }

    private func bandColor(_ z: ShoreZone) -> Color {
        switch z {
        case .splash:   return Color(hex: 0x3A4150)
        case .high:     return Color(hex: 0x4A4A42)
        case .mid:      return Color(hex: 0x39543F)
        case .low:      return Color(hex: 0x2E5B54)
        case .subtidal: return Color(hex: 0x1F4A5E)
        }
    }

    // MARK: logic

    private var zoneAtWaterline: ShoreZone {
        for z in ShoreZone.allCases {
            let r = z.bandRange
            if level >= r.low && level <= r.high { return z }
        }
        return level > 0.5 ? .splash : .subtidal
    }

    // species whose band still reaches above the waterline (bared / at the edge);
    // strict > so a full spring flood (level == 1) submerges even the splash zone
    // and the "everything is underwater" state can actually appear.
    private var visibleSpecies: [ShoreSpecies] {
        ShoreLifeCatalog.all.filter { $0.zone.bandRange.high > level }
            .sorted { $0.zone.bandRange.low > $1.zone.bandRange.low }
    }

    private var levelLabel: String {
        switch level {
        case ..<0.15: return "Extreme low — the whole shore is bared"
        case ..<0.4:  return "Low tide — the rich low shore is open"
        case ..<0.65: return "Mid tide — the water is on the move"
        case ..<0.85: return "High tide — only the top of the shore is dry"
        default:      return "Spring high — spray reaches the lichen line"
        }
    }

    private func snapToNow() {
        let st = TideMath.state(focusCoast, at: Date())
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            level = 0.15 + 0.7 * st.fraction
        }
    }
}

// A compact species chip used in the explorer grid.
struct SpeciesChip: View {
    @EnvironmentObject var store: TideStore
    let species: ShoreSpecies
    var body: some View {
        HStack(spacing: 8) {
            ArtImage(name: species.art)
                .aspectRatio(contentMode: .fill)
                .frame(width: 40, height: 40)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            VStack(alignment: .leading, spacing: 1) {
                Text(species.name).font(Tide.rounded(12, .bold)).foregroundColor(Tide.foam)
                    .lineLimit(1).minimumScaleFactor(0.8)
                Text(species.zone.name).font(Tide.rounded(10)).foregroundColor(Tide.textFaint)
            }
            Spacer(minLength: 0)
            if store.spottedSpecies.contains(species.id) {
                CheckGlyph(size: 11, color: Tide.teal)
            }
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 14).fill(Tide.card))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Tide.line, lineWidth: 1))
    }
}
