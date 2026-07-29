import Foundation

// MARK: - Intertidal zones

enum ShoreZone: String, CaseIterable, Identifiable {
    case splash, high, mid, low, subtidal
    var id: String { rawValue }

    var name: String {
        switch self {
        case .splash:   return "Splash Zone"
        case .high:     return "High Shore"
        case .mid:      return "Mid Shore"
        case .low:      return "Low Shore"
        case .subtidal: return "Subtidal Fringe"
        }
    }
    var blurb: String {
        switch self {
        case .splash:   return "Wetted only by spray and the biggest tides. A near-desert where just a few specialists cling on."
        case .high:     return "Covered briefly at high tide. Long hours of sun and wind — home to the toughest shells."
        case .mid:      return "Flooded and drained twice most days. The classic barnacle-and-mussel belt."
        case .low:      return "Bared only around low tide. Lush, crowded and the richest hunting ground for tidepoolers."
        case .subtidal: return "Almost never uncovered. Glimpsed at extreme low tides — a window into the true sea floor."
        }
    }
    // Fraction of the shore height where this band sits (0 bottom .. 1 top).
    var bandRange: (low: Double, high: Double) {
        switch self {
        case .splash:   return (0.84, 1.00)
        case .high:     return (0.64, 0.84)
        case .mid:      return (0.42, 0.64)
        case .low:      return (0.20, 0.42)
        case .subtidal: return (0.00, 0.20)
        }
    }
}

// MARK: - Species

struct ShoreSpecies: Identifiable {
    let id: String
    let name: String
    let zone: ShoreZone
    let sizeText: String
    let whenToLook: String
    let where_: String
    let facts: [String]
    var art: String { "life_\(id)" }
}

