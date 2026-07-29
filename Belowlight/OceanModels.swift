import SwiftUI

// MARK: - Depth zone (one of the five ocean layers)

struct DepthZone: Identifiable {
    let id: Int              // 0...4, shallow -> deep
    let name: String
    let sci: String          // scientific name of the layer
    let top: Int             // metres
    let bottom: Int          // metres
    let tagline: String
    let blurb: String
    let light: String
    let temp: String
    let pressureText: String
    let facts: [String]
    let accent: Color
    let bg: String           // bg_zoneN
    let colors: [Color]      // vertical gradient for this layer

    var depthLabel: String {
        if bottom >= 11_000 { return "\(top.formattedDepth)–11,000 m" }
        return "\(top.formattedDepth)–\(bottom.formattedDepth) m"
    }
}

// MARK: - Conservation status

enum ConservationStatus: String {
    case leastConcern, nearThreatened, vulnerable, endangered, criticallyEndangered, dataDeficient

    var label: String {
        switch self {
        case .leastConcern:    return "Least Concern"
        case .nearThreatened:  return "Near Threatened"
        case .vulnerable:      return "Vulnerable"
        case .endangered:      return "Endangered"
        case .criticallyEndangered: return "Critically Endangered"
        case .dataDeficient:   return "Data Deficient"
        }
    }

    var color: Color {
        switch self {
        case .leastConcern:    return Sea.kelp
        case .nearThreatened:  return Sea.teal
        case .vulnerable:      return Sea.gold
        case .endangered:      return Sea.coral
        case .criticallyEndangered: return Color(red: 0.93, green: 0.29, blue: 0.28)
        case .dataDeficient:   return Sea.inkFaint
        }
    }

    /// Plain-English note shown under the pill.
    var note: String {
        switch self {
        case .leastConcern:    return "Widespread and not currently at risk."
        case .nearThreatened:  return "Close to qualifying as threatened."
        case .vulnerable:      return "Facing a high risk in the wild."
        case .endangered:      return "Facing a very high risk in the wild."
        case .criticallyEndangered: return "Facing an extremely high risk of extinction in the wild."
        case .dataDeficient:   return "Too little is known to judge its status — common for deep-sea life."
        }
    }
}

// MARK: - Creature

struct Creature: Identifiable {
    let id: String           // slug — matches creature_<slug>.png
    let name: String
    let sci: String
    let zone: Int            // index into zones
    let appear: Int          // depth (m) at which it surfaces in the dive
    let rangeTop: Int        // habitat range, metres
    let rangeBottom: Int
    let size: String
    let lengthMeters: Double     // typical adult length, for the size-vs-you comparison
    let diet: String
    let facts: [String]
    let conservation: ConservationStatus
    let whyItMatters: String
    let glows: Bool
    let accent: Color

    var rangeLabel: String {
        "\(rangeTop.formattedDepth)–\(rangeBottom.formattedDepth) m"
    }
}

// MARK: - Landmark (a human/reference point along the dive)

struct Landmark: Identifiable {
    let id: String
    let depth: Int
    let title: String
    let note: String
}

// MARK: - Award

struct Award: Identifiable {
    let id: String
    let title: String
    let detail: String
    let accent: Color
    let requirement: (BelowStore) -> Bool
    let progress: (BelowStore) -> Double   // 0...1
}

// MARK: - Helpers

extension Int {
    /// 1234 -> "1,234"
    var formattedDepth: String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.groupingSeparator = ","
        return f.string(from: NSNumber(value: self)) ?? "\(self)"
    }
}

/// Physical conditions at a given depth (approximate, for the dive HUD).
enum OceanPhysics {
    /// Pressure in atmospheres (1 atm at surface, +1 per 10 m).
    static func atmospheres(at depth: Int) -> Double {
        1.0 + Double(depth) / 10.0
    }
    /// A friendly, approximate temperature curve (°C).
    static func temperature(at depth: Int) -> Double {
        let d = Double(depth)
        if d <= 0 { return 20 }
        if d < 200 { return 20 - (d / 200.0) * 8 }        // 20 -> 12
        if d < 1000 { return 12 - ((d-200)/800.0) * 8 }    // 12 -> 4
        if d < 4000 { return 4 - ((d-1000)/3000.0) * 1.5 } // 4 -> 2.5
        return max(1.0, 2.5 - ((d-4000)/7000.0) * 1.5)     // 2.5 -> ~1
    }
    /// Fraction of surface sunlight remaining (0...1), steep exponential falloff.
    static func light(at depth: Int) -> Double {
        if depth <= 0 { return 1 }
        if depth >= 1000 { return 0 }
        return max(0, exp(-Double(depth) / 145.0))
    }
    static func tempText(at depth: Int) -> String {
        String(format: "%.1f°C", temperature(at: depth))
    }
    static func pressureText(at depth: Int) -> String {
        let a = atmospheres(at: depth)
        if a >= 100 { return String(format: "%.0f atm", a) }
        return String(format: "%.0f atm", a)
    }
    static func lightText(at depth: Int) -> String {
        let l = light(at: depth)
        if depth >= 1000 { return "None" }
        if l > 0.5 { return "Bright" }
        if l > 0.12 { return "Dim" }
        if l > 0.01 { return "Faint" }
        return "Near dark"
    }
}

// MARK: - Biome (a distinctive deep-sea habitat)

struct Biome: Identifiable {
    let id: String
    let name: String
    let depth: Int          // representative depth, metres
    let art: String         // scene_<id>.png
    let blurb: String
    let accent: Color
}
