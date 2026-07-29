import SwiftUI

// All factual content for Belowlight. Depths are approximate real-world figures.

enum Ocean {

    static let maxDepth = 11_000   // metres — dive floor (Challenger Deep ≈ 10,935 m)

    // MARK: - Zones

    static let zones: [DepthZone] = [
        DepthZone(
            id: 0, name: "Sunlight Zone", sci: "Epipelagic",
            top: 0, bottom: 200,
            tagline: "The bright surface layer",
            blurb: "Sunlight floods this thin top layer, so it is the only part of the ocean where plants and algae can grow. Almost every creature we know best — from turtles to great whites — lives here, and it holds the vast majority of ocean life.",
            light: "Bright to fading", temp: "20 → 12 °C", pressureText: "1 → 21 atm",
            facts: [
                "Though it holds most ocean life, it is barely 200 m thick — a sliver of the whole ocean.",
                "Photosynthesis by tiny drifting plankton here produces a large share of Earth's oxygen.",
                "Warm, wind-mixed water keeps this layer the most active and colourful part of the sea."
            ],
            accent: Sea.aqua, bg: "bg_zone1",
            colors: [Sea.surface, Sea.shallow]),

        DepthZone(
            id: 1, name: "Twilight Zone", sci: "Mesopelagic",
            top: 200, bottom: 1000,
            tagline: "The dim blue dusk",
            blurb: "Only a faint blue glow reaches this layer, and it fades to black by the bottom. Too dark for plants, it becomes the realm of bioluminescence — living light — and of the largest animal migration on Earth.",
            light: "Dim to none", temp: "12 → 4 °C", pressureText: "21 → 101 atm",
            facts: [
                "Every night countless animals rise from here to feed near the surface, then sink back by dawn — the daily vertical migration.",
                "Many residents make their own light to lure prey, find mates or vanish by counter-illumination.",
                "Eyes here are often huge, tuned to catch the last scraps of blue light."
            ],
            accent: Sea.teal, bg: "bg_zone2",
            colors: [Sea.shallow, Sea.deep]),

        DepthZone(
            id: 2, name: "Midnight Zone", sci: "Bathypelagic",
            top: 1000, bottom: 4000,
            tagline: "Eternal darkness",
            blurb: "No sunlight ever reaches here. The water is cold and still, and food is so scarce that hunters evolve enormous mouths and stretchy stomachs to swallow anything they find — it may be their only meal for weeks.",
            light: "Total darkness", temp: "≈ 4 °C", pressureText: "101 → 401 atm",
            facts: [
                "The only light is made by living things — a lure, a spark, a glowing belly.",
                "Bodies are soft and watery to withstand pressure hundreds of times that at the surface.",
                "Meals arrive as 'marine snow' — a slow drift of dead matter falling from above."
            ],
            accent: Sea.violet, bg: "bg_zone3",
            colors: [Sea.deep, Sea.abyss]),

        DepthZone(
            id: 3, name: "Abyssal Zone", sci: "Abyssopelagic",
            top: 4000, bottom: 6000,
            tagline: "The flat, frozen plains",
            blurb: "This near-freezing layer covers the vast, flat abyssal plains that make up most of Earth's solid surface. Life is sparse and slow — but around hydrothermal vents, whole communities thrive with no sunlight at all.",
            light: "None", temp: "≈ 2 °C", pressureText: "401 → 601 atm",
            facts: [
                "The abyssal plains are among the flattest, least-explored places on the planet.",
                "At hydrothermal vents, bacteria feed on chemicals instead of sunlight, powering vent ecosystems.",
                "Animals here often grow slowly and live long lives in the steady, frigid dark."
            ],
            accent: Sea.kelp, bg: "bg_zone4",
            colors: [Sea.abyss, Sea.trench]),

        DepthZone(
            id: 4, name: "Hadal Zone", sci: "Hadalpelagic",
            top: 6000, bottom: 11_000,
            tagline: "The deep trenches",
            blurb: "Named after Hades, this is the ocean's deepest realm — the great trenches that plunge past 6,000 m. Pressure is crushing, over a thousand times that at the surface, yet a surprising handful of specialised animals still make it home.",
            light: "None", temp: "1 → 4 °C", pressureText: "601 → 1,100 atm",
            facts: [
                "The Mariana Trench's Challenger Deep, near 10,935 m, is the deepest known point in any ocean.",
                "Pressure here would crush a submarine unbuilt for it — yet snailfish swim about unharmed.",
                "Trenches trap falling food, so scavengers can gather in surprising numbers."
            ],
            accent: Sea.coral, bg: "bg_zone5",
            colors: [Sea.trench, Color(red: 0.006, green: 0.024, blue: 0.063)]),
    ]

    static func zone(_ i: Int) -> DepthZone { zones[max(0, min(zones.count-1, i))] }

    static func zoneIndex(forDepth depth: Int) -> Int {
        for z in zones where depth < z.bottom { return z.id }
        return zones.count - 1
    }

    // MARK: - Creatures (50)