enum ShoreLifeCatalog {
    static let all: [ShoreSpecies] = [
        // ---- Splash zone ----
        ShoreSpecies(id: "lichen", name: "Sea Lichen", zone: .splash, sizeText: "Patches to 10 cm",
            whenToLook: "Visible at any tide", where_: "Painting the driest rock in orange and grey",
            facts: ["Not a plant but a partnership — a fungus farming algae inside itself.",
                    "The orange splash-zone lichens can live for decades.",
                    "Its bands are so reliable that scientists use them to mark the top of the shore."]),
        ShoreSpecies(id: "periwinkle", name: "Rough Periwinkle", zone: .splash, sizeText: "To 1.5 cm",
            whenToLook: "Visible at any tide", where_: "Wedged in dry cracks and crevices",
            facts: ["Can seal its shell door and survive weeks without the sea.",
                    "Gives birth to live young instead of laying eggs — rare for a sea snail.",
                    "Breathes with a simple lung, halfway to becoming a land snail."]),
        ShoreSpecies(id: "sandhopper", name: "Sand Hopper", zone: .splash, sizeText: "To 2 cm",
            whenToLook: "Best in the evening", where_: "Under drying seaweed on the strandline",
            facts: ["Leaps many times its body length when uncovered.",
                    "Navigates home using the sun and the slope of the beach.",
                    "An army of hoppers can clear a beach of rotting weed in days."]),
        // ---- High shore ----
        ShoreSpecies(id: "barnacle", name: "Acorn Barnacle", zone: .high, sizeText: "To 1.5 cm",
            whenToLook: "Feeding when covered", where_: "Cemented to open rock in their thousands",
            facts: ["A crustacean that glued its head to the rock and kicks food in with its legs.",
                    "Its cement is one of the strongest natural glues known.",
                    "Watch a flooded barnacle: the 'lid' opens and feathery legs sweep the water."]),
        ShoreSpecies(id: "limpet", name: "Common Limpet", zone: .high, sizeText: "To 6 cm",
            whenToLook: "Grazing at high tide", where_: "Clamped to rock, often in a home scar",
            facts: ["Wanders to graze when the tide is in, then returns to the exact same spot.",
                    "Its rasping tongue is made of one of the hardest biological materials ever measured.",
                    "Grinds its shell edge into the rock to make a perfect watertight seat."]),
        ShoreSpecies(id: "dogwhelk", name: "Dog Whelk", zone: .high, sizeText: "To 4 cm",
            whenToLook: "Best at low tide", where_: "Stalking barnacle beds",
            facts: ["Drills through barnacle and mussel shells with acid and a rasping tongue.",
                    "One meal can take it two days of patient drilling.",
                    "Shell colour records its diet — mussel-eaters darken."]),
        ShoreSpecies(id: "chiton", name: "Chiton", zone: .high, sizeText: "To 3 cm",
            whenToLook: "Best at low tide", where_: "Pressed into damp hollows and pool edges",
            facts: ["Wears eight armour plates and can roll up like a woodlouse.",
                    "Some chitons see with hundreds of tiny eyes made of rock mineral.",
                    "Has barely changed shape in 400 million years."]),
        // ---- Mid shore ----
        ShoreSpecies(id: "mussel", name: "Blue Mussel", zone: .mid, sizeText: "To 10 cm",
            whenToLook: "Visible at any tide", where_: "In dense beds on rock and pier legs",
            facts: ["Anchors itself with silky threads it spins like a spider.",
                    "A single mussel filters up to 25 litres of seawater a day.",
                    "Mussel beds shelter hundreds of smaller shore creatures."]),
        ShoreSpecies(id: "shorecrab", name: "Shore Crab", zone: .mid, sizeText: "Shell to 8 cm",
            whenToLook: "Best at low tide", where_: "Under stones and weed — lift gently, put back",
            facts: ["Sheds its whole shell to grow, emerging soft and hiding until it hardens.",
                    "Can regrow a lost claw over a few moults.",
                    "Females carry thousands of eggs under their folded tail."]),
        ShoreSpecies(id: "beadlet", name: "Beadlet Anemone", zone: .mid, sizeText: "To 5 cm",
            whenToLook: "Open when covered", where_: "A red blob on drained rock; a flower in pools",
            facts: ["Folds its tentacles away at low tide to keep from drying out.",
                    "Fights neighbours in slow motion with special blue stinging beads.",
                    "May stay on the same rock for years."]),
        ShoreSpecies(id: "wrack", name: "Bladder Wrack", zone: .mid, sizeText: "Fronds to 1 m",
            whenToLook: "Visible at any tide", where_: "Draped over the mid shore rocks",
            facts: ["Paired gas bladders float its fronds toward the light at high tide.",
                    "You can age a wrack roughly by counting bladder pairs along a frond.",
                    "A drying wrack blanket keeps the shore beneath it cool and alive."]),
        ShoreSpecies(id: "prawn", name: "Rock Pool Prawn", zone: .mid, sizeText: "To 6 cm",
            whenToLook: "Best at low tide", where_: "Hanging in clear pools, near weed cover",
            facts: ["Nearly transparent — watch for its shadow on the pool floor instead.",
                    "Walks forward slowly but escapes backward with lightning tail-flips.",
                    "Picks parasites and scraps off other pool animals like a tiny cleaner."]),
        ShoreSpecies(id: "topshell", name: "Purple Top Shell", zone: .mid, sizeText: "To 3 cm",
            whenToLook: "Best at low tide", where_: "Grazing film off damp rock and pools",
            facts: ["Its pearly spiral shows through as the outer shell wears — a built-in gem.",
                    "Moves surprisingly fast for a snail when the tide returns.",
                    "A favourite home for hermit crabs once empty."]),
        // ---- Low shore ----
        ShoreSpecies(id: "starfish", name: "Common Starfish", zone: .low, sizeText: "To 30 cm",
            whenToLook: "Best at low tide", where_: "In pools and under overhangs",
            facts: ["Pries mussels open, then slides its stomach inside to digest them.",
                    "Walks on hundreds of tiny water-powered tube feet.",
                    "Can regrow a lost arm — and some can regrow a body from one arm."]),
        ShoreSpecies(id: "urchin", name: "Green Sea Urchin", zone: .low, sizeText: "To 5 cm",
            whenToLook: "Best at low tide", where_: "Nestled in pool floors and rock hollows",
            facts: ["Chews rock and kelp with a five-toothed jaw called Aristotle's lantern.",
                    "Decorates itself with shell bits and weed as a sun hat.",
                    "Its spines swivel on ball joints to point at threats."]),
        ShoreSpecies(id: "brittlestar", name: "Brittle Star", zone: .low, sizeText: "Arms to 10 cm",
            whenToLook: "Best at low tide", where_: "Under stones, arms poking from crevices",
            facts: ["Rows itself along with whip-like arms — much faster than a starfish.",
                    "Drops an arm to escape and grows it back later.",
                    "Often hides its body and fishes with two raised arms."]),
        ShoreSpecies(id: "snakelocks", name: "Snakelocks Anemone", zone: .low, sizeText: "To 8 cm",
            whenToLook: "Best at low tide", where_: "Sunny pools — it rarely folds its tentacles",
            facts: ["Its green glow comes from algae living inside its tentacles.",
                    "Prefers sunlit pools so its algae can feed it sugar.",
                    "The sting is stronger than the beadlet's — look, don't touch."]),
        ShoreSpecies(id: "blenny", name: "Shanny Blenny", zone: .low, sizeText: "To 15 cm",
            whenToLook: "Best at low tide", where_: "Peering from pool crevices",
            facts: ["Can breathe air and sit out a low tide under a damp stone.",
                    "Fathers guard the eggs until they hatch.",
                    "Watches you back — blennies track movement outside their pool."]),
        ShoreSpecies(id: "hermit", name: "Hermit Crab", zone: .low, sizeText: "To 4 cm",
            whenToLook: "Best at low tide", where_: "Marching along pool floors in borrowed shells",
            facts: ["Queues up with other hermits to swap shells in size order.",
                    "A soft curled tail grips the inside of its borrowed home.",
                    "Some carry a small anemone on the shell as a bodyguard."]),
        ShoreSpecies(id: "cushionstar", name: "Cushion Star", zone: .low, sizeText: "To 5 cm",
            whenToLook: "Best at low tide", where_: "Under stones and ledges in damp shade",
            facts: ["A pocket-sized starfish shaped like a plump biscuit.",
                    "Many start life male and later become female.",
                    "Feeds on the invisible film of microbes coating the rock."]),
        ShoreSpecies(id: "sealettuce", name: "Sea Lettuce", zone: .low, sizeText: "Sheets to 30 cm",
            whenToLook: "Visible at any tide", where_: "Bright green sheets in pools and on sand",
            facts: ["Only two cells thick — the sea's tissue paper.",
                    "A favourite salad of grazing snails and urchins.",
                    "Glows emerald when backlit by a low sun."]),
        ShoreSpecies(id: "goby", name: "Rock Goby", zone: .low, sizeText: "To 12 cm",
            whenToLook: "Best at low tide", where_: "Darting across pool floors",
            facts: ["Its fused fins form a suction cup for gripping wave-washed rock.",
                    "Changes shade to match the pool floor in minutes.",
                    "Hunts by short dashes — freeze and it will resettle near your feet."]),
        // ---- Subtidal fringe ----
        ShoreSpecies(id: "kelp", name: "Oarweed Kelp", zone: .subtidal, sizeText: "To 2 m",
            whenToLook: "Only at extreme lows", where_: "The glossy forest at the tide's edge",
            facts: ["Kelp forests shelter more life per metre than almost any sea habitat.",
                    "Its rubbery stipe bends with breakers that would snap a tree.",
                    "Grips rock with a claw-like holdfast, not roots — it drinks the sea itself."]),
        ShoreSpecies(id: "octopus", name: "Common Octopus", zone: .subtidal, sizeText: "Arms to 1 m",
            whenToLook: "Only at extreme lows", where_: "A lucky find in deep pools — look for a midden of shells",
            facts: ["Squeezes through any gap larger than its beak.",
                    "Changes colour and texture faster than a blink.",
                    "Tidies crab shells into a pile outside its den — the giveaway to spot one."]),
        ShoreSpecies(id: "spongecrust", name: "Breadcrumb Sponge", zone: .subtidal, sizeText: "Crusts to 20 cm",
            whenToLook: "Only at extreme lows", where_: "Green-orange crusts under low ledges",
            facts: ["One of the simplest animals alive — no organs, just a living filter.",
                    "Pumps hundreds of litres of water a day through tiny chimneys.",
                    "Smells of gunpowder when touched — hence the old collectors' name."]),
        ShoreSpecies(id: "dahlia", name: "Dahlia Anemone", zone: .subtidal, sizeText: "To 15 cm",
            whenToLook: "Only at extreme lows", where_: "Deep, still pools below the kelp line",
            facts: ["The giant of shore anemones, banded like its garden namesake.",
                    "Sticks shell grit to its column as camouflage when closed.",
                    "Can swallow a whole crab and spit out the cleaned shell."]),
        ShoreSpecies(id: "seahare", name: "Sea Hare", zone: .subtidal, sizeText: "To 20 cm",
            whenToLook: "Only at extreme lows", where_: "Browsing weed at the lowest water",
            facts: ["A giant sea slug with rabbit-ear scent horns.",
                    "Releases a harmless purple ink cloud when startled.",
                    "Grazes seaweed and takes on the colour of what it eats."]),
        // ---- Shore birds & visitors (tied to tide state) ----
        ShoreSpecies(id: "oystercatcher", name: "Oystercatcher", zone: .mid, sizeText: "To 45 cm",
            whenToLook: "Feeding on the ebb", where_: "Probing the freshly bared shore",
            facts: ["Its carrot-orange bill is a chisel for mussels and a probe for worms.",
                    "Each bird learns either to stab or to hammer shells — a family trade.",
                    "Follows the tide out to feed and roosts through the high."]),
        ShoreSpecies(id: "curlew", name: "Curlew", zone: .low, sizeText: "To 60 cm",
            whenToLook: "Feeding on the ebb", where_: "Striding the wet flats at low water",
            facts: ["The long down-curved bill reaches worms no other bird can touch.",
                    "Its bubbling call is the sound of an estuary low tide.",
                    "Times its whole day by the tide, not the sun."]),
        ShoreSpecies(id: "gull", name: "Herring Gull", zone: .splash, sizeText: "To 60 cm",
            whenToLook: "Visible at any tide", where_: "Patrolling the strandline and dropping shells",
            facts: ["Drops cockles and crabs onto rock from height to crack them open.",
                    "Paddles its feet on wet sand to fool worms into surfacing.",
                    "Can drink seawater — special glands strain out the salt."]),
        ShoreSpecies(id: "seal", name: "Harbour Seal", zone: .subtidal, sizeText: "To 1.8 m",
            whenToLook: "Hauled out at low tide", where_: "Resting on offshore rocks and sandbanks",
            facts: ["Hauls out to rest on banks the low tide uncovers — then swims off with the flood.",
                    "Can sleep underwater, surfacing to breathe without waking.",
                    "Whiskers sense the wake a fish left seconds before."]),
    ]

