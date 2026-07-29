import Foundation

// MARK: - Coast

enum TideType: String, Codable {
    case semidiurnal   // two nearly-equal tides a day
    case mixed         // two unequal tides a day
    case diurnal       // one tide a day

    var label: String {
        switch self {
        case .semidiurnal: return "Semidiurnal"
        case .mixed:       return "Mixed"
        case .diurnal:     return "Diurnal"
        }
    }
    var blurb: String {
        switch self {
        case .semidiurnal: return "Two high tides and two low tides of similar size each day."
        case .mixed:       return "Two highs and two lows a day, but of noticeably different heights."
        case .diurnal:     return "Just one high tide and one low tide over the whole day."
        }
    }
}

struct Coast: Identifiable {
    let id: String
    let name: String
    let region: String
    let art: String            // asset name in Art/
    let meanRange: Double      // metres, spring-ish
    let type: TideType
    let diurnalMix: Double     // 0 semidiurnal .. 1 diurnal-dominant
    let lagHours: Double       // phase offset so coasts differ "now"
    let blurb: String
    let facts: [String]
}

enum CoastCatalog {
    static let all: [Coast] = [
        Coast(id: "fundy", name: "Bay of Fundy", region: "Nova Scotia, Canada", art: "coast_fundy",
              meanRange: 11.7, type: .semidiurnal, diurnalMix: 0, lagHours: 0.0,
              blurb: "The world's largest tides. Twice a day, 160 billion tonnes of water pour in and out — more than every river on Earth combined.",
              facts: ["The funnel shape amplifies the tide as the bay narrows.",
                      "At Burntcoat Head the range can top 16 metres — a five-storey building.",
                      "The basin's natural sloshing rhythm nearly matches the tidal beat, resonating like water in a bathtub."]),
        Coast(id: "montsaintmichel", name: "Mont-Saint-Michel", region: "Normandy, France", art: "coast_montsaintmichel",
              meanRange: 12.5, type: .semidiurnal, diurnalMix: 0, lagHours: 1.1,
              blurb: "The tide here is said to rush in \"as fast as a galloping horse,\" turning the abbey from an inland hill to an island within hours.",
              facts: ["Spring ranges reach about 14 metres over the flat sands.",
                      "The gentle slope means the waterline can move a kilometre.",
                      "Causeway works were redesigned so tides could scour silt away again."]),
        Coast(id: "severn", name: "Severn Estuary", region: "England & Wales", art: "coast_severn",
              meanRange: 12.2, type: .semidiurnal, diurnalMix: 0, lagHours: 2.4,
              blurb: "The second-largest tidal range on Earth funnels up the Bristol Channel and forms the famous Severn Bore.",
              facts: ["Surfers have ridden the Severn Bore for over an hour.",
                      "The estuary has long been eyed for tidal power.",
                      "Range here can exceed 14 metres on the biggest springs."]),
        Coast(id: "ungava", name: "Ungava Bay", region: "Quebec, Canada", art: "coast_ungava",
              meanRange: 9.8, type: .semidiurnal, diurnalMix: 0, lagHours: 3.6,
              blurb: "A cold northern rival to Fundy, where some tide gauges record ranges just as extreme.",
              facts: ["Sea ice rides up and down the shore with each tide.",
                      "Remote and lightly measured, its true maximum is still debated.",
                      "Leaf Basin here is a leading contender for the biggest tides on Earth."]),
        Coast(id: "cookinlet", name: "Cook Inlet", region: "Anchorage, Alaska", art: "coast_cookinlet",
              meanRange: 9.2, type: .semidiurnal, diurnalMix: 0.1, lagHours: 4.7,
              blurb: "North America's second-highest tides sweep past Anchorage, carrying grey glacial silt and racing bore waves.",
              facts: ["The Turnagain Arm bore can travel at 15 km/h.",
                      "Fine glacial silt turns to quicksand as the tide drops.",
                      "The inlet nearly drains at low water, leaving vast mud flats."]),
        Coast(id: "gallegos", name: "Río Gallegos", region: "Patagonia, Argentina", art: "coast_gallegos",
              meanRange: 8.8, type: .semidiurnal, diurnalMix: 0, lagHours: 5.9,
              blurb: "The Patagonian shelf gives southern Argentina some of the Southern Hemisphere's biggest tides.",
              facts: ["The broad continental shelf amplifies the tidal wave.",
                      "Low tide exposes kilometres of estuary flats.",
                      "Strong tidal currents mix cold, nutrient-rich water."]),
        Coast(id: "incheon", name: "Incheon", region: "South Korea", art: "coast_incheon",
              meanRange: 8.5, type: .mixed, diurnalMix: 0.2, lagHours: 7.0,
              blurb: "The Yellow Sea's shallow basin builds huge tides along Korea's west coast, exposing endless mud flats.",
              facts: ["Tidal flats here are vital stopovers for migrating shorebirds.",
                      "Sea walls and locks protect the port from the swing.",
                      "The 1950 Incheon landing was timed around these extreme tides."]),
        Coast(id: "khambhat", name: "Gulf of Khambhat", region: "Gujarat, India", art: "coast_khambhat",
              meanRange: 8.0, type: .semidiurnal, diurnalMix: 0, lagHours: 8.2,
              blurb: "A narrowing funnel on the Arabian Sea drives India's largest tides and fierce tidal currents.",
              facts: ["The converging coastline squeezes the tide higher.",
                      "Strong currents make navigation notoriously tricky.",
                      "Long studied as a site for tidal energy."]),
        Coast(id: "kingsound", name: "King Sound", region: "Derby, Australia", art: "coast_kingsound",
              meanRange: 10.8, type: .semidiurnal, diurnalMix: 0.05, lagHours: 9.3,
              blurb: "Australia's greatest tides funnel into a remote Kimberley inlet, feeding the roaring Horizontal Falls nearby.",
              facts: ["Tides force seawater through narrow gorges into 'horizontal waterfalls'.",
                      "Range can approach 11–12 metres on springs.",
                      "Vast tidal flats fringe the mangrove coast."]),
        Coast(id: "qiantang", name: "Qiantang River", region: "Hangzhou, China", art: "coast_qiantang",
              meanRange: 5.5, type: .semidiurnal, diurnalMix: 0, lagHours: 10.5,
              blurb: "Home to the planet's most famous tidal bore — a wall of water called the Silver Dragon that draws crowds each autumn.",
              facts: ["The bore can stand several metres tall and roar like thunder.",
                      "Autumn equinox springs bring the largest bores.",
                      "Spectators have watched it for over two thousand years."]),
        Coast(id: "puget", name: "Puget Sound", region: "Seattle, USA", art: "coast_puget",
              meanRange: 3.4, type: .mixed, diurnalMix: 0.35, lagHours: 11.6,
              blurb: "A classic mixed tide: two highs and two lows a day, but each quite different in height.",
              facts: ["The daily inequality can exceed a metre between the two highs.",
                      "Deep fjord-like channels funnel strong currents.",
                      "Low 'minus tides' reveal rich tide-pool life."]),
        Coast(id: "capecod", name: "Cape Cod Bay", region: "Boston, USA", art: "coast_capecod",
              meanRange: 3.0, type: .semidiurnal, diurnalMix: 0, lagHours: 12.8,
              blurb: "A tidy New England semidiurnal tide — two matched highs and lows you can almost set a clock by.",
              facts: ["The Gulf of Maine's shape boosts the range northward.",
                      "Flats off Cape Cod uncover for clamming at low water.",
                      "The tide advances roughly 50 minutes later each day."]),
        Coast(id: "sfbay", name: "San Francisco Bay", region: "California, USA", art: "coast_sfbay",
              meanRange: 1.7, type: .mixed, diurnalMix: 0.4, lagHours: 13.9,
              blurb: "The Golden Gate breathes a huge volume of water through a narrow mouth on a mixed tide.",
              facts: ["Currents at the Gate can top 6 knots.",
                      "The two daily highs often differ noticeably.",
                      "The Bay's tide lags the open coast by an hour or more."]),
        Coast(id: "hoek", name: "Hoek van Holland", region: "Netherlands", art: "coast_hoek",
              meanRange: 1.7, type: .semidiurnal, diurnalMix: 0, lagHours: 15.1,
              blurb: "A gentle North Sea tide guards a coast that lives below sea level, watched over by the Maeslant storm barrier.",
              facts: ["Tide and storm surge together drive Dutch flood defences.",
                      "The North Sea tide rotates around amphidromic points.",
                      "Timing gates with the tide keeps the harbour navigable."]),
        Coast(id: "sydney", name: "Sydney Harbour", region: "New South Wales, Australia", art: "coast_sydney",
              meanRange: 1.3, type: .semidiurnal, diurnalMix: 0.1, lagHours: 16.2,
              blurb: "A modest, friendly tide laps one of the world's great harbours twice a day.",
              facts: ["Small range keeps beaches usable through the day.",
                      "Tide tables still guide boating on the harbour.",
                      "Rock pools fill and empty with the gentle swing."]),
        Coast(id: "wellington", name: "Wellington Harbour", region: "New Zealand", art: "coast_wellington",
              meanRange: 1.1, type: .semidiurnal, diurnalMix: 0.05, lagHours: 17.4,
              blurb: "Cook Strait sits near a tidal 'hinge', so the range here stays unusually small.",
              facts: ["Tides on New Zealand's two coasts can be nearly opposite.",
                      "Strait currents are strong despite the small range.",
                      "A near-amphidromic point keeps the swing gentle."]),
        Coast(id: "venice", name: "Venice Lagoon", region: "Italy", art: "coast_venice",
              meanRange: 0.9, type: .semidiurnal, diurnalMix: 0, lagHours: 18.5,
              blurb: "One of the Mediterranean's few real tides — small, but enough to flood St Mark's Square when it meets a surge.",
              facts: ["'Acqua alta' floods combine tide, wind and pressure.",
                      "The MOSE barriers now lift to hold back the highest tides.",
                      "The Adriatic's shape gives it a rare Mediterranean tide."]),
        Coast(id: "galveston", name: "Galveston Bay", region: "Texas, USA", art: "coast_galveston",
              meanRange: 0.5, type: .diurnal, diurnalMix: 0.9, lagHours: 19.7,
              blurb: "The Gulf of Mexico keeps one of the world's clearest diurnal tides — just one high and one low a day.",
              facts: ["Winds can matter as much as the tide here.",
                      "A single daily cycle is unusual worldwide.",
                      "Shallow bays respond slowly to the small pull."]),
        Coast(id: "karumba", name: "Karumba", region: "Gulf of Carpentaria, Australia", art: "coast_karumba",
              meanRange: 2.4, type: .diurnal, diurnalMix: 0.85, lagHours: 20.8,
              blurb: "A rare textbook diurnal tide: the enclosed Gulf all but ignores the twice-daily rhythm.",
              facts: ["Only one high and one low sweep through each day.",
                      "The Gulf's size and depth filter out semidiurnal tides.",
                      "Barramundi fishing is timed to the single daily swing."]),
        Coast(id: "doson", name: "Do Son", region: "Vietnam", art: "coast_doson",
              meanRange: 3.2, type: .diurnal, diurnalMix: 0.9, lagHours: 22.0,
              blurb: "The Gulf of Tonkin has one of the purest diurnal tides anywhere — a slow, single daily breath of the sea.",
              facts: ["The tide floods once and ebbs once per day.",
                      "The gulf's dimensions favour the diurnal constituent.",
                      "Fishers and salt farmers plan around the one daily cycle."]),
    ]

