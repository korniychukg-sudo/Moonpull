import SwiftUI
import Combine

enum Units: String { case meters, feet }

struct TideLogEntry: Codable, Identifiable {
    var id: String = UUID().uuidString
    var coastID: String
    var date: Date
    var stateWord: String     // e.g. "Rising", "High tide"
    var heightNote: String    // e.g. "+1.4 m"
    var note: String
    var mood: String          // one of a small set of chips
}

final class TideStore: ObservableObject {
    @Published var onboardingSeen: Bool

    @Published var xp: Int
    @Published var earnedBadges: Set<String>
    @Published var visitedCoasts: Set<String>
    @Published var readCards: Set<String>
    @Published var favorites: Set<String>
    @Published var homeCoastID: String?
    @Published var bestQuizScore: Int

    @Published var streakCount: Int
    @Published var lastOpenDay: Int   // ordinal day

    // settings
    @Published var units: Units
    @Published var hapticsOn: Bool

    // personal profile
    @Published var birthYear: Int      // 0 = unset
    @Published var bodyWeightKg: Int   // 0 = unset

    // model interaction achievements
    @Published var moonCircled: Bool
    @Published var springSet: Bool
    @Published var neapSet: Bool

    // tide log + scene achievements
    @Published var logs: [TideLogEntry]
    @Published var seenDayScene: Bool
    @Published var seenNightScene: Bool

    // shore life + guides
    @Published var spottedSpecies: Set<String>
    @Published var readGuides: Set<String>
    @Published var checkedItems: Set<String>

    // transient: latest badge to celebrate
    @Published var freshBadge: Badge? = nil

    private let d = UserDefaults.standard
    private enum K {
        static let onboard = "it_onboard"
        static let xp = "it_xp"
        static let badges = "it_badges"
        static let visited = "it_visited"
        static let read = "it_read"
        static let fav = "it_fav"
        static let home = "it_home"
        static let bestQuiz = "it_bestquiz"
        static let streak = "it_streak"
        static let lastDay = "it_lastday"
        static let units = "it_units"
        static let haptics = "it_haptics"
        static let birth = "it_birth"
        static let weight = "it_weight"
        static let moonCircled = "it_mooncircled"
        static let springSet = "it_spring"
        static let neapSet = "it_neap"
        static let logs = "it_logs"
        static let seenDay = "it_seenday"
        static let seenNight = "it_seennight"
        static let spotted = "it_spotted"
        static let guidesRead = "it_guidesread"
        static let checked = "it_checked"
        static let xpTokens = "it_xptokens"
        static let seeded = "it_seeded"
    }

    // One-shot XP grants for toggleable actions — re-toggling never re-earns.
    private var xpTokens: Set<String> = []
    private func grantXPOnce(_ token: String, _ xp: Int) {
        guard !xpTokens.contains(token) else { return }
        xpTokens.insert(token)
        d.set(Array(xpTokens), forKey: K.xpTokens)
        addXP(xp)
    }

    init() {
        onboardingSeen = d.bool(forKey: K.onboard)
        xp = d.integer(forKey: K.xp)
        earnedBadges = Set(d.stringArray(forKey: K.badges) ?? [])
        visitedCoasts = Set(d.stringArray(forKey: K.visited) ?? [])
        readCards = Set(d.stringArray(forKey: K.read) ?? [])
        favorites = Set(d.stringArray(forKey: K.fav) ?? [])
        homeCoastID = d.string(forKey: K.home)
        bestQuizScore = d.integer(forKey: K.bestQuiz)
        streakCount = d.integer(forKey: K.streak)
        lastOpenDay = d.integer(forKey: K.lastDay)
        birthYear = d.integer(forKey: K.birth)
        bodyWeightKg = d.integer(forKey: K.weight)
        moonCircled = d.bool(forKey: K.moonCircled)
        springSet = d.bool(forKey: K.springSet)
        neapSet = d.bool(forKey: K.neapSet)
        seenDayScene = d.bool(forKey: K.seenDay)
        seenNightScene = d.bool(forKey: K.seenNight)
        if let data = d.data(forKey: K.logs),
           let list = try? JSONDecoder().decode([TideLogEntry].self, from: data) {
            logs = list
        } else { logs = [] }
        spottedSpecies = Set(d.stringArray(forKey: K.spotted) ?? [])
        xpTokens = Set(d.stringArray(forKey: K.xpTokens) ?? [])
        readGuides = Set(d.stringArray(forKey: K.guidesRead) ?? [])
        checkedItems = Set(d.stringArray(forKey: K.checked) ?? [])

        if d.object(forKey: K.seeded) == nil {
            hapticsOn = true
            units = .meters
            d.set(true, forKey: K.haptics)
            d.set(Units.meters.rawValue, forKey: K.units)
            d.set(true, forKey: K.seeded)
        } else {
            hapticsOn = d.bool(forKey: K.haptics)
            units = Units(rawValue: d.string(forKey: K.units) ?? "meters") ?? .meters
        }

        registerOpenStreak()
    }

