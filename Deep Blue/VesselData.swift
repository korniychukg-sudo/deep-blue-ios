import SwiftUI

// The five craft the player descends in. Each vessel gates how deep the
// Descent mode can go, how fast it sinks and how far its lamp reaches.

struct Vessel: Identifiable {
    let id: String
    let name: String
    let limit: Int          // metres the craft can reach
    let sinkSpeed: Double   // metres per second during descent
    let lampRadius: CGFloat // points; 0 = no lamp (daylight only)
    let unlockRank: Int     // rank number required (see RankSystem)
    let note: String        // one honest real-world sentence
    let accent: Color
    let art: String         // vessel_<id>.png

    var limitLabel: String { "\(limit.formattedDepth) m" }
}

enum Vessels {
    static let defaultID = "mask"

    static let all: [Vessel] = [
        Vessel(id: "mask", name: "Snorkel Mask", limit: 30, sinkSpeed: 12,
               lampRadius: 0, unlockRank: 1,
               note: "Nothing but a mask and a breath — the sunlit shallows are as far as you go.",
               accent: Sea.aqua, art: "vessel_mask"),
        Vessel(id: "scuba", name: "Scuba Rig", limit: 200, sinkSpeed: 20,
               lampRadius: 300, unlockRank: 2,
               note: "Compressed air buys far more time underwater than a held breath — real recreational scuba on air rarely passes about 40 m.",
               accent: Sea.teal, art: "vessel_scuba"),
        Vessel(id: "bathysphere", name: "Bathysphere", limit: 1_000, sinkSpeed: 35,
               lampRadius: 230, unlockRank: 3,
               note: "A steel ball on a cable — the 1930s design that first carried people into the dark.",
               accent: Sea.gold, art: "vessel_bathysphere"),
        Vessel(id: "submersible", name: "Deep Submersible", limit: 4_500, sinkSpeed: 60,
               lampRadius: 180, unlockRank: 5,
               note: "An Alvin-class research craft; the real Alvin has carried scientists into the deep since 1964.",
               accent: Sea.violet, art: "vessel_submersible"),
        Vessel(id: "fullocean", name: "Full-Ocean Sub", limit: 11_000, sinkSpeed: 90,
               lampRadius: 150, unlockRank: 7,
               note: "A full-ocean-depth titanium sphere — the class of craft that has visited Challenger Deep.",
               accent: Sea.coral, art: "vessel_fullocean"),
    ]

    static func byID(_ id: String) -> Vessel {
        all.first { $0.id == id } ?? all[0]
    }
}
