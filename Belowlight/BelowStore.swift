import SwiftUI
import Combine

final class BelowStore: ObservableObject {

    // Persisted state
    @Published private(set) var discovered: Set<String> = []
    @Published private(set) var deepestReached: Int = 0
    @Published private(set) var onboardingSeen: Bool = false

    // Settings
    @Published var bubblesOn: Bool = true { didSet { save() } }
    @Published var hapticsOn: Bool = true { didSet { save() } }
    @Published var showLatin: Bool = true { didSet { save() } }

    // v2 — expedition state
    @Published private(set) var xp: Int = 0
    @Published private(set) var currentVesselID: String = Vessels.defaultID
    @Published private(set) var zonesVisited: Set<Int> = []
    @Published private(set) var expeditionDoneDay: Int = -1
    @Published private(set) var expeditionHistory: [Int] = []

    // v2.1 — learning state
    @Published private(set) var guidesRead: Set<String> = []
    @Published private(set) var termsOpened: Set<String> = []
    @Published private(set) var quizBest: Int = 0
    @Published private(set) var quizRounds: Int = 0

    @Published var profileHeightCM: Double = 0 { didSet { save() } }
    @Published var profileWeightKG: Double = 0 { didSet { save() } }
    @Published var metric: Bool = true { didSet { save() } }

    private let key = "belowlight.state.v1"

    /// True while `load()` is populating state, so the `didSet { save() }`
    /// observers don't write partial state back to disk mid-load.
    private var isLoading = false

    init() { load() }

    // MARK: - Discovery

    /// Marks a creature discovered. Returns true only if it was newly found.
    @discardableResult
    func discover(_ id: String) -> Bool {
        guard !discovered.contains(id) else { return false }
        discovered.insert(id)
        xp += XPAward.creature
        if hapticsOn { Haptics.success() }
        save()
        refreshExpedition()
        return true
    }

    func isDiscovered(_ id: String) -> Bool { discovered.contains(id) }

    var discoveredCount: Int { discovered.count }

    var bioDiscoveredCount: Int {
        Ocean.creatures.filter { $0.glows && discovered.contains($0.id) }.count
    }

    func discoveredIn(_ zone: Int) -> Int {
        Ocean.creatures(inZone: zone).filter { discovered.contains($0.id) }.count
    }

    func totalIn(_ zone: Int) -> Int { Ocean.creatures(inZone: zone).count }

    func zoneComplete(_ zone: Int) -> Bool {
        let all = Ocean.creatures(inZone: zone)
        return !all.isEmpty && all.allSatisfy { discovered.contains($0.id) }
    }

    func zoneProgress(_ zone: Int) -> Double {
        let total = totalIn(zone)
        return total == 0 ? 0 : Double(discoveredIn(zone)) / Double(total)
    }

    var overallProgress: Double {
        Ocean.total == 0 ? 0 : Double(discoveredCount) / Double(Ocean.total)
    }

    // MARK: - Depth record

    func recordDepth(_ depth: Int) {
        let clamped = max(0, min(Ocean.maxDepth, depth))
        if clamped > deepestReached {
            let steps = (clamped / 500) - (deepestReached / 500)
            deepestReached = clamped
            if steps > 0 { xp += steps * XPAward.depthStep }
            markZoneVisited(Ocean.zoneIndex(forDepth: clamped))
            save()
            refreshExpedition()
        }
    }

    // MARK: - Awards

    func isAwardUnlocked(_ award: Award) -> Bool { award.requirement(self) }

    var unlockedAwardsCount: Int { Ocean.awards.filter { $0.requirement(self) }.count }

    // MARK: - Onboarding

    func markOnboardingSeen() {
        onboardingSeen = true
        save()
    }

    // MARK: - Reset