    static func by(id: String) -> ShoreSpecies { all.first { $0.id == id } ?? all[0] }
    static func inZone(_ z: ShoreZone) -> [ShoreSpecies] { all.filter { $0.zone == z } }
}

// MARK: - Guides

struct GuideSection {
    let title: String
    let paragraphs: [String]
}

struct FieldGuide: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let minutes: Int
    let intro: String
    let sections: [GuideSection]
    let checklist: [String]        // empty if none
    let safety: String?            // callout, if any
    var art: String { "guide_\(id)" }
}

enum GuideCatalog {
    static let all: [FieldGuide] = [
        FieldGuide(id: "safety", title: "Exploring Tide Pools Safely",
            subtitle: "Come home with stories, not scares", minutes: 5,
            intro: "A rocky shore at low tide is one of the best wild places on Earth — and it rewards a little respect. A few habits keep every visit safe.",
            sections: [
                GuideSection(title: "Know the tide before you go", paragraphs: [
                    "Check the time of low water and plan to arrive an hour or so before it. That gives you the falling tide — the safe direction — and the best of the bared shore.",
                    "Give yourself a hard turnaround time. When the tide turns, water can return through gullies behind you before it reaches your feet."]),
                GuideSection(title: "Move like a shore creature", paragraphs: [
                    "Wet rock and weed are slick. Keep your weight low, step on bare rock rather than weed, and keep hands free — a small bag beats carried buckets.",
                    "Watch a few waves before turning your back on the sea. On swelly days, one set can run far beyond the rest."]),
                GuideSection(title: "Mind the edges", paragraphs: [
                    "Cliff bases, causeways and sandbars are where cut-off happens. Note your escape route as you go out, and take the first tide of doubt as your answer.",
                    "Soft mud is a real hazard on flat estuary shores — if a step sinks past the ankle, back out the way you came."]),
            ],
            checklist: [],
            safety: "This app's tide model is educational. For a real outing, always check an official local tide table and local warnings."),
        FieldGuide(id: "kit", title: "What to Bring to the Shore",
            subtitle: "A pocket kit for tidepoolers", minutes: 4,
            intro: "You need surprisingly little to explore a shore well — the trick is bringing the right little.",
            sections: [
                GuideSection(title: "The essentials", paragraphs: [
                    "Grippy footwear that can get wet is the single best piece of kit. Add a windproof layer — shores are colder than car parks — and you're mostly set.",
                    "A phone in a zip bag covers photos, tide times and the walk home."]),
                GuideSection(title: "The nice-to-haves", paragraphs: [
                    "A clear pot or jar turns any find into a viewing tank — always return the water and the animal to the same pool.",
                    "A small mirror bounces sunlight into shaded crevices where the shy things live."]),
            ],
            checklist: ["Grippy wet-friendly footwear", "Windproof layer", "Phone in a waterproof bag",
                        "Tide time noted + turnaround alarm", "Clear pot or jar for viewing",
                        "Small torch or mirror for crevices", "Water and a snack", "A bag for any litter you find"],
            safety: nil),
        FieldGuide(id: "reading", title: "How to Read a Beach",
            subtitle: "The shore is a book — here's the alphabet", minutes: 6,
            intro: "Every shore writes its story in lines and bands. Once you can read them, you'll never see 'just a beach' again.",
            sections: [
                GuideSection(title: "The strandline", paragraphs: [
                    "That ribbon of weed and flotsam is the high-tide signature — the sea's own tide mark. Multiple lines mean recent tides of different heights: the highest is the last spring tide.",
                    "The strandline is a habitat in itself: lift weed gently and sand hoppers scatter. Birds patrol it like a buffet."]),
                GuideSection(title: "The zones", paragraphs: [
                    "Look at a rocky shore from a distance and you'll see horizontal bands of colour — black lichen, grey barnacles, brown wrack, pink weed. Each band marks how long that height spends underwater.",
                    "This zonation is the tide made visible. The app's Zone Explorer shows who lives in each band."]),
                GuideSection(title: "Wet sand tells time", paragraphs: [
                    "A wide glassy apron of wet sand means the tide is out and falling or freshly turned. Dry sand right to the water means the tide is high or rising over a steep beach.",
                    "Ripples, pools and channels show where water drains — and where it will race back first."]),
            ],
            checklist: [],
            safety: nil),
        FieldGuide(id: "etiquette", title: "Tidepooling Etiquette",
            subtitle: "Leave the shore as you found it", minutes: 4,
            intro: "A tide pool is a whole city that resets twice a day. Good guests keep it thriving for the next tide — and the next visitor.",
            sections: [
                GuideSection(title: "Handle with care — or not at all", paragraphs: [
                    "Watching beats touching. If you do pick something up, keep it low over the pool, wet your hands first, and put it back exactly where it was within a minute.",
                    "Never pull a gripping animal — a limpet or anemone forced off its rock is often doomed. If it resists, it stays."]),
                GuideSection(title: "Turn stones back", paragraphs: [
                    "The underside of a stone is a ceiling for a whole community. Lift toward you (a shield if something startles), look, and roll it back the same way — seaweed side up."]),
                GuideSection(title: "Take nothing living", paragraphs: [
                    "Shells with hermits, weed that's attached, 'empty' urchin tests that aren't — when in doubt, photograph it and leave it. Take litter instead; the shore will thank you."]),
            ],
            checklist: [],
            safety: nil),
        FieldGuide(id: "beachcombing", title: "Beachcombing Finds",
            subtitle: "What the tide left for you", minutes: 6,
            intro: "Every high tide is a delivery. The strandline sorts the sea's lost property — and most finds have a story you can read on the spot.",
            sections: [
                GuideSection(title: "Cases and capsules", paragraphs: [
                    "Leathery pouches with curly corner tendrils are 'mermaid's purses' — egg cases of sharks and rays. Hold one to the light: an empty window means a successful hatch.",
                    "Spongy balls of stacked capsules are whelk egg masses; each capsule held dozens of eggs, and the first hatchlings ate the rest."]),
                GuideSection(title: "Shells with histories", paragraphs: [
                    "A neat round hole in a shell is a whelk's drill mark — the shore's most common crime scene. Chipped edges tell of gulls and crabs instead.",
                    "A shell wearing a pale spiral scar once carried a hermit crab; a shell crusted with tubes and barnacles had a long second life as someone's home."]),
                GuideSection(title: "Weathered treasures", paragraphs: [
                    "Sea glass is broken glass tumbled frosted-smooth over decades — greens and whites are common, blues are lucky days.",
                    "Driftwood pitted with pencil-round tunnels met shipworms at sea. Cuttlebones, urchin tests and by-the-wind sailors arrive after storms."]),
            ],
            checklist: [],
            safety: nil),
        FieldGuide(id: "photo", title: "Photographing the Shore",
            subtitle: "Tide + light = the shot", minutes: 5,
            intro: "The same beach is a different world every hour. Photographers who read the tide get pictures the postcard racks never see.",
            sections: [
                GuideSection(title: "Work the golden windows", paragraphs: [
                    "The app's Golden Hour window plus a low tide is the jackpot: wet sand becomes a mirror for the sky, and reflections double every subject.",
                    "Shoot low — crouch to the wet sand and let the sheen fill the bottom of the frame."]),
                GuideSection(title: "Pools are light traps", paragraphs: [
                    "A still pool photographs two ways: aim steep to see through to the life below, or aim shallow to catch pure sky reflection. Circle it slowly and watch the surface flip between the two.",
                    "Overcast days are gifts here — clouds are a giant softbox and the pool colours glow."]),
                GuideSection(title: "Let the tide animate", paragraphs: [
                    "On the flood, set up on a safe rock and shoot the same frame each minute — water writing new lines around the same stones.",
                    "Streaming ebb channels smear into silk with a long exposure; brace the phone on a rock at dusk."]),
            ],
            checklist: [],
            safety: "Waves outrank photographs. Keep your tide margin, and never turn your back on a rising sea for a shot."),
        FieldGuide(id: "planning", title: "Planning a Shore Day",
            subtitle: "Build a day around the tide", minutes: 5,
            intro: "The secret to a great shore day is simple: you don't fit the tide around your plans — you fit your plans around the tide.",
            sections: [
                GuideSection(title: "Start from low water", paragraphs: [
                    "Find the day's low tide and anchor everything to it: arrive 1–2 hours before, explore the falling shore, be at the lowest edge for the turn, then let the flood walk you back up the beach.",
                    "Spring tides (new and full moon) uncover the most shore — the app's Machine tab shows why."]),
                GuideSection(title: "Stack the windows", paragraphs: [
                    "Check the Tide Windows list for the day: a low tide inside daylight for pools, a golden hour for photos, a turn for the rod. Two windows that overlap make the day.",
                    "Diurnal coasts get one generous cycle a day; semidiurnal coasts give you a morning and an evening chance."]),
                GuideSection(title: "Have a high-tide plan", paragraphs: [
                    "High water is for the long lunch, the headland walk, the harbour watch — and for watching birds pushed up the beach toward you by the rising water.",
                    "Log the day in your Tide Log before you leave; the next visit starts smarter."]),
            ],
            checklist: ["Low-water time anchored in the plan", "Arrive 1–2 h before low",
                        "Turnaround time set", "Tide Windows checked", "High-tide backup plan",
                        "Tide Log entry made"],
            safety: nil),
    ]

    static func by(id: String) -> FieldGuide { all.first { $0.id == id } ?? all[0] }
}
