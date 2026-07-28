import SwiftUI

// The Learn tab's reading material: twenty short guides to how the ocean works.

enum GuideCategory: String, CaseIterable {
    case howItWorks, lifeInDark, builtForDeep, oceanAndUs

    var title: String {
        switch self {
        case .howItWorks:   return "How the Ocean Works"
        case .lifeInDark:   return "Life in the Dark"
        case .builtForDeep: return "Built for the Deep"
        case .oceanAndUs:   return "The Ocean and Us"
        }
    }

    var accent: Color {
        switch self {
        case .howItWorks:   return Sea.aqua
        case .lifeInDark:   return Sea.glow
        case .builtForDeep: return Sea.violet
        case .oceanAndUs:   return Sea.coral
        }
    }
}

struct Guide: Identifiable {
    let id: String
    let category: GuideCategory
    let title: String
    let teaser: String
    let art: String            // guide_<id>.png
    let body: [String]         // paragraphs
    let creatures: [String]    // related creature ids
    let terms: [String]        // related glossary terms (exact term strings)
}

enum Guides {
    static func inCategory(_ c: GuideCategory) -> [Guide] { all.filter { $0.category == c } }
    static func byID(_ id: String) -> Guide? { all.first { $0.id == id } }
    static var count: Int { all.count }

