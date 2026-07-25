import SwiftUI
import Combine

final class DeepStore: ObservableObject {

    // Persisted state
    @Published private(set) var discovered: Set<String> = []
    @Published private(set) var deepestReached: Int = 0
    @Published private(set) var onboardingSeen: Bool = false

    // Settings
    @Published var bubblesOn: Bool = true { didSet { save() } }
    @Published var hapticsOn: Bool = true { didSet { save() } }
    @Published var showLatin: Bool = true { didSet { save() } }

    private let key = "deepblue.state.v1"

    init() { load() }

    // MARK: - Discovery

    /// Marks a creature discovered. Returns true only if it was newly found.
    @discardableResult
    func discover(_ id: String) -> Bool {
        guard !discovered.contains(id) else { return false }
        discovered.insert(id)
        if hapticsOn { Haptics.success() }
        save()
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
            deepestReached = clamped
            save()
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
    }

    private func save() {
        let p = Persist(discovered: Array(discovered), deepest: deepestReached,
                        onboarding: onboardingSeen, bubbles: bubblesOn,
                        haptics: hapticsOn, latin: showLatin)
        if let data = try? JSONEncoder().encode(p) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let p = try? JSONDecoder().decode(Persist.self, from: data) else { return }
        discovered = Set(p.discovered)
        deepestReached = p.deepest
        onboardingSeen = p.onboarding
        bubblesOn = p.bubbles
        hapticsOn = p.haptics
        showLatin = p.latin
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