    static func by(id: String) -> Coast { all.first { $0.id == id } ?? all[0] }

    static func ofTheDay(_ date: Date = Date()) -> Coast {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        return all[day % all.count]
    }

    // Approximate latitudes (degrees; +N/−S) used only for the offline solar model.
    static let latitudes: [String: Double] = [
        "fundy": 45.3, "montsaintmichel": 48.6, "severn": 51.4, "ungava": 59.8,
        "cookinlet": 61.2, "gallegos": -51.6, "incheon": 37.5, "khambhat": 21.8,
        "kingsound": -17.3, "qiantang": 30.3, "puget": 47.6, "capecod": 41.8,
        "sfbay": 37.8, "hoek": 51.98, "sydney": -33.85, "wellington": -41.3,
        "venice": 45.4, "galveston": 29.3, "karumba": -17.5, "doson": 20.7,
    ]

    // A short "what this shore is best for" line.
    static let activities: [String: String] = [
        "fundy": "Time a low-tide walk across the vast bared sea floor.",
        "montsaintmichel": "Cross to the abbey at low water — and be off the sands before the tide gallops back.",
        "severn": "Chase the Severn Bore upstream on a big spring morning.",
        "ungava": "Watch sea ice ride the extreme tide up and down the shore.",
        "cookinlet": "Catch the Turnagain Arm bore wave on the flood.",
        "gallegos": "Comb kilometres of estuary flats at low tide.",
        "incheon": "Explore the mud flats and watch migrating shorebirds at low water.",
        "khambhat": "Feel the fierce funnel currents — best watched from shore.",
        "kingsound": "See the Horizontal Falls roar as the tide squeezes through.",
        "qiantang": "Stand for the autumn Silver Dragon tidal bore.",
        "puget": "Hit a minus low tide for the richest tide pools.",
        "capecod": "Dig for clams on the bared flats at low water.",
        "sfbay": "Shoot golden hour as the tide streams through the Gate.",
        "hoek": "Watch the tide and surge dance with the storm barrier.",
        "sydney": "An easy, all-day harbour tide for a shoreline stroll.",
        "wellington": "Small range, strong strait currents — good for tide-watching.",
        "venice": "Wander at low water; mind the acqua alta on big tides.",
        "galveston": "One gentle daily tide — an easy beach-walk shore.",
        "karumba": "Fish the single daily tide swing for barramundi.",
        "doson": "Follow the one slow daily flood and ebb along the flats.",
    ]
}

