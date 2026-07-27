import Foundation

// Turns abstract pressure into something bodily, and creature sizes into
// something you can picture next to yourself.

enum BodyScale {

    /// Du Bois body-surface-area estimate, in square metres.
    static func surfaceArea(heightCM: Double, weightKG: Double) -> Double {
        guard heightCM > 0, weightKG > 0 else { return 1.8 }
        return 0.007184 * pow(weightKG, 0.425) * pow(heightCM, 0.725)
    }

    /// Force of the water on a whole body at depth, in tonnes.
    /// Gauge pressure ≈ 1 atm per 10 m; 1 atm ≈ 10.1325 tonnes per square metre.
    static func tonnesOnBody(depth: Int, heightCM: Double, weightKG: Double) -> Double {
        let gaugeAtm = Double(max(0, depth)) / 10.0
        return gaugeAtm * 10.1325 * surfaceArea(heightCM: heightCM, weightKG: weightKG)
    }

    /// A friendly, bodily sentence about the pressure at this depth.
    static func pressurePhrase(depth: Int, heightCM: Double, weightKG: Double) -> String {
        let t = tonnesOnBody(depth: depth, heightCM: heightCM, weightKG: weightKG)
        if t < 1 { return "Barely more than a hug of water." }
        if t < 60 {
            return String(format: "About %.1f tonnes press on you here.", t)
        }
        let elephants = t / 6.0     // ~6 t for an African elephant
        if elephants < 1000 {
            return String(format: "Like %.0f elephants resting on you.", max(1, elephants.rounded()))
        }
        return String(format: "Around %.0f tonnes — far past what a body could take.", t)
    }

    /// How many times longer the creature is than the person.
    static func sizeRatio(creature: Creature, heightCM: Double) -> Double {
        let h = heightCM > 0 ? heightCM / 100.0 : 1.7
        guard h > 0 else { return 1 }
        return creature.lengthMeters / h
    }

    static func sizePhrase(creature: Creature, heightCM: Double) -> String {
        let r = sizeRatio(creature: creature, heightCM: heightCM)
        if r >= 1.15 {
            return String(format: "About %.1f× longer than you.", r)
        }
        if r <= 0.85 {
            let inv = r > 0 ? 1.0 / r : 1
            return String(format: "You are about %.1f× longer than it.", inv)
        }
        return "Just about your own length."
    }
}
