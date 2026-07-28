// Diver ranks. XP is earned by exploring; each rank is a title, and some
// ranks hand over the keys to a deeper-diving craft.

struct DiverRank: Identifiable {
    var id: Int { number }
    let number: Int
    let name: String
    let xp: Int          // XP required to hold this rank
}

enum XPAward {
    static let creature = 5      // discovering a creature
    static let depthStep = 3     // per 500 m of new personal-best depth
    static let expedition = 15   // completing the daily expedition
    static let zone = 10         // entering a zone for the first time
    static let quiz = 2          // a correct quiz answer
    static let guide = 6         // reading a guide for the first time
}

enum Ranks {
    static let all: [DiverRank] = [
        DiverRank(number: 1, name: "Snorkeler",          xp: 0),
        DiverRank(number: 2, name: "Free Diver",         xp: 40),
        DiverRank(number: 3, name: "Scuba Diver",        xp: 100),
        DiverRank(number: 4, name: "Technical Diver",    xp: 180),
        DiverRank(number: 5, name: "Submersible Pilot",  xp: 300),
        DiverRank(number: 6, name: "Deep Explorer",      xp: 450),
        DiverRank(number: 7, name: "Trench Pioneer",     xp: 650),
        DiverRank(number: 8, name: "Master of the Abyss", xp: 900),
    ]

    static func rank(forXP xp: Int) -> DiverRank {
        var current = all[0]
        for r in all where xp >= r.xp { current = r }
        return current
    }

    static func next(afterXP xp: Int) -> DiverRank? {
        all.first { $0.xp > xp }
    }

    /// 0...1 progress from the current rank's threshold to the next one.
    static func progress(xp: Int) -> Double {
        let cur = rank(forXP: xp)
        guard let nxt = next(afterXP: xp) else { return 1 }
        let span = Double(nxt.xp - cur.xp)
        guard span > 0 else { return 1 }
        return min(1, max(0, Double(xp - cur.xp) / span))
    }

    static func unlockedVessels(xp: Int) -> [Vessel] {
        let n = rank(forXP: xp).number
        return Vessels.all.filter { $0.unlockRank <= n }
    }

    static func isVesselUnlocked(_ v: Vessel, xp: Int) -> Bool {
        rank(forXP: xp).number >= v.unlockRank
    }
}