extension Coast {
    var latitude: Double { CoastCatalog.latitudes[id] ?? 40 }
    var bestActivity: String { CoastCatalog.activities[id] ?? "Watch the tide turn." }
}

// MARK: - Learn cards

struct LearnCard: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let art: String
    let body: [String]         // paragraphs
    let facts: [String]
}

enum LearnCatalog {
    static let all: [LearnCard] = [
        LearnCard(id: "twobulges", title: "Why Two Bulges?",
                  subtitle: "The tide that hides on the far side",
                  art: "learn_twobulges",
                  body: ["The Moon's gravity pulls hardest on the side of Earth facing it, and least on the far side. The near ocean is pulled toward the Moon; the far ocean is 'left behind' as the solid Earth is pulled away from it.",
                         "The result is two bulges of water — one under the Moon and one directly opposite. As Earth spins beneath them, most coasts pass through both bulges each day, giving two high tides."],
                  facts: ["It's the *difference* in pull across Earth — the tidal force — that raises tides, not the pull itself.",
                          "This is why we get roughly two highs and two lows a day, not one."]),
        LearnCard(id: "springneap", title: "Spring & Neap Tides",
                  subtitle: "When the Sun joins in",
                  art: "learn_springneap",
                  body: ["The Sun raises tides too — about 46% as strongly as the Moon. When Sun, Earth and Moon line up at new and full moon, their pulls add together for extra-large 'spring' tides.",
                         "At the quarter moons the Sun pulls at right angles to the Moon, partly cancelling it, and we get gentle 'neap' tides. The cycle repeats about every two weeks."],
                  facts: ["'Spring' has nothing to do with the season — it means the tide 'springs up'.",
                          "The biggest springs come near the equinoxes in March and September."]),
        LearnCard(id: "tidalday", title: "The Tidal Day",
                  subtitle: "Why the tide is late every day",
                  art: "learn_tidalday",
                  body: ["A tide cycle isn't tied to our 24-hour solar day but to the Moon. While Earth spins once, the Moon moves along its orbit, so a point on Earth has to turn a little further to catch up.",
                         "That makes the lunar day about 24 hours and 50 minutes, so each high tide arrives roughly 50 minutes later than the day before."],
                  facts: ["Two highs in a lunar day means highs about 12 hours 25 minutes apart.",
                          "Watch a tide table and you'll see the times march steadily later."]),
        LearnCard(id: "range", title: "Tidal Range",
                  subtitle: "From centimetres to storeys",
                  art: "learn_range",
                  body: ["Tidal range is the height difference between high and low water. In the open ocean it's barely a metre, but the shape of a coastline can amplify it enormously.",
                         "Funnel-shaped bays like Fundy or the Severn squeeze the incoming tide higher and higher, while enclosed seas like the Mediterranean barely move at all."],
                  facts: ["The Bay of Fundy's range can exceed 16 metres.",
                          "Resonance — when a bay's natural sloshing matches the tide — makes the biggest ranges."]),
        LearnCard(id: "bore", title: "Tidal Bores",
                  subtitle: "A wave that climbs a river",
                  art: "learn_bore",
                  body: ["Where a big tide meets a shallow, narrowing river, the leading edge can steepen into a single wave that travels upstream against the current — a tidal bore.",
                         "The Qiantang River's 'Silver Dragon' and England's Severn Bore are famous examples, ridden by surfers for kilometres."],
                  facts: ["Bores are strongest around spring tides.",
                          "Some bores roar loudly enough to hear from far away."]),
        LearnCard(id: "currents", title: "Tides vs Rip Currents",
                  subtitle: "Two very different waters",
                  art: "learn_currents",
                  body: ["Tides are the slow, predictable rise and fall of the whole sea. Rip currents are fast, narrow flows of water rushing back out through breaking waves — a surf-zone hazard, not a tide.",
                         "The two can interact: rips are often strongest around low tide, but they are driven by waves, not by the Moon."],
                  facts: ["If caught in a rip, swim parallel to shore to escape its narrow flow.",
                          "Tidal currents, by contrast, reverse direction with the tide."]),
        LearnCard(id: "kingtides", title: "King Tides",
                  subtitle: "The highest tides of the year",
                  art: "learn_kingtides",
                  body: ["A few times a year the Moon is both full-or-new and at its closest point (perigee), and Earth is near the Sun. These line up for the very highest and lowest tides — popularly called king tides.",
                         "They're a natural preview of where everyday sea levels are heading as the ocean warms, so many coasts photograph them to plan for the future."],
                  facts: ["King tides are normal and predictable, not storms.",
                          "A king tide plus a storm surge is when low coasts flood."]),
        LearnCard(id: "intertidal", title: "The Intertidal Zone",
                  subtitle: "Life between the tides",
                  art: "learn_intertidal",
                  body: ["The strip of shore covered at high tide and bared at low tide is one of the toughest places to live — pounded, dried, and re-flooded twice a day.",
                         "Barnacles, mussels, limpets, crabs and anemones each occupy a narrow band, arranged by how much tide they can endure. Tide pools shelter whole miniature worlds."],
                  facts: ["Zonation — clear stripes of species up the shore — is set by the tide.",
                          "Low spring tides are the best time to explore tide pools."]),
        LearnCard(id: "phases", title: "Tides & Moon Phases",
                  subtitle: "Reading the sky for the sea",
                  art: "learn_phases",
                  body: ["Because spring tides come at new and full moon, the Moon's phase is a rough tide forecast you can read at a glance. A full or dark moon means bigger tides are near.",
                         "A half moon in the sky means the Sun is fighting the Moon, so the tides will be gentle neaps."],
                  facts: ["Sailors have read tides from the Moon for millennia.",
                          "The phase tells you the *size* of the tide, not the exact time."]),
        LearnCard(id: "energy", title: "Tidal Energy",
                  subtitle: "Power from the Moon",
                  art: "learn_energy",
                  body: ["Because tides are utterly predictable, they're an appealing source of renewable energy. Barrages trap water at high tide and release it through turbines; underwater rotors spin in tidal currents.",
                         "The catch is that only a handful of coasts have a range big enough to be worthwhile — the same funnel-shaped bays that make the biggest tides."],
                  facts: ["France's Rance barrage has run since 1966.",
                          "Tidal power's great advantage is that you can predict it years ahead."]),
        LearnCard(id: "spin", title: "Tides Slow the Spin",
                  subtitle: "A day that keeps getting longer",
                  art: "learn_spin",
                  body: ["Earth's spin drags the tidal bulges slightly ahead of the Moon, and the friction of all that moving water acts as a gentle brake on the planet. Our days are stretching — imperceptibly, but without pause.",
                         "The evidence is written in stone. Fossil corals laid down one fine growth line per day, and corals from 400 million years ago count about 400 lines per year: back then a year held more, shorter days — each only around 22 hours."],
                  facts: ["Days grow about 1.8 milliseconds longer per century.",
                          "Ancient Babylonian and Chinese eclipse records confirm the slow-down over millennia."]),
        LearnCard(id: "amphidromic", title: "Amphidromic Points",
                  subtitle: "Where the tide barely moves",
                  art: "learn_amphidromic",
                  body: ["Tides don't slosh straight back and forth — Earth's rotation makes the tidal wave rotate around fixed 'no-tide' spots called amphidromic points, like water swirling in a basin.",
                         "Right at these points the range is almost zero; far from them it can be huge. It's why two nearby coasts can have wildly different tides."],
                  facts: ["The North Sea has several amphidromic points.",
                          "The tide sweeps around them once each cycle."]),
        LearnCard(id: "types", title: "One Tide or Two?",
                  subtitle: "Semidiurnal, mixed & diurnal",
                  art: "learn_types",
                  body: ["Most coasts get two highs and two lows a day (semidiurnal). Some get two of each but with very different heights (mixed), and a few get just one high and one low (diurnal).",
                         "Which pattern a coast has depends on the size and shape of its ocean basin, and which tidal 'note' it resonates with best."],
                  facts: ["The Gulf of Mexico is famously diurnal.",
                          "Much of the US Pacific coast is mixed."]),
        LearnCard(id: "reading", title: "Reading a Tide Clock",
                  subtitle: "What the numbers mean",
                  art: "learn_reading",
                  body: ["A tide clock or table lists the times and heights of the coming highs and lows. Heights are measured from a fixed low reference called chart datum, so they're almost always positive.",
                         "Between a high and a low, the water moves fastest in the middle hours and slowest near the turn — the old 'rule of twelfths' estimates how much moves each hour."],
                  facts: ["Rule of twelfths: 1,2,3,3,2,1 twelfths of the range move each hour.",
                          "Slack water, when currents pause, comes near high and low tide."]),
        LearnCard(id: "perigee", title: "The Supermoon Tide",
                  subtitle: "When perigee meets a full moon",
                  art: "learn_perigee",
                  body: ["The Moon's orbit is an ellipse, so it swings closer (perigee) and farther (apogee) each month. Closer means a stronger pull, so the tides run bigger.",
                         "When perigee lands on a new or full moon, you get a 'perigean spring tide' — the highest highs and lowest lows of the season, the ones coasts photograph as king tides."],
                  facts: ["Perigee can boost the tidal range by roughly a fifth.",
                          "A 'supermoon' is simply a full moon near perigee."]),
        LearnCard(id: "solartide", title: "The Sun's Own Tide",
                  subtitle: "A quieter partner to the Moon",
                  art: "learn_solartide",
                  body: ["The Sun is vastly more massive than the Moon, yet it's so far away that its tide is only about 46% as strong. Tides depend on the *difference* in pull across Earth, which fades fast with distance.",
                         "The solar tide never acts alone — it rides on the lunar tide, adding to it at new and full moon and fighting it at the quarters. That interplay is what makes spring and neap tides."],
                  facts: ["The Sun's gravity on Earth is far stronger overall — but its *tidal* stretch is smaller.",
                          "Without the Sun's tide there would be no spring–neap cycle."]),
        LearnCard(id: "friction", title: "The Moon Is Drifting Away",
                  subtitle: "A slow goodbye, tide by tide",
                  art: "learn_friction",
                  body: ["The energy the tides steal from Earth's spin doesn't vanish. The leading tidal bulge rides ahead of the Moon and its gravity tugs the Moon forward along its orbit — boosting our companion into a higher, wider path.",
                         "So the Moon is quietly leaving: it retreats about 3.8 centimetres every year, a drift measured directly by bouncing laser beams off reflectors the Apollo crews left on its surface."],
                  facts: ["The laser measurement is precise to millimetres.",
                          "Far in the future, a day and a month may become the same length."]),
        LearnCard(id: "safety", title: "Staying Safe on the Shore",
                  subtitle: "Respecting a rising tide",
                  art: "learn_safety",
                  body: ["A big tide can come in faster than you can walk, cutting off sandbars, causeways and coves. Before heading out onto flats or around a headland, know when the next low and high tide fall.",
                         "Give yourself a wide margin, keep an escape route in mind, and remember that soft mud and fast channels are as dangerous as the water itself."],
                  facts: ["On flat sands the waterline can advance faster than a person walks.",
                          "This app is an educational model — always use official local tide tables for real plans."]),
    ]