    func resetProgress() {
        discovered.removeAll()
        deepestReached = 0
        xp = 0
        currentVesselID = Vessels.defaultID
        zonesVisited.removeAll()
        expeditionDoneDay = -1
        expeditionHistory.removeAll()
        guidesRead.removeAll()
        termsOpened.removeAll()
        quizBest = 0
        quizRounds = 0
        save()
    }

    // MARK: - Rank & XP

    var rank: DiverRank { Ranks.rank(forXP: xp) }
    var nextRank: DiverRank? { Ranks.next(afterXP: xp) }
    var rankProgress: Double { Ranks.progress(xp: xp) }

    // MARK: - Vessel

    var vessel: Vessel { Vessels.byID(currentVesselID) }

    func isVesselUnlocked(_ v: Vessel) -> Bool { Ranks.isVesselUnlocked(v, xp: xp) }

    func selectVessel(_ id: String) {
        let v = Vessels.byID(id)
        guard isVesselUnlocked(v) else { return }
        currentVesselID = v.id
        save()
    }

    // MARK: - Zones

    func markZoneVisited(_ z: Int) {
        guard !zonesVisited.contains(z) else { return }
        zonesVisited.insert(z)
        xp += XPAward.zone
        save()
    }

    // MARK: - Profile

    var hasProfile: Bool { profileHeightCM > 0 && profileWeightKG > 0 }

    func setProfile(heightCM: Double, weightKG: Double) {
        profileHeightCM = heightCM
        profileWeightKG = weightKG
    }

    func clearProfile() {
        profileHeightCM = 0
        profileWeightKG = 0
    }

    // MARK: - Daily expedition

    var todayExpedition: Expedition {
        ExpeditionEngine.today(dayIndex: ExpeditionEngine.dayIndex())
    }

    var expeditionComplete: Bool {
        expeditionDoneDay == ExpeditionEngine.dayIndex()
    }

    /// How far along today's objective the diver is, in the objective's own units.
    var expeditionProgressValue: Int {
        switch todayExpedition.kind {
        case .reachDepth:
            return deepestReached
        case .visitZone(let z):
            return zonesVisited.contains(z) ? Ocean.zone(z).top : deepestReached
        case .findAny(let n):
            return min(discoveredCount, n)
        case .findBioluminescent(let n):
            return min(bioDiscoveredCount, n)
        case .findInZone(let z, let n):
            return min(discoveredIn(z), n)
        }
    }

    /// 0...1 fraction of today's objective.
    var expeditionFraction: Double {
        let t = Double(todayExpedition.target)
        guard t > 0 else { return 0 }
        return min(1, Double(expeditionProgressValue) / t)
    }

    /// Checks today's objective and banks the reward the first time it is met.
    func refreshExpedition() {
        guard !expeditionComplete else { return }
        let day = ExpeditionEngine.dayIndex()
        let met: Bool
        switch todayExpedition.kind {
        case .reachDepth(let d):            met = deepestReached >= d
        case .visitZone(let z):             met = zonesVisited.contains(z) || deepestReached >= Ocean.zone(z).top
        case .findAny(let n):               met = discoveredCount >= n
        case .findBioluminescent(let n):    met = bioDiscoveredCount >= n
        case .findInZone(let z, let n):     met = discoveredIn(z) >= n
        }
        guard met else { return }
        expeditionDoneDay = day
        if !expeditionHistory.contains(day) { expeditionHistory.append(day) }
        if expeditionHistory.count > 60 { expeditionHistory.removeFirst(expeditionHistory.count - 60) }
        xp += XPAward.expedition
        if hapticsOn { Haptics.success() }
        save()
    }

    // MARK: - Learning

    var guidesReadCount: Int { guidesRead.count }

    var guidesProgress: Double {
        Guides.count == 0 ? 0 : Double(guidesRead.count) / Double(Guides.count)
    }

    func isGuideRead(_ id: String) -> Bool { guidesRead.contains(id) }

