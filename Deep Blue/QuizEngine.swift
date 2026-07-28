import Foundation

// The Learn tab's quiz. Most questions are derived from the creature data so they
// stay true if the data changes; the rest are written from the guides.

struct QuizQuestion: Identifiable {
    let id: String
    let prompt: String
    let options: [String]
    let answer: Int          // index into options
    let explanation: String
}

/// A tiny deterministic generator so a round is reproducible from its seed.
private struct SeededRNG {
    private var state: UInt64
    init(seed: Int) { state = UInt64(truncatingIfNeeded: seed) &* 2654435761 &+ 1 }
    mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
    mutating func int(_ upper: Int) -> Int {
        upper <= 0 ? 0 : Int(next() % UInt64(upper))
    }
}

private extension Array {
    func seededShuffled(_ rng: inout SeededRNG) -> [Element] {
        var a = self
        guard a.count > 1 else { return a }
        for i in stride(from: a.count - 1, to: 0, by: -1) {
            let j = rng.int(i + 1)
            a.swapAt(i, j)
        }
        return a
    }
}

enum QuizEngine {

    // MARK: - Authored questions (from the guides)

    static let authored: [QuizQuestion] = [
        QuizQuestion(id: "a1", prompt: "What causes the largest tides of the month?",
                     options: ["The Sun and Moon pulling in line", "The Moon at its furthest point",
                               "Strong offshore winds", "The Moon at a right angle to the Sun"],
                     answer: 0,
                     explanation: "At new and full Moon the Sun and Moon pull together, producing spring tides."),
        QuizQuestion(id: "a2", prompt: "Roughly how much does pressure rise for every 10 m of depth?",
                     options: ["One atmosphere", "Ten atmospheres", "A tenth of an atmosphere", "It does not change"],
                     answer: 0,
                     explanation: "Water is dense enough that just 10 m adds another atmosphere of pressure."),
        QuizQuestion(id: "a3", prompt: "Which colour of light penetrates seawater the furthest?",
                     options: ["Blue", "Red", "Yellow", "Orange"],
                     answer: 0,
                     explanation: "Red is absorbed within a few metres; blue reaches deepest, which is why the sea looks blue."),
        QuizQuestion(id: "a4", prompt: "What is marine snow?",
                     options: ["Falling dead matter from the surface", "Frozen sea spray",
                               "A type of plankton bloom", "Salt crystals forming at depth"],
                     answer: 0,
                     explanation: "It is a slow drift of dead plankton, mucus and fragments — the deep sea's main food supply."),
        QuizQuestion(id: "a5", prompt: "Hydrothermal vent communities get their energy from…",
                     options: ["Chemicals in the vent water", "Sunlight filtering down",
                               "Heat alone", "Plankton carried by currents"],
                     answer: 0,
                     explanation: "Bacteria strip energy from hydrogen sulphide — chemosynthesis, not photosynthesis."),
        QuizQuestion(id: "a6", prompt: "Why do many deep-sea fish lack a swim bladder?",
                     options: ["Gas spaces cannot survive the pressure", "They are too small to need one",
                               "They never leave the seafloor", "It would make them visible"],
                     answer: 0,
                     explanation: "Flesh equalises with pressure, but gas does not — so deep fish usually do without."),
        QuizQuestion(id: "a7", prompt: "What is the deep scattering layer?",
                     options: ["A band of migrating animals", "A layer of suspended sediment",
                               "A temperature boundary", "A field of hydrothermal vents"],
                     answer: 0,
                     explanation: "Sonar operators mistook this dense band of nightly migrating animals for the seafloor."),
        QuizQuestion(id: "a8", prompt: "How long can a whale fall support life on the seafloor?",
                     options: ["Decades", "A few days", "About a month", "Around a year"],
                     answer: 0,
                     explanation: "Bacteria working through the fats in the bones can sustain a community for fifty years."),
        QuizQuestion(id: "a9", prompt: "Why are so many deep-sea animals red?",
                     options: ["Red is invisible where there is no red light", "Red warns off predators",
                               "It helps them absorb heat", "It attracts mates"],
                     answer: 0,
                     explanation: "Red light does not reach the deep, so a red animal appears black — it is camouflage."),
        QuizQuestion(id: "a10", prompt: "What does TMAO do for deep-sea fish?",
                     options: ["Protects proteins from pressure", "Stores oxygen",
                               "Produces light", "Keeps them buoyant"],
                     answer: 0,
                     explanation: "It stabilises proteins against pressure, and its limit may set how deep a fish can live."),
        QuizQuestion(id: "a11", prompt: "What drives the global ocean conveyor?",
                     options: ["Differences in temperature and salinity", "The Moon's gravity",
                               "Wind alone", "The Earth's magnetic field"],
                     answer: 0,
                     explanation: "Cold, salty water sinks near the poles and creeps along the bottom for centuries."),
        QuizQuestion(id: "a12", prompt: "When a wave crosses the ocean, what actually travels?",
                     options: ["The energy", "The water", "The seafloor sediment", "The salt"],
                     answer: 0,
                     explanation: "Water moves in small circles and returns near where it started; the energy moves on."),
        QuizQuestion(id: "a13", prompt: "What is ocean acidification caused by?",
                     options: ["Absorbed carbon dioxide", "Industrial acid dumping",
                               "Melting sea ice", "Undersea volcanoes"],
                     answer: 0,
                     explanation: "Dissolved CO2 forms carbonic acid, making shell-building harder."),
        QuizQuestion(id: "a14", prompt: "Why is deep-sea damage so slow to heal?",
                     options: ["Deep life grows very slowly", "The water washes it away",
                               "Sediment buries it quickly", "It heals at a normal rate"],
                     answer: 0,
                     explanation: "Some deep corals are thousands of years old; what is destroyed may not return for centuries."),
        QuizQuestion(id: "a15", prompt: "How is most of the seafloor currently mapped?",
                     options: ["Coarsely, from satellites", "In detail, by ship sonar",
                               "By divers", "It is fully mapped in detail"],
                     answer: 0,
                     explanation: "Satellites infer shape from gravity, missing anything smaller than about a kilometre."),
    ]