    static func by(id: String) -> LearnCard { all.first { $0.id == id } ?? all[0] }

    static func ofTheDay(_ date: Date = Date()) -> LearnCard {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        return all[(day / 1) % all.count]
    }
}

// MARK: - Glossary

struct GlossaryTerm: Identifiable { var id: String { term }; let term: String; let meaning: String }

enum Glossary {
    static let all: [GlossaryTerm] = [
        GlossaryTerm(term: "Tidal range", meaning: "The height difference between successive high and low water."),
        GlossaryTerm(term: "Spring tide", meaning: "An extra-large tide near new and full moon, when Sun and Moon align."),
        GlossaryTerm(term: "Neap tide", meaning: "A gentle tide near the quarter moons, when Sun and Moon pull crosswise."),
        GlossaryTerm(term: "Semidiurnal", meaning: "A tide pattern with two nearly equal highs and lows each day."),
        GlossaryTerm(term: "Diurnal", meaning: "A tide pattern with just one high and one low each day."),
        GlossaryTerm(term: "Mixed tide", meaning: "Two highs and two lows a day of clearly different heights."),
        GlossaryTerm(term: "Flood", meaning: "The incoming tide — water rising and moving landward."),
        GlossaryTerm(term: "Ebb", meaning: "The outgoing tide — water falling and moving seaward."),
        GlossaryTerm(term: "Slack water", meaning: "The brief pause in tidal currents near high and low tide."),
        GlossaryTerm(term: "Chart datum", meaning: "The fixed low reference level that tide heights are measured from."),
        GlossaryTerm(term: "Amphidromic point", meaning: "A spot the tidal wave rotates around, where the range is near zero."),
        GlossaryTerm(term: "Tidal bore", meaning: "A wave of incoming tide that travels upstream along a river."),
        GlossaryTerm(term: "Tidal force", meaning: "The stretching difference in gravity across Earth that raises the tides."),
        GlossaryTerm(term: "Syzygy", meaning: "An alignment of Sun, Earth and Moon — at new or full moon."),
        GlossaryTerm(term: "Perigee", meaning: "The point in the Moon's orbit closest to Earth, boosting the tide."),
        GlossaryTerm(term: "King tide", meaning: "A popular name for the very highest tides of the year."),
        GlossaryTerm(term: "Intertidal zone", meaning: "The shore between high- and low-water marks, bared twice a day."),
        GlossaryTerm(term: "Constituent", meaning: "One of the regular rhythms (like M2 or K1) that add up to make the tide."),
        GlossaryTerm(term: "Lunar day", meaning: "The ~24h 50m it takes the Moon to return overhead."),
        GlossaryTerm(term: "Rule of twelfths", meaning: "A rough guide to how much water moves each hour between tides."),
    ]
}

