import Foundation

// One objective per calendar day, generated deterministically from the day
// number so it is stable all day and needs no network and no notifications.

enum ExpeditionKind {
    case reachDepth(Int)          // metres
    case findInZone(Int, Int)     // zone index, count
    case findBioluminescent(Int)  // count
    case findAny(Int)             // count
    case visitZone(Int)           // zone index
}

struct Expedition {
    let id: String
    let kind: ExpeditionKind
    let title: String
    let detail: String
    let target: Int
}

enum ExpeditionEngine {

    /// Deterministic objective for a given day index (days since era).
    static func today(dayIndex: Int) -> Expedition {
        let slot = ((dayIndex % 8) + 8) % 8
        switch slot {
        case 0:
            return Expedition(id: "d\(dayIndex)", kind: .findAny(3),
                              title: "Identify Three",
                              detail: "Identify 3 creatures you have never seen before.", target: 3)
        case 1:
            return Expedition(id: "d\(dayIndex)", kind: .reachDepth(1_000),
                              title: "Into the Dark",
                              detail: "Descend to 1,000 m, where sunlight ends.", target: 1_000)
        case 2:
            return Expedition(id: "d\(dayIndex)", kind: .findBioluminescent(2),
                              title: "Living Light",
                              detail: "Meet 2 creatures that make their own light.", target: 2)
        case 3:
            return Expedition(id: "d\(dayIndex)", kind: .findInZone(2, 2),
                              title: "Midnight Watch",
                              detail: "Find 2 creatures of the Midnight Zone.", target: 2)
        case 4:
            return Expedition(id: "d\(dayIndex)", kind: .reachDepth(4_000),
                              title: "Abyss Bound",
                              detail: "Descend to 4,000 m, onto the abyssal plains.", target: 4_000)
        case 5:
            return Expedition(id: "d\(dayIndex)", kind: .findInZone(1, 2),
                              title: "Twilight Survey",
                              detail: "Find 2 creatures of the Twilight Zone.", target: 2)
        case 6:
            let hadal = 4
            return Expedition(id: "d\(dayIndex)", kind: .visitZone(hadal),
                              title: "Trench Run",
                              detail: "Reach the \(Ocean.zone(hadal).name), past \(Ocean.zone(hadal).top.formattedDepth) m.",
                              target: Ocean.zone(hadal).top)
        default:
            return Expedition(id: "d\(dayIndex)", kind: .findAny(5),
                              title: "Field Day",
                              detail: "Identify 5 creatures you have never seen before.", target: 5)
        }
    }

    /// Current day index used for seeding.
    static func dayIndex(for date: Date = Date()) -> Int {
        Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
    }
}