    // MARK: streak

    private func registerOpenStreak() {
        let today = Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 0
        if lastOpenDay == 0 {
            streakCount = 1
        } else if today == lastOpenDay {
            // same day, no change
        } else if today == lastOpenDay + 1 {
            streakCount += 1
        } else {
            streakCount = 1
        }
        lastOpenDay = today
        d.set(streakCount, forKey: K.streak)
        d.set(lastOpenDay, forKey: K.lastDay)
        if streakCount >= 3 { award("streak3") }
        if streakCount >= 7 { award("streak7") }
    }

    // MARK: onboarding

    func markOnboardingSeen() {
        onboardingSeen = true
        d.set(true, forKey: K.onboard)
    }

    // MARK: XP & badges

    func addXP(_ n: Int) {
        let before = Ranks.rank(for: xp).name
        xp += n
        d.set(xp, forKey: K.xp)
        if Ranks.rank(for: xp).name != before, Ranks.rank(for: xp).name == "Master of Tides" {
            award("rank_master")
        }
    }

    func award(_ id: String) {
        guard !earnedBadges.contains(id) else { return }
        earnedBadges.insert(id)
        d.set(Array(earnedBadges), forKey: K.badges)
        addXP(20)
        freshBadge = Badges.by(id: id)
    }

    func clearFreshBadge() { freshBadge = nil }

    // MARK: coasts

    func visit(_ coast: Coast) {
        let isNew = !visitedCoasts.contains(coast.id)
        if isNew {
            visitedCoasts.insert(coast.id)
            d.set(Array(visitedCoasts), forKey: K.visited)
            addXP(8)
        }
        if visitedCoasts.count >= 5 { award("five_coasts") }
        if visitedCoasts.count >= 10 { award("ten_coasts") }
        if visitedCoasts.count >= CoastCatalog.all.count { award("all_coasts") }
        if coast.type == .diurnal { award("diurnal") }
        if coast.meanRange >= 10 { award("giant") }
    }

    func isVisited(_ id: String) -> Bool { visitedCoasts.contains(id) }

    func toggleFavorite(_ id: String) {
        if favorites.contains(id) { favorites.remove(id) }
        else { favorites.insert(id); grantXPOnce("fav_" + id, 2) }
        d.set(Array(favorites), forKey: K.fav)
    }
    func isFavorite(_ id: String) -> Bool { favorites.contains(id) }

    func setHome(_ id: String?) {
        homeCoastID = id
        if let id = id { d.set(id, forKey: K.home); award("favorite") }
        else { d.removeObject(forKey: K.home) }
    }

    // MARK: learn

    func markRead(_ id: String) {
        let isNew = !readCards.contains(id)
        if isNew {
            readCards.insert(id)
            d.set(Array(readCards), forKey: K.read)
            addXP(6)
        }
        if readCards.count >= 5 { award("read_five") }
        if readCards.count >= LearnCatalog.all.count { award("read_all") }
    }
    func isRead(_ id: String) -> Bool { readCards.contains(id) }

    // MARK: quiz

    func recordQuiz(score: Int, total: Int) {
        if score > bestQuizScore {
            bestQuizScore = score
            d.set(bestQuizScore, forKey: K.bestQuiz)
        }
        addXP(score * 4)
        if score >= 7 { award("quiz_pass") }
        if score == total { award("quiz_perfect") }
    }