// MARK: - Quiz

struct QuizQ: Identifiable {
    let id = UUID()
    let q: String
    let options: [String]
    let answer: Int
    let note: String
}

enum QuizBank {
    static let all: [QuizQ] = [
        QuizQ(q: "How many high tides do most coasts get each day?", options: ["One", "Two", "Four", "None"], answer: 1,
              note: "Two bulges of water, one under the Moon and one opposite, give most coasts two highs a day."),
        QuizQ(q: "Spring tides happen when…", options: ["The Moon is at a quarter", "It's springtime", "Sun and Moon line up", "The tide is small"], answer: 2,
              note: "At new and full moon the Sun and Moon pull together, making extra-large spring tides."),
        QuizQ(q: "How much later does high tide arrive each day?", options: ["Exactly on time", "About 50 minutes later", "2 hours earlier", "It's random"], answer: 1,
              note: "The lunar day is about 24h 50m, so highs come roughly 50 minutes later each day."),
        QuizQ(q: "Which coast has the world's largest tides?", options: ["Sydney Harbour", "Venice Lagoon", "Bay of Fundy", "Galveston Bay"], answer: 2,
              note: "The Bay of Fundy's funnel shape and resonance give ranges over 16 metres."),
        QuizQ(q: "About how strong is the Sun's tide compared with the Moon's?", options: ["Twice as strong", "Roughly half", "The same", "A hundredth"], answer: 1,
              note: "The Sun raises a tide about 46% as strong as the Moon's."),
        QuizQ(q: "A neap tide is…", options: ["The biggest tide", "A gentle tide at the quarter moons", "A tide that never turns", "A river wave"], answer: 1,
              note: "At the quarter moons the Sun partly cancels the Moon, giving gentle neap tides."),
        QuizQ(q: "A tidal bore is…", options: ["A boring tide", "A no-tide zone", "A wave that runs up a river", "A type of fish"], answer: 2,
              note: "Where a big tide meets a shallow river, it can form a wave that travels upstream."),
        QuizQ(q: "What raises the tides?", options: ["The Moon's total pull", "The difference in pull across Earth", "Ocean winds", "Earth's magnetism"], answer: 1,
              note: "It's the tidal force — the difference in gravity across Earth — that stretches the oceans."),
        QuizQ(q: "A diurnal tide has…", options: ["One high and one low a day", "Four highs a day", "No tide", "Only spring tides"], answer: 0,
              note: "Some basins, like the Gulf of Mexico, resonate to give just one tide a day."),
        QuizQ(q: "Tides are slowly making Earth's day…", options: ["Shorter", "Longer", "Stop", "Reverse"], answer: 1,
              note: "Tidal friction brakes Earth's spin — days lengthen about 1.8 ms per century."),
        QuizQ(q: "Tide heights are measured from…", options: ["Sea floor", "Chart datum", "Mountain tops", "The Moon"], answer: 1,
              note: "Chart datum is a fixed low reference, so listed tide heights are almost always positive."),
        QuizQ(q: "The far-side high tide exists because…", options: ["The Sun pushes water", "Earth is pulled away from the far ocean", "Wind piles it up", "Rivers feed it"], answer: 1,
              note: "The Moon pulls the solid Earth away from the far ocean, leaving a second bulge behind."),
    ]