    // MARK: - Generated questions (from the creature data)

    /// Builds data-derived questions. Deterministic for a given seed.
    static func generated(seed: Int) -> [QuizQuestion] {
        var rng = SeededRNG(seed: seed)
        var out: [QuizQuestion] = []
        let creatures = Ocean.creatures

        // 1) Which zone does X live in?
        for c in creatures.seededShuffled(&rng).prefix(10) {
            let correct = Ocean.zone(c.zone).name
            var wrong = Ocean.zones.map { $0.name }.filter { $0 != correct }.seededShuffled(&rng)
            wrong = Array(wrong.prefix(3))
            var opts = (wrong + [correct]).seededShuffled(&rng)
            if opts.count < 4 { opts = Array(Set(opts + Ocean.zones.map { $0.name })).seededShuffled(&rng) }
            // Guard: never emit a question where a string repeats among the options
            // (would show two identical-looking choices, one silently marked correct).
            guard Set(opts).count == opts.count else { continue }
            let idx = opts.firstIndex(of: correct) ?? 0
            out.append(QuizQuestion(
                id: "z_\(c.id)",
                prompt: "In which zone would you meet the \(c.name)?",
                options: opts, answer: idx,
                explanation: "The \(c.name) lives at \(c.rangeLabel), which puts it in the \(correct)."))
        }

        // 2) Which of these grows longest? (four creatures, one unambiguous winner)
        let sized = creatures.filter { $0.lengthMeters > 0 }.seededShuffled(&rng)
        for quad in stride(from: 0, to: min(24, sized.count - 3), by: 4) {
            let group = Array(sized[quad..<(quad + 4)])
            // Guard: every creature in the group must have a genuinely distinct
            // length, otherwise two of them would tie for "longest".
            guard Set(group.map { $0.lengthMeters }).count == group.count else { continue }
            let winner = group.max(by: { $0.lengthMeters < $1.lengthMeters })!
            let opts = group.map { $0.name }.seededShuffled(&rng)
            // Guard: two creatures sharing a display name would otherwise produce
            // a "which grows longest" question with two identical options.
            guard Set(opts).count == opts.count else { continue }
            let idx = opts.firstIndex(of: winner.name) ?? 0
            out.append(QuizQuestion(
                id: "s_\(group.map { $0.id }.joined(separator: "_"))",
                prompt: "Which of these grows longest?",
                options: opts, answer: idx,
                explanation: "\(winner.name) reaches about \(String(format: "%.2g", winner.lengthMeters)) m."))
        }

        // 3) Which of these makes its own light?
        let glowing = creatures.filter { $0.glows }.seededShuffled(&rng)
        let dark = creatures.filter { !$0.glows }.seededShuffled(&rng)
        for i in 0..<min(6, glowing.count) where dark.count >= 3 {
            let correct = glowing[i]
            let wrong = Array(dark.dropFirst(i * 3).prefix(3))
            guard wrong.count == 3 else { continue }
            let opts = (wrong.map { $0.name } + [correct.name]).seededShuffled(&rng)
            // Guard: a non-glowing distractor sharing a name with the glowing answer
            // (or with another distractor) would otherwise duplicate an option string.
            guard Set(opts).count == opts.count else { continue }
            let idx = opts.firstIndex(of: correct.name) ?? 0
            out.append(QuizQuestion(
                id: "g_\(correct.id)",
                prompt: "Which of these makes its own light?",
                options: opts, answer: idx,
                explanation: "The \(correct.name) is bioluminescent."))
        }

        return out
    }

    /// The full question pool for a given seed.
    static func pool(seed: Int = 0) -> [QuizQuestion] {
        generated(seed: seed) + authored
    }

    /// One round. `seed` should be the store's `quizRounds` counter.
    static func round(seed: Int, count: Int = 10) -> [QuizQuestion] {
        var rng = SeededRNG(seed: seed &+ 7919)
        let picked = pool(seed: seed).seededShuffled(&rng).prefix(count)
        return Array(picked)
    }
}