    // MARK: model achievements

    func noteMoonCircled() {
        guard !moonCircled else { return }
        moonCircled = true; d.set(true, forKey: K.moonCircled); award("moon_mover")
    }
    func noteSpring() {
        award("first_wave")
        guard !springSet else { return }
        springSet = true; d.set(true, forKey: K.springSet); award("spring_set")
    }
    func noteNeap() {
        guard !neapSet else { return }
        neapSet = true; d.set(true, forKey: K.neapSet); award("neap_set")
    }
    func noteModelOpened() { award("first_wave") }

    // MARK: personal

    func setPersonal(birthYear by: Int, weightKg w: Int) {
        birthYear = by; bodyWeightKg = w
        d.set(by, forKey: K.birth); d.set(w, forKey: K.weight)
        if by > 0 || w > 0 { award("personal") }
    }
    var hasPersonal: Bool { birthYear > 0 || bodyWeightKg > 0 }

    // MARK: tide log

    func addLog(_ entry: TideLogEntry) {
        logs.insert(entry, at: 0)
        persistLogs()
        addXP(5)
        award("first_log")
        if logs.count >= 10 { award("ten_logs") }
    }
    func deleteLog(_ id: String) {
        logs.removeAll { $0.id == id }
        persistLogs()
    }
    private func persistLogs() {
        if let data = try? JSONEncoder().encode(logs) { d.set(data, forKey: K.logs) }
    }
    func logCount(for coastID: String) -> Int { logs.filter { $0.coastID == coastID }.count }

    // MARK: scene + window achievements

    func noteSceneSeen(isNight: Bool) {
        if isNight && !seenNightScene { seenNightScene = true; d.set(true, forKey: K.seenNight); award("night_owl") }
        if !isNight && !seenDayScene { seenDayScene = true; d.set(true, forKey: K.seenDay) }
        if seenDayScene && seenNightScene { award("dawn_dusk") }
    }
    func noteWindowOpened() { award("window_used") }
    func notePlannerExplored() { award("planner") }

    // MARK: shore life

    func toggleSpotted(_ id: String) {
        if spottedSpecies.contains(id) {
            spottedSpecies.remove(id)
        } else {
            spottedSpecies.insert(id)
            grantXPOnce("sp_" + id, 4)
            award("first_species")
            if spottedSpecies.count >= 10 { award("ten_species") }
            if spottedSpecies.count >= ShoreLifeCatalog.all.count { award("all_species") }
        }
        d.set(Array(spottedSpecies), forKey: K.spotted)
    }

    func noteZoneMastered() { award("zone_master") }

    // MARK: guides

    func markGuideRead(_ id: String) {
        guard !readGuides.contains(id) else { return }
        readGuides.insert(id)
        d.set(Array(readGuides), forKey: K.guidesRead)
        addXP(8)
        award("guide_read")
        if readGuides.count >= GuideCatalog.all.count { award("guides_all") }
    }

    func toggleChecklistItem(_ key: String) {
        if checkedItems.contains(key) { checkedItems.remove(key) }
        else { checkedItems.insert(key) }
        d.set(Array(checkedItems), forKey: K.checked)
    }

    // MARK: settings

    func setUnits(_ u: Units) { units = u; d.set(u.rawValue, forKey: K.units) }
    func setHaptics(_ v: Bool) { hapticsOn = v; d.set(v, forKey: K.haptics) }

    // MARK: derived

    var rank: Rank { Ranks.rank(for: xp) }
    var nextRank: Rank? { Ranks.next(after: xp) }
    var rankProgress: Double {
        let r = rank
        guard let n = nextRank else { return 1 }
        return Double(xp - r.minXP) / Double(n.minXP - r.minXP)
    }

    // metres -> display string in chosen units
    func lengthString(_ metres: Double, decimals: Int = 1) -> String {
        switch units {
        case .meters: return String(format: "%.\(decimals)f m", metres)
        case .feet:   return String(format: "%.\(decimals)f ft", metres * 3.28084)
        }
    }
}