    // A daily set of questions, seeded by the day so it changes.
    static func dailySet(count: Int, date: Date = Date()) -> [QuizQ] {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        var seed = UInt64(bitPattern: Int64(day &* 2654435761))
        var pool = all
        var out: [QuizQ] = []
        for _ in 0..<min(count, pool.count) {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            let idx = Int(seed >> 33) % pool.count
            out.append(pool.remove(at: idx))
        }
        return out
    }
}

// MARK: - Ranks & Badges

struct Rank { let name: String; let minXP: Int }

enum Ranks {
    static let all: [Rank] = [
        Rank(name: "Tide Curious", minXP: 0),
        Rank(name: "Shore Watcher", minXP: 60),
        Rank(name: "Tide Reader", minXP: 160),
        Rank(name: "Neap Navigator", minXP: 320),
        Rank(name: "Spring Chaser", minXP: 560),
        Rank(name: "Bore Rider", minXP: 880),
        Rank(name: "Moon Pilot", minXP: 1300),
        Rank(name: "Master of Tides", minXP: 1900),
    ]
    static func rank(for xp: Int) -> Rank { all.last { xp >= $0.minXP } ?? all[0] }
    static func next(after xp: Int) -> Rank? { all.first { $0.minXP > xp } }
}

struct Badge: Identifiable { let id: String; let name: String; let detail: String }