    static let all: [Guide] = [

        // ---------------------------------------------- How the Ocean Works
        Guide(id: "tides", category: .howItWorks,
              title: "What Makes the Tides",
              teaser: "The Moon pulls, the Sun helps, and the whole ocean leans.",
              art: "guide_tides",
              body: [
                "Twice a day most coasts watch the sea climb and fall again. The cause is gravity — mostly the Moon's. The Moon pulls hardest on the water nearest to it, which bulges toward the Moon. On the opposite side of the planet the Moon's pull is weakest, so that water is effectively left behind, and bulges outward too. Two bulges, and the Earth turning underneath them, is why most places get two high tides a day.",
                "The Sun pulls as well. It is vastly more massive than the Moon but so far away that its tidal effect is a little under half as strong. What matters is how the two line up.",
                "When the Sun, Earth and Moon fall roughly in a line — at new and full Moon — the two pulls add together and the tides run to their extremes. These are spring tides, and the name has nothing to do with the season; it comes from the sense of springing forth.",
                "When the Moon is at a right angle to the Sun, at the quarter Moons, the pulls partly cancel. Highs are lower, lows are higher, and the range is at its smallest. Those are neap tides.",
                "Coastlines complicate all of this enormously. A funnel-shaped bay can amplify a modest ocean tide into a wall of water metres high, while some seas barely rise at all. The tide is a global rhythm played on very local instruments."
              ],
              creatures: ["giant_clam", "sea_turtle"],
              terms: ["Tide", "Spring tide", "Neap tide"]),

        Guide(id: "currents", category: .howItWorks,
              title: "The Great Currents",
              teaser: "Wind drags the surface into rivers that steer the climate.",
              art: "guide_currents",
              body: [
                "Wind blowing steadily across open water drags the surface along with it. Do that across an entire ocean basin, for centuries, and you get currents that behave like rivers inside the sea — thousands of kilometres long and carrying more water than every land river combined.",
                "Because the Earth spins, moving water does not travel in a straight line. It curves: clockwise in the northern hemisphere, anticlockwise in the southern. The result is a set of enormous rotating loops called gyres, one in each major basin.",
                "The western edge of a gyre concentrates into a narrow, fast, warm flow. The Gulf Stream is the famous one, carrying tropical heat north-east across the Atlantic and keeping north-west Europe far milder than its latitude deserves.",
                "Currents also gather what floats. The same rotation that concentrates heat concentrates debris, which is why the centres of gyres accumulate drifting plastic."
              ],
              creatures: ["sailfish", "man_o_war"],
              terms: ["Current", "Gyre", "Upwelling"]),

        Guide(id: "conveyor", category: .howItWorks,
              title: "The Ocean Conveyor",
              teaser: "A single loop of water that takes a thousand years to close.",
              art: "guide_conveyor",
              body: [
                "Beneath the wind-driven surface there is a slower circulation driven by density alone. Cold water is denser than warm; salty water is denser than fresh. Where water is both cold and salty, it sinks.",
                "That happens near the poles. Sea ice forms from fresh water, leaving the salt behind in the water below, which becomes heavy enough to sink kilometres to the seafloor. It then creeps along the bottom for enormous distances.",
                "Eventually that water rises again in other basins, warms, and returns along the surface. One full circuit takes on the order of a thousand years. Water at the bottom of the Pacific last touched the sky before most of recorded history.",
                "This conveyor moves heat, carbon and nutrients around the planet. It is also the mechanism that carries oxygen from the surface into the deep sea — without it, the abyss would suffocate."
              ],
              creatures: ["grenadier", "hadal_cucumber"],
              terms: ["Thermohaline circulation", "Salinity"]),

        Guide(id: "pressure", category: .howItWorks,
              title: "Why the Pressure Crushes",
              teaser: "Every ten metres adds the weight of another whole atmosphere.",
              art: "guide_pressure",
              body: [
                "At the surface the air already presses on you with about one atmosphere. Water is roughly eight hundred times denser than air, so it takes only ten metres of it to add another atmosphere on top.",
                "The arithmetic is unforgiving. At 100 m you carry eleven atmospheres. At 1,000 m, a hundred and one. At the bottom of the Mariana Trench it is over a thousand — something like a tonne pressing on every square centimetre.",
                "What actually gets crushed is gas. Water itself barely compresses, and neither does flesh, which is mostly water. A body with no air pockets can equalise almost perfectly and feel nothing. It is lungs, sinuses and swim bladders that fail.",
                "That is why deep-sea fish so often lack a swim bladder entirely, and why a fish hauled up from depth arrives ruined: the gas inside it expands on the way to the surface, not on the way down."
              ],
              creatures: ["snailfish", "blobfish", "fangtooth"],
              terms: ["Pressure", "Atmosphere", "Swim bladder"]),

        Guide(id: "light", category: .howItWorks,
              title: "Where the Light Goes",
              teaser: "Red dies in the first few metres. Blue lasts longest, then it too is gone.",
              art: "guide_light",
              body: [
                "Water does not dim sunlight evenly — it eats it colour by colour. Red goes first, mostly absorbed within the first five metres. Orange and yellow follow. Green lasts longer. Blue penetrates furthest, which is why the sea looks blue and why everything below the first few metres does too.",
                "By around 200 m there is too little light for a plant to live on. That boundary is what defines the bottom of the sunlit zone.",
                "Below that, a faint blue glow persists for a while — enough for a large eye to hunt by, not enough to grow anything. Past roughly 1,000 m no sunlight remains at all.",
                "Losing red first has a strange consequence: down deep, red is effectively invisible. A red animal is as good as black, which is why so much deep-sea life is coloured red — it is camouflage in a place with no red light to reveal it."
              ],
              creatures: ["hatchetfish", "barreleye", "dragonfish"],
              terms: ["Photic zone", "Absorption", "Counter-illumination"]),

        Guide(id: "waves", category: .howItWorks,
              title: "How Water Actually Moves",
              teaser: "A wave crosses the ocean. The water mostly stays put.",
              art: "guide_waves",
              body: [
                "Wind blowing over water builds waves by friction — first ripples, then, given enough wind over enough distance, real swell. The longer the wind blows and the further it reaches, the bigger the waves grow.",
                "What travels is the energy, not the water. Under a passing wave each parcel of water moves in a small circle: forward at the crest, back in the trough, returning near where it started. A floating gull bobs; it does not get carried to the horizon.",
                "Those circles shrink with depth. By a depth of about half the wave's length the motion has practically stopped, which is why a storm that tears up the surface leaves the deep sea undisturbed.",
                "When swell reaches shallow water the circles hit the bottom, the wave slows and steepens, and it finally topples forward. That is a breaker — the moment the wave stops being a shape passing through water and becomes water actually moving."
              ],
              creatures: ["herring", "moon_jelly"],
              terms: ["Swell", "Wavelength"]),

        // ---------------------------------------------- Life in the Dark
        Guide(id: "biolum", category: .lifeInDark,
              title: "Living Light",
              teaser: "Most animals in the deep can switch themselves on.",
              art: "guide_biolum",
              body: [
                "Bioluminescence is a chemical reaction: a molecule called luciferin is oxidised with the help of an enzyme, and the energy comes out as light rather than heat. It is remarkably efficient — almost none of it is wasted warming the water.",
                "In the deep sea it is not a curiosity but the norm. In the open water below the sunlit zone the majority of animals can produce light in some form.",
                "It gets used in at least four ways. As a lure, dangled to draw prey close. As a startle, a sudden flash to buy an escape. As camouflage, glowing faintly on the belly to erase your silhouette against the dim light above. And as a signal, to find or impress a mate in an ocean where you may not meet another of your kind for a long time.",
                "Some animals do not make the light themselves at all. They farm bacteria that do, housing colonies in a special organ and feeding them in exchange for the glow."
              ],
              creatures: ["anglerfish", "lanternfish", "atolla_jelly", "comb_jelly"],
              terms: ["Bioluminescence", "Photophore", "Counter-illumination"]),

        Guide(id: "migration", category: .lifeInDark,
              title: "The Great Migration",
              teaser: "Every night, more animals move than in any migration on land.",
              art: "guide_migration",
              body: [
                "As the light fades each evening, an enormous mass of small animals rises from the twilight zone toward the surface to feed. Before dawn they sink back down. This happens every day, in every ocean.",
                "It is the largest animal migration on Earth by sheer numbers — and it was first noticed not by eye but by sonar. Early operators saw a reflective layer that seemed to be the seafloor, except that it rose at dusk and sank at dawn. They called it the deep scattering layer before anyone realised it was alive.",
                "The logic is a trade. Food is at the surface, but so are predators that hunt by sight. Feeding under cover of darkness and retreating to the black by day is a compromise between eating and being eaten.",
                "The migration also moves carbon. Animals feed up top, descend, and release that carbon at depth — quietly pumping it out of the atmosphere's reach."
              ],
              creatures: ["lanternfish", "hatchetfish", "vampire_squid"],
              terms: ["Vertical migration", "Deep scattering layer"]),

        Guide(id: "snow", category: .lifeInDark,
              title: "Marine Snow",
              teaser: "The deep sea eats what falls from the sunlit world above.",
              art: "guide_snow",
              body: [
                "Nothing grows in the dark. Almost every animal below the sunlit zone depends, directly or not, on food drifting down from above.",
                "That food arrives as marine snow: a slow, continuous fall of dead plankton, discarded mucus feeding nets, faecal pellets and fragments of larger bodies, clumped together and colonised by bacteria on the way down.",
                "It falls slowly — often tens of metres a day. A flake leaving the surface may take weeks to reach the abyssal floor, and most of it is eaten or dissolved before it ever gets there. Only a small fraction of what the surface produces makes it to the bottom.",
                "That scarcity shapes everything below. It is why deep animals are often small, slow and long-lived, why so many are scavengers, and why the arrival of something large and dead is an event."
              ],
              creatures: ["sea_pig", "vampire_squid", "xenophyophore"],
              terms: ["Marine snow", "Detritus", "Plankton"]),

        Guide(id: "whalefall", category: .lifeInDark,
              title: "When a Whale Falls",
              teaser: "One body can feed a patch of seafloor for fifty years.",
              art: "guide_whalefall",
              body: [
                "A dead whale sinking to the abyss delivers, in one go, as much food as that patch of seafloor would normally receive over thousands of years. What follows is one of the deep sea's set-piece events.",
                "First come the scavengers. Sleeper sharks, hagfish, grenadiers and swarms of amphipods strip the soft tissue, often within months.",
                "Then the enrichment stage. The bones and the sediment around them are soaked in organic matter, and worms, snails and crustaceans move in to work through what the scavengers left. This can run for years.",
                "Last and longest is the sulphophilic stage. Bacteria break down the fats locked in the skeleton, producing hydrogen sulphide, and chemosynthetic communities settle in — the same kind of life found at hydrothermal vents. A single large skeleton can support them for decades.",
                "Bone-eating worms of the genus Osedax live here and nowhere else, boring into the bone with root-like structures. The females do the boring; the males are microscopic and live inside them."
              ],
              creatures: ["grenadier", "amphipod", "sperm_whale"],
              terms: ["Whale fall", "Chemosynthesis", "Succession"]),

        Guide(id: "chemo", category: .lifeInDark,
              title: "Life Without Sun",
              teaser: "Whole ecosystems that run on chemistry instead of sunlight.",
              art: "guide_chemo",
              body: [
                "Until 1977 it was taken for granted that all life ultimately ran on sunlight. Then a submersible visited hydrothermal vents on the Galápagos Rift and found dense communities of animals thriving in total darkness.",
                "At a vent, seawater seeps into cracks in the seafloor, is heated by magma below, dissolves minerals, and jets back out — sometimes at hundreds of degrees, kept liquid by the pressure. It carries hydrogen sulphide, which is poisonous to most life.",
                "Certain bacteria can strip energy from that sulphide, using it the way plants use light. This is chemosynthesis, and it forms the base of the entire vent food web.",
                "The larger animals mostly do not eat those bacteria — they house them. Giant tube worms have no mouth and no gut at all; they are effectively living containers for bacteria that feed them from the inside.",
                "Vents are also short-lived, sealing up after years or decades. Everything living there must be able to find the next one, across a great deal of empty seafloor."
              ],
              creatures: ["tube_worm", "yeti_crab"],
              terms: ["Chemosynthesis", "Hydrothermal vent", "Symbiosis"]),

        // ---------------------------------------------- Built for the Deep
        Guide(id: "adaptpressure", category: .builtForDeep,
              title: "Built for Pressure",
              teaser: "Survive a thousand atmospheres by having nothing to squeeze.",
              art: "guide_adaptpressure",
              body: [
                "Deep-sea animals do not resist the pressure — they equalise with it. Their bodies are mostly water, which barely compresses, and they carry no gas-filled spaces for the pressure to collapse.",
                "So the swim bladder that lets shallow fish hover is usually gone. Instead, deep fish stay buoyant with fats and oils, or simply with watery, gelatinous flesh only slightly denser than seawater.",
                "The harder problem is chemistry. Pressure deforms proteins and interferes with the enzymes that keep a cell running. The answer is a molecule called trimethylamine N-oxide, TMAO, which stabilises proteins against being squeezed out of shape.",
                "The deeper the fish, the more TMAO it carries — and that turns out to set a limit. Extrapolate the trend and somewhere around 8,200 m a fish's cells would reach the same salt concentration as seawater, at which point it could no longer control water flowing into its body. The deepest fish ever found live just above that line, which is a striking case of theory and observation agreeing."
              ],
              creatures: ["snailfish", "blobfish", "hadal_cucumber"],
              terms: ["TMAO", "Swim bladder", "Osmosis"]),

        Guide(id: "gigantism", category: .builtForDeep,
              title: "Giants of the Deep",
              teaser: "Some animals grow far larger down here than their shallow relatives.",
              art: "guide_gigantism",
              body: [
                "A woodlouse fits on a fingernail. Its deep-sea relative, the giant isopod, reaches half a metre. A sea spider in a rock pool is a few centimetres across; in the deep and the polar seas its cousins span most of a dinner plate.",
                "This pattern — deep-sea gigantism — shows up again and again in crustaceans, molluscs and worms. There is no single agreed explanation, but two factors keep appearing.",
                "One is cold. Metabolism slows in near-freezing water, growth is slow, maturity comes late, and lifespans stretch. An animal that simply keeps growing for decades ends up large.",
                "The other is oxygen. Cold water holds more of it, and for animals that move oxygen through their tissues by diffusion, more available oxygen relaxes the ceiling on body size.",
                "Scarcity may matter too: when meals are rare and far apart, being big enough to store reserves and to travel between them is an advantage."
              ],
              creatures: ["giant_isopod", "spider_crab", "colossal_squid", "siphonophore"],
              terms: ["Deep-sea gigantism", "Metabolism"]),

        Guide(id: "eyes", category: .builtForDeep,
              title: "Eyes in the Dark",
              teaser: "Enormous eyes, pointed up, tuned to a single colour.",
              art: "guide_eyes",
              body: [
                "In the twilight zone the only light worth catching is a faint blue-green glow from above, and eyes there are built to catch every scrap of it.",
                "Many are tubular rather than round — essentially a pair of binoculars grown into the skull, sacrificing a wide field of view for light-gathering power. They usually point straight up, watching for silhouettes passing overhead.",
                "Behind the retina sits a reflective layer that bounces light back through the light-sensitive cells for a second chance at detection. It is the same trick that makes a cat's eyes shine, and it is common in deep-sea fish.",
                "The visual pigments are tuned narrowly to blue-green, because that is the only colour left. Which creates an exploitable gap: a few dragonfishes emit red light and can see it. To them the surroundings are lit; to their prey, which cannot see red at all, nothing has changed.",
                "Deeper still, where no light of any kind arrives, eyes stop being worth their cost. Many hadal animals have tiny eyes or none, navigating instead by smell and by sensing water movement."
              ],
              creatures: ["barreleye", "giant_squid", "dragonfish", "hatchetfish"],
              terms: ["Tapetum", "Photoreceptor", "Bioluminescence"]),

        Guide(id: "hunting", category: .builtForDeep,
              title: "Hunting Where Food Is Rare",
              teaser: "When meals are months apart, never let one escape.",
              art: "guide_hunting",
              body: [
                "The open deep sea is mostly empty. A predator there may go weeks or months between meals, and that single fact explains most of what makes deep-sea hunters look the way they do.",
                "Since chasing prey costs energy you may not be able to replace, many hunters do not chase. They hang still and let something come to them — often drawn in by a glowing lure that hangs in front of the mouth like bait on a line.",
                "Because you cannot afford to be fussy, mouths are enormous relative to the body and teeth angle inward so that anything seized cannot back out. Several species can swallow prey larger than themselves, their stomachs stretching to hold it.",
                "Metabolism runs slow to match. Muscles are weak and watery, bones are lightly built, and the whole animal is engineered for waiting rather than for speed.",
                "Even reproduction bends to the scarcity. In some anglerfishes the male is a fraction of the female's size and, on finding one, latches on — in certain species permanently, fusing to her and living as little more than an attached source of sperm. Finding a mate down here is hard enough that it is worth doing only once."
              ],
              creatures: ["anglerfish", "gulper_eel", "fangtooth", "goblin_shark"],
              terms: ["Lure", "Distensible stomach", "Metabolism"]),

        // ---------------------------------------------- The Ocean and Us
        Guide(id: "unmapped", category: .oceanAndUs,
              title: "The Unmapped Ocean",
              teaser: "We have better maps of Mars than of our own seafloor.",
              art: "guide_unmapped",
              body: [
                "Almost the whole seafloor has been mapped, but only very coarsely — from satellites that measure tiny bumps in the sea surface caused by the gravity of mountains far below. That gives a blurry picture in which anything smaller than a kilometre or so simply vanishes.",
                "Mapping in real detail means sending a ship or a robot to sweep the bottom with sonar, and only a minority of the seafloor has had that done. The proportion grows every year, but slowly.",
                "That is why deep-sea maps improve so dramatically after every survey, and why features the size of cities keep being discovered. Seamounts — undersea mountains, each a hotspot of life — are still being found in numbers.",
                "Detail matters for more than curiosity. Seafloor shape steers currents, determines where tsunamis go, and tells us where cables can safely be laid."
              ],
              creatures: ["tripod_fish", "sea_spider"],
              terms: ["Bathymetry", "Sonar", "Seamount"]),

        Guide(id: "humans", category: .oceanAndUs,
              title: "How Deep People Have Gone",
              teaser: "Far more people have summited Everest than have ever reached the deepest point of the ocean.",
              art: "guide_humans",
              body: [
                "In January 1960 the bathyscaphe Trieste carried two men to the floor of the Challenger Deep, almost eleven kilometres down. On the way a window cracked with a bang. They landed, stayed about twenty minutes in a cloud of stirred-up silt, and came back up.",
                "Then nobody returned for fifty-two years. The next visit was a solo dive in 2012, and only since 2019 have repeated dives become routine, using a submersible built to go there again and again rather than once.",
                "The engineering problem is the crew sphere. It must hold one atmosphere inside against more than a thousand outside, which means a thick sphere — the strongest shape under uniform pressure — of titanium, with tiny windows of thick acrylic that the pressure squeezes tighter into their seats.",
                "Most deep exploration now uses no people at all. Remotely operated vehicles trail a cable to a ship; autonomous vehicles carry their own plan and simply go. Neither needs life support, and both can stay down far longer than any human."
              ],
              creatures: ["snailfish", "amphipod"],
              terms: ["Submersible", "ROV", "Bathyscaphe"]),

        Guide(id: "plastic", category: .oceanAndUs,
              title: "Plastic in the Trench",
              teaser: "A plastic bag was filmed at the bottom of the deepest place on Earth.",
              art: "guide_plastic",
              body: [
                "Debris does not stay at the surface. It becomes waterlogged, gets colonised by organisms, snags onto sinking particles, and eventually goes down. Trenches, being the lowest points around, act as traps.",
                "Surveys of deep-sea footage have turned up bags, bottles and fishing gear at extraordinary depths, including in the Mariana Trench. A plastic bag has been recorded near the deepest point ever visited.",
                "Smaller fragments are the wider problem. Plastic breaks down into microplastics, which are eaten by small animals and passed up the food chain. Amphipods collected from the deepest trenches have been found with plastic fibres in their guts — animals in the least-visited places on the planet, carrying our material inside them.",
                "Nothing about the deep sea helps. It is cold, dark and low in oxygen, so degradation is even slower than at the surface. What arrives essentially stays."
              ],
              creatures: ["amphipod", "snailfish", "sea_turtle"],
              terms: ["Microplastic", "Bioaccumulation"]),

        Guide(id: "warming", category: .oceanAndUs,
              title: "A Warming, Souring Sea",
              teaser: "The ocean has absorbed most of the extra heat, and paid for it.",
              art: "guide_warming",
              body: [
                "The ocean has taken up the overwhelming majority of the extra heat trapped by greenhouse gases — well over ninety per cent of it. Without that buffer the air would have warmed far more, far faster.",
                "Warm water holds less dissolved oxygen, and it also resists mixing with the cooler water below, which slows the delivery of oxygen to depth. Low-oxygen zones have been expanding as a result.",
                "The ocean has also absorbed a large share of the carbon dioxide we have emitted. Dissolved in seawater it forms carbonic acid, and the ocean has become measurably more acidic than it was before industrialisation.",
                "That chemistry is hard on anything that builds a shell or a skeleton from calcium carbonate — corals, molluscs, and the tiny drifting snails near the base of many food webs. In more acidic water, building is harder and dissolving is easier.",
                "Reefs face both problems at once. Sustained heat causes corals to expel the algae that feed them and turn white, and a bleached reef that does not recover in time dies."
              ],
              creatures: ["giant_clam", "sea_angel", "nautilus"],
              terms: ["Ocean acidification", "Coral bleaching", "Oxygen minimum zone"]),

        Guide(id: "protect", category: .oceanAndUs,
              title: "Protecting the Deep",
              teaser: "Slow-growing life recovers slowly — if it recovers at all.",
              art: "guide_protect",
              body: [
                "Deep-sea life runs on a different clock. Some corals on seamounts are thousands of years old; some fish do not breed until they are decades into life. Damage done in an afternoon can outlast everyone who caused it.",
                "Bottom trawling is the clearest example. Dragging heavy gear across the seafloor flattens structures that took centuries to grow, and the same ground can be worked again before anything has regrown.",
                "Marine protected areas are the main tool, and they work — but the deep ocean beyond national waters was long governed by almost nothing. An international treaty for the high seas, agreed in 2023, is the first serious framework for protecting it.",
                "The open argument now is deep-sea mining. The abyssal plains are scattered with metal-rich nodules useful for batteries, and they sit in some of the least-known ecosystems on Earth — where nodules take millions of years to form and the animals attached to them have nowhere else to live.",
                "The honest difficulty is that we are being asked to weigh the cost of losing something we have not finished describing."
              ],
              creatures: ["tripod_fish", "sea_pig", "xenophyophore"],
              terms: ["Marine protected area", "Bottom trawling", "Polymetallic nodule"]),
    ]
}