    static let creatures: [Creature] = [
        // ---------------- Sunlight ----------------
        Creature(id: "man_o_war", name: "Portuguese Man o' War", sci: "Physalia physalis",
                 zone: 0, appear: 2, rangeTop: 0, rangeBottom: 10,
                 size: "Float ~30 cm; tentacles to 30 m", lengthMeters: 0.3, diet: "Small fish, plankton",
                 facts: [
                    "It isn't one animal but a floating colony of tiny specialised creatures working as one.",
                    "A gas-filled float sails it across the sea, while stinging tentacles trail far below.",
                    "Its sting is painful to humans and can remain active even after it washes ashore."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "Its drifting colonies feed sea turtles and the strange violet snails that eat nothing else.",
                 glows: false, accent: Sea.violet),
        Creature(id: "moon_jelly", name: "Moon Jellyfish", sci: "Aurelia aurita",
                 zone: 0, appear: 12, rangeTop: 0, rangeBottom: 200,
                 size: "Bell 25–40 cm across", lengthMeters: 0.4, diet: "Plankton, tiny fish, eggs",
                 facts: [
                    "You can see straight through its bell to the four horseshoe-shaped rings inside.",
                    "It drifts with the current rather than swimming, pulsing only to stay near the surface.",
                    "Jellyfish have no brain, heart or bones — just a simple net of nerves."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "A staple food for leatherback turtles and ocean sunfish, and a bloom-former when seas are disturbed.",
                 glows: true, accent: Sea.glow),
        Creature(id: "giant_clam", name: "Giant Clam", sci: "Tridacna gigas",
                 zone: 0, appear: 18, rangeTop: 0, rangeBottom: 20,
                 size: "Up to 1.2 m", lengthMeters: 1.2, diet: "Algae it farms in its own flesh",
                 facts: [
                    "It can live more than a century anchored to one spot on the reef.",
                    "Colourful algae live inside its mantle and feed it with sunlight.",
                    "The largest shells weigh as much as two adult people."
                 ],
                 conservation: .criticallyEndangered,
                 whyItMatters: "It farms algae in its own flesh and builds reef structure that outlives it by centuries.",
                 glows: false, accent: Sea.teal),
        Creature(id: "herring", name: "Atlantic Herring", sci: "Clupea harengus",
                 zone: 0, appear: 35, rangeTop: 0, rangeBottom: 200,
                 size: "Up to 45 cm", lengthMeters: 0.35, diet: "Plankton, fish larvae",
                 facts: [
                    "They gather in schools of billions — among the largest animal groupings on Earth.",
                    "Silvery mirror-like sides scatter light, helping the school confuse predators.",
                    "Herring are a keystone food fish, feeding cod, seabirds, seals and whales alike."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "One of the great forage fish — the link between plankton and nearly every larger predator in the North Atlantic.",
                 glows: false, accent: Sea.aqua),
        Creature(id: "sea_angel", name: "Sea Angel", sci: "Clione limacina",
                 zone: 0, appear: 45, rangeTop: 0, rangeBottom: 500,
                 size: "Up to 5 cm", lengthMeters: 0.05, diet: "Sea butterflies (small snails)",
                 facts: [
                    "A snail that gave up its shell and swims with two tiny wings.",
                    "It looks delicate but hunts its cousins with hidden grasping tentacles.",
                    "Vast numbers of them drift through cold polar seas."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "A shell-less snail that eats only one prey, and a sensitive indicator of ocean acidification.",
                 glows: false, accent: Sea.coral),
        Creature(id: "sea_turtle", name: "Green Sea Turtle", sci: "Chelonia mydas",
                 zone: 0, appear: 55, rangeTop: 0, rangeBottom: 110,
                 size: "Shell up to 1.2 m", lengthMeters: 1.2, diet: "Seagrass, algae",
                 facts: [
                    "Adults are mostly vegetarian, and their fat turns green — hence the name.",
                    "They can rest underwater for hours, slowing their heart to save oxygen.",
                    "Females return to the very beach where they hatched to lay their own eggs."
                 ],
                 conservation: .endangered,
                 whyItMatters: "Grazing keeps seagrass meadows healthy, and those meadows are a nursery for countless other species.",
                 glows: false, accent: Sea.kelp),
        Creature(id: "sailfish", name: "Atlantic Sailfish", sci: "Istiophorus albicans",
                 zone: 0, appear: 70, rangeTop: 0, rangeBottom: 350,
                 size: "Up to 3 m", lengthMeters: 3.0, diet: "Sardines, squid, anchovies",
                 facts: [
                    "Often called the fastest fish in the sea, capable of short bursts around 100 km/h.",
                    "It raises its huge sail-like fin to herd bait fish and to look bigger to rivals.",
                    "Its colours flash and change in seconds, likely to signal excitement while hunting."
                 ],
                 conservation: .vulnerable,
                 whyItMatters: "A fast surface predator whose hunting drives bait fish into the balls that seabirds depend on.",
                 glows: false, accent: Sea.aqua),
        Creature(id: "hammerhead", name: "Great Hammerhead", sci: "Sphyrna mokarran",
                 zone: 0, appear: 85, rangeTop: 0, rangeBottom: 300,
                 size: "Up to 6 m", lengthMeters: 4.5, diet: "Rays, fish, squid",
                 facts: [
                    "Its wide head spreads its electric sensors, sweeping the seabed like a detector.",
                    "Eyes at each end of the 'hammer' give it superb all-round vision.",
                    "It pins stingrays to the bottom with the flat of its head."
                 ],
                 conservation: .criticallyEndangered,
                 whyItMatters: "A reef and coastal predator, and among the sharks most heavily taken for the fin trade.",
                 glows: false, accent: Sea.aqua),
        Creature(id: "great_white", name: "Great White Shark", sci: "Carcharodon carcharias",
                 zone: 0, appear: 100, rangeTop: 0, rangeBottom: 1200,
                 size: "Up to 6 m", lengthMeters: 4.6, diet: "Seals, fish, other sharks",
                 facts: [
                    "It senses the faint electric fields of hidden prey through pores in its snout.",
                    "Warm muscles let it stay active in cold water, unlike most cold-blooded fish.",
                    "Though feared, it hunts mainly seals and rarely takes an interest in people."
                 ],
                 conservation: .vulnerable,
                 whyItMatters: "A top predator whose presence shapes where seals feed, rippling through the whole coastal system.",
                 glows: false, accent: Sea.aqua),
        Creature(id: "manta", name: "Giant Manta Ray", sci: "Mobula birostris",
                 zone: 0, appear: 125, rangeTop: 0, rangeBottom: 1000,
                 size: "Wingspan up to 7 m", lengthMeters: 5.5, diet: "Plankton, tiny fish",
                 facts: [
                    "The largest ray in the world, yet it feeds only on some of the tiniest prey.",
                    "It funnels plankton into its mouth with two paddle-like fins on its head.",
                    "Mantas have the largest brain of any fish and appear to recognise themselves."
                 ],
                 conservation: .endangered,
                 whyItMatters: "A filter feeder that concentrates plankton into nutrients, and a keystone of reef tourism economies.",
                 glows: false, accent: Sea.teal),
        Creature(id: "whale_shark", name: "Whale Shark", sci: "Rhincodon typus",
                 zone: 0, appear: 130, rangeTop: 0, rangeBottom: 1900,
                 size: "Up to 18 m", lengthMeters: 12.0, diet: "Plankton, small fish",
                 facts: [
                    "The largest fish alive — and a harmless filter feeder.",
                    "The pattern of spots on its back is unique, like a fingerprint.",
                    "It can filter over 6,000 litres of water an hour through its gills."
                 ],
                 conservation: .endangered,
                 whyItMatters: "The largest fish alive, and a filter feeder whose gatherings mark the richest plankton blooms.",
                 glows: false, accent: Sea.teal),
        Creature(id: "dolphin", name: "Common Dolphin", sci: "Delphinus delphis",
                 zone: 0, appear: 155, rangeTop: 0, rangeBottom: 280,
                 size: "1.7–2.4 m", lengthMeters: 2.2, diet: "Fish, squid",
                 facts: [
                    "It hunts using echolocation, reading the echoes of its own clicks to 'see' in murk.",
                    "Pods can number in the thousands, leaping and riding the bow waves of ships.",
                    "Each dolphin has a signature whistle — in effect, its own name."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "Cooperative hunters whose herding of fish shoals creates feeding chances for seabirds and other predators.",
                 glows: false, accent: Sea.aqua),
        Creature(id: "orca", name: "Orca", sci: "Orcinus orca",
                 zone: 0, appear: 175, rangeTop: 0, rangeBottom: 300,
                 size: "Up to 9 m", lengthMeters: 7.0, diet: "Fish, seals, whales",
                 facts: [
                    "The ocean's top predator, hunting in coordinated family pods.",
                    "Each pod has its own dialect of calls, passed down through generations.",
                    "Different populations specialise — some eat only fish, others only mammals."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "A top predator whose local populations specialise so strongly they may be separate species in the making.",
                 glows: false, accent: Sea.ink),

        // ---------------- Twilight ----------------
        Creature(id: "comb_jelly", name: "Comb Jelly", sci: "Ctenophora",
                 zone: 1, appear: 240, rangeTop: 0, rangeBottom: 3000,
                 size: "1–15 cm", lengthMeters: 0.08, diet: "Plankton, tiny larvae",
                 facts: [
                    "Rows of beating hair-like combs push it along, splitting light into rainbows.",
                    "That shimmer is not bioluminescence — it is light scattering off moving combs.",
                    "Many species do also glow blue-green when disturbed."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "A voracious plankton predator that has reshaped entire seas where it has been introduced.",
                 glows: true, accent: Sea.glow),
        Creature(id: "sunfish", name: "Ocean Sunfish", sci: "Mola mola",
                 zone: 1, appear: 260, rangeTop: 0, rangeBottom: 600,
                 size: "Up to 3 m tall, 1,000 kg", lengthMeters: 2.0, diet: "Jellyfish, salps",
                 facts: [
                    "The heaviest bony fish alive, shaped like a giant swimming head.",
                    "It basks on its side at the surface to re-warm after deep, cold feeding dives.",
                    "A single female can carry hundreds of millions of eggs — more than any other vertebrate."
                 ],
                 conservation: .vulnerable,
                 whyItMatters: "It moves huge quantities of jellyfish through the food web, and hosts entire communities of parasites and cleaner fish.",
                 glows: false, accent: Sea.aqua),
        Creature(id: "nautilus", name: "Chambered Nautilus", sci: "Nautilus pompilius",
                 zone: 1, appear: 300, rangeTop: 100, rangeBottom: 700,
                 size: "Shell up to 25 cm", lengthMeters: 0.25, diet: "Shrimp, carrion",
                 facts: [
                    "Its coiled shell has survived almost unchanged for hundreds of millions of years.",
                    "It floats by adjusting gas in the sealed chambers behind it.",
                    "Around ninety small tentacles feel for food in the dark."
                 ],
                 conservation: .vulnerable,
                 whyItMatters: "A lineage almost unchanged for hundreds of millions of years, now heavily collected for its shell.",
                 glows: false, accent: Sea.gold),
        Creature(id: "lanternfish", name: "Lanternfish", sci: "Myctophidae",
                 zone: 1, appear: 320, rangeTop: 200, rangeBottom: 1000,
                 size: "2–15 cm", lengthMeters: 0.1, diet: "Plankton",
                 facts: [
                    "Rows of light organs dot its belly, glowing to hide its shape from below.",
                    "Lanternfish may be the most numerous vertebrates on Earth, in the trillions.",
                    "They rise hundreds of metres each night to feed, sinking back before dawn."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "Perhaps the most abundant vertebrate on Earth, and the engine of the nightly migration that pumps carbon into the deep.",
                 glows: true, accent: Sea.glow),
        Creature(id: "hatchetfish", name: "Marine Hatchetfish", sci: "Sternoptychidae",
                 zone: 1, appear: 420, rangeTop: 200, rangeBottom: 1500,
                 size: "2–12 cm", lengthMeters: 0.07, diet: "Plankton, small crustaceans",
                 facts: [
                    "Its thin, silvery body looks just like the blade of a hatchet.",
                    "Belly lights match the faint glow above so predators below see nothing.",
                    "Tube-shaped eyes point permanently upward, watching for prey against the light."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "A key link between plankton and larger twilight-zone hunters, and a textbook case of counter-illumination.",
                 glows: true, accent: Sea.glow),
        Creature(id: "siphonophore", name: "Giant Siphonophore", sci: "Praya dubia",
                 zone: 1, appear: 480, rangeTop: 200, rangeBottom: 1000,
                 size: "Up to 40 m", lengthMeters: 30.0, diet: "Small fish, crustaceans",
                 facts: [
                    "It can stretch longer than a blue whale — among the longest animals on Earth.",
                    "Like the man o' war it is a colony of specialised bodies acting as one.",
                    "A disturbed colony ripples with waves of blue light."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "It can stretch longer than a blue whale while being a colony rather than a single animal.",
                 glows: true, accent: Sea.glow),
        Creature(id: "cookiecutter", name: "Cookiecutter Shark", sci: "Isistius brasiliensis",
                 zone: 1, appear: 500, rangeTop: 85, rangeBottom: 3500,
                 size: "Up to 56 cm", lengthMeters: 0.5, diet: "Flesh 'plugs' of larger animals",
                 facts: [
                    "It bites round plugs of flesh from whales, tuna and even submarines, then swims off.",
                    "A glowing belly with one dark collar may lure big hunters within biting range.",
                    "Despite its size it leaves neat, cookie-shaped scars on animals far larger."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "Its distinctive round bites on whales and tuna let scientists track where those animals have travelled.",
                 glows: true, accent: Sea.glow),
        Creature(id: "snipe_eel", name: "Snipe Eel", sci: "Nemichthyidae",
                 zone: 1, appear: 560, rangeTop: 300, rangeBottom: 4000,
                 size: "Up to 1.3 m, very thin", lengthMeters: 1.0, diet: "Small shrimp",
                 facts: [
                    "Its long, curved jaws never fully close, like a pair of open scissors.",
                    "Tiny hooks on those jaws snag the antennae of passing shrimp.",
                    "So slender it weighs almost nothing despite its ribbon-like length."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "A specialist that turns tiny shrimp into food for larger deep hunters, in a zone with little else to eat.",
                 glows: false, accent: Sea.kelp),
        Creature(id: "spider_crab", name: "Japanese Spider Crab", sci: "Macrocheira kaempferi",
                 zone: 1, appear: 560, rangeTop: 50, rangeBottom: 600,
                 size: "Leg span up to 3.7 m", lengthMeters: 3.7, diet: "Carrion, shellfish, plants",
                 facts: [
                    "The largest arthropod alive — its legs can span nearly four metres.",
                    "Some are believed to live for a century on the cold seabed.",
                    "It decorates its shell with sponges to disappear against the bottom."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "The largest arthropod alive, and a long-lived scavenger of Japan's deeper coastal slopes.",
                 glows: false, accent: Sea.gold),
        Creature(id: "glass_squid", name: "Glass Squid", sci: "Cranchiidae",
                 zone: 1, appear: 600, rangeTop: 200, rangeBottom: 2000,
                 size: "Up to 30 cm", lengthMeters: 0.3, diet: "Small fish, crustaceans",
                 facts: [
                    "Almost completely transparent, so predators look straight through it.",
                    "Only its eyes and gut stay opaque — and light organs hide their shadow.",
                    "Threatened, it pulls its head and arms inside its body cavity."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "Near-total transparency, the deep's most effective camouflage where there is nowhere to hide.",
                 glows: true, accent: Sea.glow),
        Creature(id: "giant_squid", name: "Giant Squid", sci: "Architeuthis dux",
                 zone: 1, appear: 650, rangeTop: 300, rangeBottom: 1000,
                 size: "Up to 12–13 m long", lengthMeters: 12.0, diet: "Fish, other squid",
                 facts: [
                    "It has the largest eyes in the animal kingdom — the size of dinner plates.",
                    "Long ago its washed-up bodies inspired legends of the sea monster 'kraken'.",
                    "It was never filmed alive in the deep until 2012, so rare are the sightings."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "A major prey item for sperm whales — most of what we know comes from beaks found in whale stomachs.",
                 glows: false, accent: Sea.coral),
        Creature(id: "coelacanth", name: "Coelacanth", sci: "Latimeria chalumnae",
                 zone: 1, appear: 700, rangeTop: 150, rangeBottom: 700,
                 size: "Up to 2 m", lengthMeters: 1.8, diet: "Fish, squid",
                 facts: [
                    "Thought extinct for 65 million years until one was caught alive in 1938.",
                    "Its fleshy, limb-like fins hint at how animals first walked onto land.",
                    "It rests in caves by day and drifts out to hunt at night."
                 ],
                 conservation: .criticallyEndangered,
                 whyItMatters: "A fish thought extinct for 65 million years, and one of our closest living links to the animals that walked onto land.",
                 glows: false, accent: Sea.kelp),
        Creature(id: "vampire_squid", name: "Vampire Squid", sci: "Vampyroteuthis infernalis",
                 zone: 1, appear: 760, rangeTop: 600, rangeBottom: 1200,
                 size: "Up to 30 cm", lengthMeters: 0.3, diet: "Marine snow, detritus",
                 facts: [
                    "Its name means 'vampire squid from hell', but it is a gentle drifter, not a hunter.",
                    "Threatened, it turns its cloak-like web inside out over itself like a spiny shield.",
                    "It lives in low-oxygen water that most animals cannot tolerate at all."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "It lives on marine snow in low-oxygen water where almost nothing else can, recycling what would otherwise be lost.",
                 glows: true, accent: Sea.coral),
        Creature(id: "oarfish", name: "Giant Oarfish", sci: "Regalecus glesne",
                 zone: 1, appear: 800, rangeTop: 200, rangeBottom: 1000,
                 size: "Up to 8 m", lengthMeters: 8.0, diet: "Plankton, small squid",
                 facts: [
                    "The longest bony fish in the sea, ribboned in silver with a scarlet crest.",
                    "Sightings of it washed ashore inspired old tales of sea serpents.",
                    "It swims upright, head to the surface, rippling a long fin."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "The longest bony fish, and the likely origin of centuries of sea-serpent accounts.",
                 glows: false, accent: Sea.aqua),
        Creature(id: "blobfish", name: "Blobfish", sci: "Psychrolutes marcidus",
                 zone: 1, appear: 900, rangeTop: 600, rangeBottom: 1200,
                 size: "Up to 30 cm", lengthMeters: 0.3, diet: "Crabs, sea urchins, molluscs",
                 facts: [
                    "In its deep home it looks like an ordinary fish; the 'blob' shape appears only out of water.",
                    "Its jelly-like flesh is slightly less dense than water, so it floats just above the seabed.",
                    "It barely moves, waiting for edible morsels to drift right into its mouth."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "A slow-living bottom feeder often hauled up as bycatch, which is how most people ever see one.",
                 glows: false, accent: Sea.coral),

        // ---------------- Midnight ----------------
        Creature(id: "sperm_whale", name: "Sperm Whale", sci: "Physeter macrocephalus",
                 zone: 2, appear: 1050, rangeTop: 0, rangeBottom: 2250,
                 size: "Up to 16 m, 45,000 kg", lengthMeters: 16.0, diet: "Deep-sea squid",
                 facts: [
                    "The largest toothed predator alive, and owner of the biggest brain on Earth.",
                    "It holds its breath for well over an hour to hunt squid in the lightless deep.",
                    "Its powerful clicks are the loudest sound made by any animal."
                 ],
                 conservation: .vulnerable,
                 whyItMatters: "Its deep dives and surface defecation carry nutrients upward, fertilising the plankton that feed everything else.",
                 glows: false, accent: Sea.aqua),
        Creature(id: "frilled_shark", name: "Frilled Shark", sci: "Chlamydoselachus anguineus",
                 zone: 2, appear: 1150, rangeTop: 500, rangeBottom: 1500,
                 size: "Up to 2 m", lengthMeters: 1.7, diet: "Squid, fish",
                 facts: [
                    "An eel-shaped shark with a body plan little changed in millions of years.",
                    "Three hundred needle teeth in trident rows hold soft squid fast.",
                    "It may strike by lunging forward like a snake."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "An ancient body plan still hunting squid in the deep, largely unchanged for millions of years.",
                 glows: false, accent: Sea.violet),
        Creature(id: "goblin_shark", name: "Goblin Shark", sci: "Mitsukurina owstoni",
                 zone: 2, appear: 1250, rangeTop: 270, rangeBottom: 1300,
                 size: "Up to 4 m", lengthMeters: 3.5, diet: "Fish, squid, crustaceans",
                 facts: [
                    "Its jaws shoot forward out of its head to snatch prey — then fold back.",
                    "Pink colour comes from blood vessels showing through translucent skin.",
                    "A long flat snout is packed with sensors for hunting in the dark."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "Its jaws launch out of its head — the most extreme feeding mechanism known in any shark.",
                 glows: false, accent: Sea.coral),
        Creature(id: "colossal_squid", name: "Colossal Squid", sci: "Mesonychoteuthis hamiltoni",
                 zone: 2, appear: 1400, rangeTop: 1000, rangeBottom: 2200,
                 size: "Up to 10 m, 500 kg", lengthMeters: 10.0, diet: "Fish, other squid",
                 facts: [
                    "Heavier and bulkier than the giant squid, it is the largest invertebrate known.",
                    "Its arms bear swivelling hooks as well as suckers to grip struggling prey.",
                    "It lives in the freezing waters around Antarctica."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "The Southern Ocean's largest invertebrate predator, and the main reason sperm whales hunt those waters.",
                 glows: false, accent: Sea.coral),
        Creature(id: "gulper_eel", name: "Gulper Eel", sci: "Eurypharynx pelecanoides",
                 zone: 2, appear: 1300, rangeTop: 500, rangeBottom: 3000,
                 size: "Up to 1 m", lengthMeters: 1.0, diet: "Small fish, shrimp",
                 facts: [
                    "Its enormous, loose jaw can open like a pelican's pouch to engulf larger prey.",
                    "A glowing pink tip on its whip-like tail may lure curious animals close.",
                    "The mouth is far bigger than the rest of its slender, tapering body."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "An opportunist built to swallow whatever appears, in a zone where nothing can afford to be selective.",
                 glows: true, accent: Sea.violet),
        Creature(id: "dragonfish", name: "Deep-sea Dragonfish", sci: "Stomiidae",
                 zone: 2, appear: 1600, rangeTop: 500, rangeBottom: 2000,
                 size: "Up to 40 cm", lengthMeters: 0.4, diet: "Fish, crustaceans",
                 facts: [
                    "A glowing barbel dangles from its chin as living bait for smaller fish.",
                    "Some dragonfish shine red light — invisible to prey, letting them hunt unseen.",
                    "Fang-like teeth and a stretchy stomach let it swallow prey larger than itself."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "One of the few animals that hunt with red light, effectively invisible to the prey it is illuminating.",
                 glows: true, accent: Sea.coral),
        Creature(id: "anglerfish", name: "Humpback Anglerfish", sci: "Melanocetus johnsonii",
                 zone: 2, appear: 1800, rangeTop: 1000, rangeBottom: 4000,
                 size: "Female up to 18 cm", lengthMeters: 0.18, diet: "Fish, crustaceans",
                 facts: [
                    "A glowing lure on a 'fishing rod' draws prey straight to its needle teeth.",
                    "The light comes from glowing bacteria living inside the lure.",
                    "Tiny males bite on to a female to mate, then let go and swim off again — unlike some anglerfish relatives, they don't fuse to her for life."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "The classic case of a bacterial partnership powering a predator's lure.",
                 glows: true, accent: Sea.glow),
        Creature(id: "fangtooth", name: "Common Fangtooth", sci: "Anoplogaster cornuta",
                 zone: 2, appear: 2000, rangeTop: 200, rangeBottom: 5000,
                 size: "Up to 18 cm", lengthMeters: 0.18, diet: "Fish, squid, crustaceans",
                 facts: [
                    "It has the largest teeth, for its size, of any fish in the ocean.",
                    "Its fangs are so long they slot into special pockets in its skull to let it close its mouth.",
                    "Poor eyesight means it hunts partly by feeling changes in the water."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "It takes prey across an unusually wide size range, connecting several layers of the deep food web.",
                 glows: false, accent: Sea.violet),
        Creature(id: "barreleye", name: "Barreleye Fish", sci: "Macropinna microstoma",
                 zone: 2, appear: 2100, rangeTop: 600, rangeBottom: 2600,
                 size: "Up to 15 cm", lengthMeters: 0.15, diet: "Small fish, jellies",
                 facts: [
                    "Its head is a clear dome, and its glowing green eyes look straight up through it.",
                    "The tubular eyes can swivel forward to watch prey as it rises to feed.",
                    "The green lenses may filter out sunlight to spot the faint glow of prey."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "Its transparent head, only understood once one was filmed alive, changed how we picture deep-sea vision.",
                 glows: true, accent: Sea.kelp),
        Creature(id: "giant_isopod", name: "Giant Isopod", sci: "Bathynomus giganteus",
                 zone: 2, appear: 2200, rangeTop: 170, rangeBottom: 2140,
                 size: "Up to 50 cm", lengthMeters: 0.4, diet: "Falling carcasses, scavenged food",
                 facts: [
                    "A distant, deep-sea relative of the little woodlice found under garden stones.",
                    "It can survive years without a meal, feasting when a dead whale sinks by.",
                    "It rolls into an armoured ball for protection, just like a pillbug."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "A principal scavenger of the deep floor, clearing carcasses that would otherwise sit for years.",
                 glows: false, accent: Sea.kelp),
        Creature(id: "dumbo_octopus", name: "Dumbo Octopus", sci: "Grimpoteuthis",
                 zone: 2, appear: 2600, rangeTop: 1000, rangeBottom: 7000,
                 size: "Usually 20–30 cm", lengthMeters: 0.25, diet: "Worms, snails, crustaceans",
                 facts: [
                    "Ear-like fins that flap for swimming give it its Disney-elephant nickname.",
                    "It lives deeper than any other known octopus, right down into the hadal zone.",
                    "Rather than dart, it hovers gently just above the seafloor searching for food."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "The deepest-living octopus known, hovering above the sediment and eating what the seafloor offers.",
                 glows: false, accent: Sea.coral),

        // ---------------- Midnight (vent community) ----------------
        // Still zone: 2 (Midnight) — these three live around hydrothermal
        // vents on the abyssal plains but their appear/rangeTop/rangeBottom
        // keep them classed in the Midnight Zone, not the Abyssal Zone below.
        Creature(id: "yeti_crab", name: "Yeti Crab", sci: "Kiwa hirsuta",
                 zone: 2, appear: 2400, rangeTop: 2200, rangeBottom: 2600,
                 size: "About 15 cm", lengthMeters: 0.15, diet: "Bacteria it farms on its arms",
                 facts: [
                    "Its hairy claws are coated with bacteria, which it grows and then eats like a garden.",
                    "It lives crowded around hydrothermal vents where the water shimmers with heat.",
                    "First discovered in 2005, it was so unusual it needed a brand-new family name."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "It farms its own food on its arms — one of the clearest examples of an animal cultivating bacteria.",
                 glows: false, accent: Sea.gold),
        Creature(id: "tube_worm", name: "Giant Tube Worm", sci: "Riftia pachyptila",
                 zone: 2, appear: 2500, rangeTop: 1500, rangeBottom: 3300,
                 size: "Up to 2.4 m", lengthMeters: 2.4, diet: "Fed by chemical-eating bacteria",
                 facts: [
                    "It has no mouth or gut — bacteria inside its body make food from vent chemicals.",
                    "Its red plume is packed with special blood that carries both oxygen and vent gases.",
                    "Colonies bloom at vents in water that would be scalding were it not so deep."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "It has no gut at all, living entirely on bacteria inside it, and it built the case that life need not run on sunlight.",
                 glows: false, accent: Sea.coral),
        Creature(id: "atolla_jelly", name: "Atolla Jellyfish", sci: "Atolla wyvillei",
                 zone: 2, appear: 3400, rangeTop: 1000, rangeBottom: 5000,
                 size: "Bell up to 15 cm", lengthMeters: 0.15, diet: "Plankton, small prey",
                 facts: [
                    "Attacked, it flashes a spinning ring of blue light — a living burglar alarm.",
                    "The flashes call in bigger predators to attack whatever is attacking it.",
                    "One long trailing tentacle drags behind to snag passing food."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "Its burglar-alarm flash recruits larger predators to attack its attacker — a defence by proxy.",
                 glows: true, accent: Sea.coral),
        // ---------------- Abyssal ----------------
        Creature(id: "grenadier", name: "Abyssal Grenadier", sci: "Coryphaenoides armatus",
                 zone: 3, appear: 4200, rangeTop: 2000, rangeBottom: 7000,
                 size: "Up to 1 m", lengthMeters: 1.0, diet: "Carcasses, small animals",
                 facts: [
                    "Also called rattails for their long, tapering, whip-thin tails.",
                    "They are among the first scavengers to arrive when food falls to the deep floor.",
                    "A keen sense of smell leads them across the plains to a distant meal."
                 ],
                 conservation: .leastConcern,
                 whyItMatters: "Among the first arrivals at any large carcass, and a mainstay of the abyssal food web.",
                 glows: false, accent: Sea.kelp),
        Creature(id: "tripod_fish", name: "Tripod Fish", sci: "Bathypterois grallator",
                 zone: 3, appear: 4500, rangeTop: 800, rangeBottom: 4720,
                 size: "About 30–37 cm", lengthMeters: 0.35, diet: "Drifting crustaceans",
                 facts: [
                    "It 'stands' on three long, stiff fin rays like a camera tripod on the seabed.",
                    "Facing the current, it holds out its fins to catch food carried past.",
                    "Nearly blind, it feels for prey with sensitive, outstretched front fins."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "It stands on stilts facing the current, a sit-and-wait strategy found almost nowhere else.",
                 glows: false, accent: Sea.teal),
        Creature(id: "sea_pig", name: "Sea Pig", sci: "Scotoplanes globosa",
                 zone: 3, appear: 4800, rangeTop: 1000, rangeBottom: 6000,
                 size: "About 4–15 cm", lengthMeters: 0.15, diet: "Mud rich in fallen matter",
                 facts: [
                    "A plump, pink sea cucumber that walks the abyss on stubby water-filled legs.",
                    "It sniffs out the freshest fallen food and gathers there in herds.",
                    "Young king crabs sometimes ride beneath it, hiding from predators."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "It processes seafloor mud in herds, recycling the last usable scraps of marine snow.",
                 glows: false, accent: Sea.coral),
        Creature(id: "sea_spider", name: "Giant Sea Spider", sci: "Colossendeis",
                 zone: 3, appear: 5000, rangeTop: 500, rangeBottom: 7000,
                 size: "Leg span up to 70 cm", lengthMeters: 0.7, diet: "Soft corals, anemones",
                 facts: [
                    "Its body is so small that its guts and organs spill out into its long legs.",
                    "It breathes through its surface rather than with lungs or gills.",
                    "Deep, cold water lets it grow far larger than its shallow relatives — 'polar gigantism'."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "Its body is so small that its organs extend into its legs — an anatomy found nowhere else.",
                 glows: false, accent: Sea.violet),

        // ---------------- Hadal ----------------
        Creature(id: "snailfish", name: "Mariana Snailfish", sci: "Pseudoliparis swirei",
                 zone: 4, appear: 7000, rangeTop: 6000, rangeBottom: 8200,
                 size: "About 20–29 cm", lengthMeters: 0.25, diet: "Tiny crustaceans (amphipods)",
                 facts: [
                    "It is the deepest-living fish ever filmed, thriving where others would be crushed.",
                    "Its soft, scaleless, tadpole-like body has no swim bladder to implode.",
                    "A special molecule keeps its cells working under the immense hadal pressure."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "The deepest fish ever filmed, and living proof of where the physiological limit for fish lies.",
                 glows: false, accent: Sea.coral),
        Creature(id: "amphipod", name: "Hadal Amphipod", sci: "Hirondellea gigas",
                 zone: 4, appear: 8000, rangeTop: 6000, rangeBottom: 11_000,
                 size: "Up to 5 cm", lengthMeters: 0.05, diet: "Sunken wood, marine snow, carcasses",
                 facts: [
                    "This shrimp-like scavenger swarms the very bottom of the deepest trenches.",
                    "It can digest sunken driftwood using enzymes few other animals possess.",
                    "It builds a protective aluminium-based gel shell to survive the crushing depths."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "The trenches' dominant scavenger, and the animal in which deep-sea microplastics were first documented.",
                 glows: false, accent: Sea.gold),
        Creature(id: "hadal_cucumber", name: "Hadal Sea Cucumber", sci: "Elpidiidae",
                 zone: 4, appear: 9000, rangeTop: 6000, rangeBottom: 10_000,
                 size: "About 5–20 cm", lengthMeters: 0.15, diet: "Sediment on the trench floor",
                 facts: [
                    "Translucent and delicate, it swallows mud and digests the scraps of food within.",
                    "Sea cucumbers can make up most of the living weight on the deepest floors.",
                    "Some can swim short hops off the bottom to escape or drift to fresh feeding grounds."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "It can make up most of the living weight on the deepest floors, turning sediment back into food.",
                 glows: false, accent: Sea.teal),
        Creature(id: "xenophyophore", name: "Xenophyophore", sci: "Syringammina",
                 zone: 4, appear: 10_000, rangeTop: 4000, rangeBottom: 10_600,
                 size: "Up to 20 cm across", lengthMeters: 0.2, diet: "Detritus, bacteria",
                 facts: [
                    "It is a single giant cell — one of the largest single-celled organisms known.",
                    "It builds an intricate crumpled shell by gluing together grains from the seabed.",
                    "Its little structures shelter many tiny animals, like an apartment block of the deep."
                 ],
                 conservation: .dataDeficient,
                 whyItMatters: "A single cell the size of a fist, whose structures shelter a small community of other animals.",
                 glows: false, accent: Sea.gold),
    ]

    static func creature(_ id: String) -> Creature? { creatures.first { $0.id == id } }
    static func creatures(inZone z: Int) -> [Creature] { creatures.filter { $0.zone == z } }
    static var total: Int { creatures.count }

    /// Creatures sorted by the depth at which they appear during the dive.
    static var byDepth: [Creature] { creatures.sorted { $0.appear < $1.appear } }

    // MARK: - Landmarks (scale references along the dive)

    static let landmarks: [Landmark] = [
        Landmark(id: "surface",   depth: 0,      title: "Sea Surface",       note: "Where the ocean meets the sky."),
        Landmark(id: "scuba",     depth: 40,     title: "Scuba Limit",       note: "Recreational divers rarely go past 40 m."),
        Landmark(id: "freedive",  depth: 100,    title: "Free-dive Depth",   note: "Elite free-divers reach ~100 m on one breath."),
        Landmark(id: "sunfade",   depth: 200,    title: "Sunlight Fades",    note: "Below here, too little light remains for plants."),
        Landmark(id: "gabr",      depth: 332,    title: "Deepest Scuba Dive",note: "Ahmed Gabr's record dive reached 332 m in 2014."),
        Landmark(id: "penguin",   depth: 535,    title: "Emperor Penguin",   note: "Emperor penguins can hunt as deep as 535 m."),
        Landmark(id: "dark",      depth: 1000,   title: "Darkness Begins",   note: "No sunlight reaches beyond about 1,000 m."),
        Landmark(id: "spermdive", depth: 2250,   title: "Sperm Whale Dive",  note: "Sperm whales plunge past 2,000 m for squid."),
        Landmark(id: "titanic",   depth: 3800,   title: "Titanic Wreck",     note: "The RMS Titanic rests at about 3,800 m."),
        Landmark(id: "abyss",     depth: 4000,   title: "Abyssal Plain",     note: "Most of the deep seafloor lies near 4,000 m."),
        Landmark(id: "hadal",     depth: 6000,   title: "Hadal Zone",        note: "The great ocean trenches begin near 6,000 m."),
        Landmark(id: "everest",   depth: 8848,   title: "Everest, Inverted", note: "Mount Everest (8,848 m) would sink below here."),
        Landmark(id: "challenger",depth: 10_935, title: "Challenger Deep",   note: "The Mariana Trench floor — the deepest known point."),
    ]

    // MARK: - Biomes

    static let biomes: [Biome] = [
        Biome(id: "reef", name: "Coral Reef", depth: 20, art: "scene_reef",
              blurb: "Built by tiny animals over centuries, reefs cover a sliver of the seafloor yet shelter around a quarter of all marine species.",
              accent: Sea.coral),
        Biome(id: "kelp", name: "Kelp Forest", depth: 30, art: "scene_kelp",
              blurb: "Cool-water forests where kelp can grow half a metre a day, sheltering otters, fish and urchins among the stipes.",
              accent: Sea.kelp),
        Biome(id: "whalefall", name: "Whale Fall", depth: 2_500, art: "scene_whalefall",
              blurb: "When a whale dies and sinks, its body feeds a whole community for decades — first scavengers, then bone-eating worms.",
              accent: Sea.ink),
        Biome(id: "vent", name: "Hydrothermal Vents", depth: 2_400, art: "scene_vent",
              blurb: "Mineral chimneys gush water hot enough to melt lead. Bacteria here feed on chemistry, not sunlight, powering the whole vent community.",
              accent: Sea.coral),
        Biome(id: "brine", name: "Brine Pool", depth: 1_000, art: "scene_brine",
              blurb: "Water so salty it sinks into pools with their own shorelines and waves — an underwater lake, lethal to most animals that swim in.",
              accent: Sea.teal),
        Biome(id: "trench", name: "Trench Floor", depth: 10_000, art: "scene_trench",
              blurb: "Steep walls funnel sinking food down into the deepest places on Earth, where scavengers gather under crushing pressure.",
              accent: Sea.violet),
    ]

    // MARK: - Awards

    static let awards: [Award] = [
        Award(id: "first", title: "First Descent",
              detail: "Discover your first creature.",
              accent: Sea.aqua,
              requirement: { $0.discoveredCount >= 1 },
              progress: { min(1, Double($0.discoveredCount)) }),
        Award(id: "glow", title: "Living Light",
              detail: "Discover 8 bioluminescent creatures.",
              accent: Sea.glow,
              requirement: { $0.bioDiscoveredCount >= 8 },
              progress: { min(1, Double($0.bioDiscoveredCount)/8.0) }),
        Award(id: "reach1000", title: "Into the Dark",
              detail: "Dive to 1,000 m.",
              accent: Sea.violet,
              requirement: { $0.deepestReached >= 1000 },
              progress: { min(1, Double($0.deepestReached)/1000.0) }),
        Award(id: "reach4000", title: "Abyss Bound",
              detail: "Dive to 4,000 m.",
              accent: Sea.kelp,
              requirement: { $0.deepestReached >= 4000 },
              progress: { min(1, Double($0.deepestReached)/4000.0) }),
        Award(id: "z0", title: "Sunlit Naturalist",
              detail: "Discover every creature of the Sunlight Zone.",
              accent: Sea.aqua,
              requirement: { $0.zoneComplete(0) },
              progress: { $0.zoneProgress(0) }),
        Award(id: "z1", title: "Twilight Watcher",
              detail: "Discover every creature of the Twilight Zone.",
              accent: Sea.teal,
              requirement: { $0.zoneComplete(1) },
              progress: { $0.zoneProgress(1) }),
        Award(id: "z2", title: "Midnight Explorer",
              detail: "Discover every creature of the Midnight Zone.",
              accent: Sea.violet,
              requirement: { $0.zoneComplete(2) },
              progress: { $0.zoneProgress(2) }),
        Award(id: "z3", title: "Abyssal Surveyor",
              detail: "Discover every creature of the Abyssal Zone.",
              accent: Sea.kelp,
              requirement: { $0.zoneComplete(3) },
              progress: { $0.zoneProgress(3) }),
        Award(id: "z4", title: "Hadal Pioneer",
              detail: "Discover every creature of the Hadal Zone.",
              accent: Sea.coral,
              requirement: { $0.zoneComplete(4) },
              progress: { $0.zoneProgress(4) }),
        Award(id: "half", title: "Halfway Down",
              detail: "Discover half of all creatures.",
              accent: Sea.gold,
              requirement: { $0.discoveredCount * 2 >= Ocean.total },
              progress: { min(1, Double($0.discoveredCount) / (Double(Ocean.total)/2.0)) }),
        Award(id: "challenger", title: "Challenger Deep",
              detail: "Reach the floor of the Mariana Trench.",
              accent: Sea.coral,
              requirement: { $0.deepestReached >= Ocean.maxDepth },
              progress: { min(1, Double($0.deepestReached)/Double(Ocean.maxDepth)) }),
        Award(id: "all", title: "Master of the Deep",
              detail: "Discover all \(Ocean.total) creatures.",
              accent: Sea.gold,
              requirement: { $0.discoveredCount >= Ocean.total },
              progress: { min(1, Double($0.discoveredCount)/Double(Ocean.total)) }),
        Award(id: "vessel_all", title: "Full Fleet",
              detail: "Unlock every vessel.",
              accent: Sea.gold,
              requirement: { Ranks.unlockedVessels(xp: $0.xp).count >= Vessels.all.count },
              progress: { min(1, Double(Ranks.unlockedVessels(xp: $0.xp).count) / Double(Vessels.all.count)) }),
        Award(id: "rank_mid", title: "Submersible Pilot",
              detail: "Reach the rank of Submersible Pilot.",
              accent: Sea.violet,
              requirement: { $0.rank.number >= 5 },
              progress: { min(1, Double($0.xp) / 300.0) }),
        Award(id: "rank_max", title: "Master of the Abyss",
              detail: "Reach the highest diver rank.",
              accent: Sea.gold,
              requirement: { $0.rank.number >= 8 },
              progress: { min(1, Double($0.xp) / 900.0) }),
        Award(id: "exp_first", title: "Expedition Log",
              detail: "Complete your first daily expedition.",
              accent: Sea.aqua,
              requirement: { !$0.expeditionHistory.isEmpty },
              progress: { $0.expeditionHistory.isEmpty ? 0 : 1 }),
        Award(id: "exp_five", title: "Seasoned Diver",
              detail: "Complete 5 daily expeditions.",
              accent: Sea.teal,
              requirement: { $0.expeditionHistory.count >= 5 },
              progress: { min(1, Double($0.expeditionHistory.count) / 5.0) }),
        Award(id: "zones_all", title: "Every Layer",
              detail: "Visit all five ocean zones.",
              accent: Sea.kelp,
              requirement: { $0.zonesVisited.count >= Ocean.zones.count },
              progress: { min(1, Double($0.zonesVisited.count) / Double(Ocean.zones.count)) }),
        Award(id: "learn_first", title: "First Lesson",
              detail: "Read your first guide.",
              accent: Sea.aqua,
              requirement: { !$0.guidesRead.isEmpty },
              progress: { $0.guidesRead.isEmpty ? 0 : 1 }),
        Award(id: "learn_half", title: "Well Read",
              detail: "Read 10 guides.",
              accent: Sea.teal,
              requirement: { $0.guidesRead.count >= 10 },
              progress: { min(1, Double($0.guidesRead.count) / 10.0) }),
        Award(id: "learn_all", title: "Ocean Scholar",
              detail: "Read all \(Guides.count) guides.",
              accent: Sea.gold,
              requirement: { $0.guidesRead.count >= Guides.count },
              progress: { min(1, Double($0.guidesRead.count) / Double(max(1, Guides.count))) }),
        Award(id: "quiz_first", title: "Quick Study",
              detail: "Finish a quiz round.",
              accent: Sea.violet,
              requirement: { $0.quizRounds >= 1 },
              progress: { min(1, Double($0.quizRounds)) }),
        Award(id: "quiz_perfect", title: "Perfect Round",
              detail: "Answer all 10 questions correctly.",
              accent: Sea.gold,
              requirement: { $0.quizBest >= 10 },
              progress: { min(1, Double($0.quizBest) / 10.0) }),
        Award(id: "glossary_all", title: "Word by Word",
              detail: "Open every glossary term.",
              accent: Sea.kelp,
              requirement: { $0.termsOpened.count >= Ocean.glossary.count },
              progress: { min(1, Double($0.termsOpened.count) / Double(max(1, Ocean.glossary.count))) }),
    ]

    // MARK: - Glossary

    /// Sorted alphabetically by term below; the raw list is authored roughly
    /// by theme, which is easier to write but not what a glossary should show.
    static let glossary: [(String, String)] = glossaryEntries.sorted { $0.0 < $1.0 }

    private static let glossaryEntries: [(String, String)] = [
        ("Abyssal plain", "The vast, flat expanse of deep seafloor, mostly around 3,000–6,000 m down."),
        ("Absorption", "The way water soaks up light colour by colour — red first, blue last."),
        ("Atmosphere", "A unit of pressure. One is the air's weight at sea level; water adds another every 10 m."),
        ("Bathymetry", "The measurement and mapping of the shape of the seafloor."),
        ("Bathyscaphe", "An early free-diving deep submersible that used a float of lighter-than-water liquid."),
        ("Bioaccumulation", "The build-up of a substance in a body, and in greater amounts further up the food chain."),
        ("Bioluminescence", "Light made by a living creature through a chemical reaction in its body."),
        ("Bottom trawling", "Dragging heavy fishing gear across the seafloor, which flattens the structures living there."),
        ("Chemosynthesis", "Making food from chemical energy instead of sunlight, as vent bacteria do."),
        ("Coral bleaching", "When heat-stressed coral expels the algae that feed it and turns white."),
        ("Counter-illumination", "Glowing on the belly to match the light above, erasing an animal's silhouette."),
        ("Current", "A sustained flow of water through the ocean, driven by wind, density or tides."),
        ("Deep-sea gigantism", "The tendency of some deep-sea animals to grow far larger than their shallow relatives."),
        ("Deep scattering layer", "A sonar-reflecting band of migrating animals that rises at dusk and sinks at dawn."),
        ("Detritus", "Dead organic material drifting or settling through the water."),
        ("Distensible stomach", "A stomach that stretches enough to hold prey larger than the predator itself."),
        ("Gyre", "A large rotating loop of surface current filling an ocean basin."),
        ("Hydrothermal vent", "A crack in the seabed venting hot, chemical-rich water that feeds deep-sea life."),
        ("Lure", "A glowing or fleshy bait an animal dangles to draw prey within reach."),
        ("Marine protected area", "A stretch of sea where damaging activity is limited or banned."),
        ("Marine snow", "A steady drift of tiny dead particles falling from the sunlit surface to the deep."),
        ("Metabolism", "The rate at which a body burns energy; deep-sea life usually runs slow."),
        ("Microplastic", "A plastic fragment small enough to be eaten by plankton and small animals."),
        ("Ocean acidification", "The fall in seawater pH as the ocean absorbs carbon dioxide."),
        ("Osmosis", "The movement of water across a membrane toward the saltier side."),
        ("Oxygen minimum zone", "A depth band where dissolved oxygen is too low for most animals."),
        ("Photic zone", "The sunlit upper layer where there is enough light for photosynthesis."),
        ("Photophore", "A light-producing organ, often arranged in rows along an animal's body."),
        ("Photoreceptor", "A cell in the eye that responds to light."),
        ("Photosynthesis", "How plants and algae turn sunlight into food; it needs light, so it stops in the deep."),
        ("Plankton", "Tiny drifting plants and animals that form the base of the ocean food web."),
        ("Polymetallic nodule", "A metal-rich lump on the abyssal floor that takes millions of years to form."),
        ("Pressure", "The weight of water pushing in from all sides; it grows by about one atmosphere every 10 m."),
        ("ROV", "A remotely operated vehicle — an unmanned submersible flown from a ship by cable."),
        ("Salinity", "How much salt is dissolved in seawater; along with temperature it sets the water's density."),
        ("Seamount", "An undersea mountain, usually volcanic, that concentrates life around it."),
        ("Sonar", "Mapping or detecting things underwater by sending out sound and timing the echo."),
        ("Spring tide", "The largest tidal range, when the Sun and Moon pull in line at new and full Moon."),
        ("Neap tide", "The smallest tidal range, when the Sun and Moon pull at right angles."),
        ("Submersible", "A crewed underwater craft, usually carried to the dive site by a support ship."),
        ("Succession", "The ordered series of communities that colonise a new habitat over time."),
        ("Swell", "Long, regular waves that have travelled out of the storm that made them."),
        ("Swim bladder", "A gas-filled organ that gives a fish buoyancy; most deep-sea fish do without one."),
        ("Symbiosis", "A close partnership between two species, often with both benefiting."),
        ("Tapetum", "A reflective layer behind the retina that gives light a second chance to be detected."),
        ("Thermohaline circulation", "The slow global loop driven by differences in temperature and salinity."),
        ("Tide", "The regular rise and fall of the sea caused by the pull of the Moon and Sun."),
        ("TMAO", "A molecule that protects proteins against pressure; deep fish carry more of it."),
        ("Upwelling", "Wind-driven rise of cold, nutrient-rich water that makes a stretch of sea productive."),
        ("Vertical migration", "The nightly rise of deep animals toward the surface to feed, and their return by day."),
        ("Wavelength", "The distance from one wave crest to the next."),
        ("Whale fall", "A whale's body on the seafloor, and the decades-long community that feeds on it."),
    ]

    // MARK: - Fun facts (rotating 'surface fact')

    static let dailyFacts: [String] = [
        "The deepest point of the ocean is farther down than Mount Everest is tall.",
        "Most of the seafloor has never been mapped in detail — only coarsely, from satellites.",
        "The pressure at the bottom of the Mariana Trench is like balancing a car on your fingertip.",
        "Most of the animals in the deep sea can make their own light.",
        "The largest daily migration on Earth happens vertically, in the ocean, every night.",
        "Sunlight effectively runs out about 1 km down, yet the ocean averages nearly 4 km deep.",
        "A blue whale's heart is so large a small child could crawl through its arteries.",
        "Some deep-sea creatures may live for centuries in the cold, slow dark.",
        "The ocean holds about 97% of all the water on Earth.",
        "Hydrothermal vent communities thrive with no sunlight at all — powered by chemicals.",
        "Red light disappears within the first few metres, which is why red animals are invisible in the deep.",
        "A single dead whale can feed a patch of seafloor for fifty years.",
        "Water in the deep Pacific last touched the surface around a thousand years ago.",
        "Only a handful of people have ever reached the bottom of the Challenger Deep.",
        "The Gulf Stream carries more water than every river on Earth combined.",
        "Giant tube worms have no mouth and no gut — bacteria inside them do the eating.",
        "The deepest fish ever filmed lives just above the depth where fish physiology should fail.",
        "A plastic bag has been recorded near the deepest point ever visited by humans.",
        "The ocean has absorbed more than ninety per cent of the extra heat trapped by greenhouse gases.",
        "Spring tides have nothing to do with the season — the name means springing forth.",
        "Deep-sea gigantism makes a woodlouse's relative grow to half a metre long.",
        "Some dragonfishes shine red light that their prey physically cannot see.",
        "Sea ice forms from fresh water, leaving salt behind and driving the global conveyor.",
        "Marine snow can take weeks to fall from the sunlit surface to the abyssal floor.",
        "A wave crossing the ocean moves energy, not water — the water travels in small circles.",
        "The vampire squid lives in water so low in oxygen that almost nothing else can.",
        "Xenophyophores are single cells that can grow to the size of a fist.",
        "Seamounts are still being discovered in large numbers.",
        "Anglerfish light comes from bacteria the fish houses and feeds.",
        "Corals on some seamounts have been alive for thousands of years.",
    ]
}