enum Badges {
    static let all: [Badge] = [
        Badge(id: "first_wave", name: "First Wave", detail: "Open the tide machine for the first time."),
        Badge(id: "moon_mover", name: "Moon Mover", detail: "Drag the Moon a full circle around Earth."),
        Badge(id: "spring_set", name: "Spring Setter", detail: "Line up the Sun and Moon for a spring tide."),
        Badge(id: "neap_set", name: "Neap Finder", detail: "Set the Sun and Moon crosswise for a neap tide."),
        Badge(id: "five_coasts", name: "Coast Hopper", detail: "Visit five different coasts."),
        Badge(id: "ten_coasts", name: "Coast Collector", detail: "Visit ten different coasts."),
        Badge(id: "all_coasts", name: "World Tour", detail: "Visit every coast in the atlas."),
        Badge(id: "favorite", name: "Home Waters", detail: "Set a home coast."),
        Badge(id: "diurnal", name: "Once a Day", detail: "Visit a diurnal coast with one tide a day."),
        Badge(id: "giant", name: "Giant Tide", detail: "Visit a coast with a range over 10 metres."),
        Badge(id: "read_five", name: "Well Read", detail: "Read five learn cards."),
        Badge(id: "read_all", name: "Tide Scholar", detail: "Read every learn card."),
        Badge(id: "quiz_pass", name: "Quiz Passer", detail: "Score 7 or more on the quiz."),
        Badge(id: "quiz_perfect", name: "Perfect Tide", detail: "Get a perfect quiz score."),
        Badge(id: "streak3", name: "Three Days", detail: "Open the app three days in a row."),
        Badge(id: "streak7", name: "Full Cycle", detail: "Keep a seven-day streak."),
        Badge(id: "personal", name: "Your Tides", detail: "Add your details for a personal tide profile."),
        Badge(id: "rank_master", name: "Tide Master", detail: "Reach the Master of Tides rank."),
        Badge(id: "first_log", name: "First Note", detail: "Write your first tide log entry."),
        Badge(id: "ten_logs", name: "Tide Diarist", detail: "Log ten tide observations."),
        Badge(id: "window_used", name: "Well Timed", detail: "Open a tide activity window."),
        Badge(id: "dawn_dusk", name: "Dawn & Dusk", detail: "See the shore scene at both day and night."),
        Badge(id: "night_owl", name: "Night Shore", detail: "Visit the living shore after dark."),
        Badge(id: "planner", name: "Tide Planner", detail: "Explore all of a coast's activity windows."),
        Badge(id: "first_species", name: "First Spot", detail: "Mark your first shore creature as spotted."),
        Badge(id: "ten_species", name: "Pool Watcher", detail: "Spot ten shore creatures."),
        Badge(id: "all_species", name: "Shore Naturalist", detail: "Spot every creature in Shore Life."),
        Badge(id: "zone_master", name: "Zone Master", detail: "Flood and drain the whole Zone Explorer."),
        Badge(id: "guide_read", name: "Field Ready", detail: "Finish your first field guide."),
        Badge(id: "guides_all", name: "Guide Collector", detail: "Finish every field guide."),
    ]
    static func by(id: String) -> Badge { all.first { $0.id == id } ?? all[0] }
}