    /// Marks a guide read. XP is awarded only the first time.
    func markGuideRead(_ id: String) {
        guard !guidesRead.contains(id) else { return }
        guidesRead.insert(id)
        xp += XPAward.guide
        save()
    }

    func markTermOpened(_ term: String) {
        guard !termsOpened.contains(term) else { return }
        termsOpened.insert(term)
        save()
    }

    /// Records a finished quiz round of 10 questions.
    func recordQuiz(score: Int) {
        quizRounds += 1
        if score > quizBest { quizBest = score }
        xp += score * XPAward.quiz
        if hapticsOn { Haptics.success() }
        save()
    }

    // MARK: - Persistence

    private struct Persist: Codable {
        var discovered: [String]
        var deepest: Int
        var onboarding: Bool
        var bubbles: Bool
        var haptics: Bool
        var latin: Bool
        // v2 — all optional so v1 saves still decode
        var xp: Int?
        var vessel: String?
        var zones: [Int]?
        var expDoneDay: Int?
        var expHistory: [Int]?
        var heightCM: Double?
        var weightKG: Double?
        var metric: Bool?
        // v2.1 — all optional so v1 and v2 saves still decode
        var guides: [String]?
        var terms: [String]?
        var quizBest: Int?
        var quizRounds: Int?
    }

    private func save() {
        guard !isLoading else { return }
        let p = Persist(discovered: Array(discovered), deepest: deepestReached,
                        onboarding: onboardingSeen, bubbles: bubblesOn,
                        haptics: hapticsOn, latin: showLatin,
                        xp: xp, vessel: currentVesselID, zones: Array(zonesVisited),
                        expDoneDay: expeditionDoneDay, expHistory: expeditionHistory,
                        heightCM: profileHeightCM, weightKG: profileWeightKG,
                        metric: metric,
                        guides: Array(guidesRead), terms: Array(termsOpened),
                        quizBest: quizBest, quizRounds: quizRounds)
        if let data = try? JSONEncoder().encode(p) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        isLoading = true
        defer { isLoading = false }
        if let data = UserDefaults.standard.data(forKey: key),
           let p = try? JSONDecoder().decode(Persist.self, from: data) {
            discovered = Set(p.discovered)
            deepestReached = p.deepest
            onboardingSeen = p.onboarding
            bubblesOn = p.bubbles
            hapticsOn = p.haptics
            showLatin = p.latin
            xp = p.xp ?? 0
            currentVesselID = p.vessel ?? Vessels.defaultID
            zonesVisited = Set(p.zones ?? [])
            expeditionDoneDay = p.expDoneDay ?? -1
            expeditionHistory = p.expHistory ?? []
            guidesRead = Set(p.guides ?? [])
            termsOpened = Set(p.terms ?? [])
            quizBest = p.quizBest ?? 0
            quizRounds = p.quizRounds ?? 0
            profileHeightCM = p.heightCM ?? 0
            profileWeightKG = p.weightKG ?? 0
            metric = p.metric ?? true
        }

        // Backfill zones for saves made before zone tracking existed (or a
        // v1 save with no `zones` at all, or no save at all): any zone whose
        // top is at or below the deepest dive already made must have been
        // passed through. Zone 0 always qualifies (top == 0), which also
        // covers brand-new installs. This only seeds the set — it awards no
        // retroactive XP — so existing users don't suddenly gain XP on
        // upgrade, but "Every Layer" and the Trench Run expedition become
        // reachable again.
        for z in Ocean.zones where z.top <= deepestReached {
            zonesVisited.insert(z.id)
        }
    }
}

// MARK: - Haptics

enum Haptics {
    static func success() {
        let g = UINotificationFeedbackGenerator()
        g.notificationOccurred(.success)
    }
    static func light() {
        let g = UIImpactFeedbackGenerator(style: .light)
        g.impactOccurred()
    }
    static func soft() {
        let g = UIImpactFeedbackGenerator(style: .soft)
        g.impactOccurred(intensity: 0.6)
    }
}
