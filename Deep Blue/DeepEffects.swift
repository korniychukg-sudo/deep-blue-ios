import SwiftUI

// MARK: - Rising bubbles

struct BubblesLayer: View {
    var count: Int = 22
    var tint: Color = Sea.glow
    var speed: Double = 1.0
    var enabled: Bool = true

    private struct Bubble {
        let x: Double, r: Double, spd: Double, phase: Double, wob: Double
    }

    private let bubbles: [Bubble]

    init(count: Int = 22, tint: Color = Sea.glow, speed: Double = 1.0, enabled: Bool = true) {
        self.count = count; self.tint = tint; self.speed = speed; self.enabled = enabled
        var arr: [Bubble] = []
        var seed: UInt64 = 0x9E3779B97F4A7C15
        func rnd() -> Double {
            seed ^= seed << 13; seed ^= seed >> 7; seed ^= seed << 17
            return Double(seed % 10_000) / 10_000.0
        }
        for _ in 0..<count {
            arr.append(Bubble(x: rnd(), r: 1.5 + rnd()*4.5, spd: 0.06 + rnd()*0.12,
                              phase: rnd(), wob: rnd()*2*Double.pi))
        }
        bubbles = arr
    }

    var body: some View {
        if enabled {
            TimelineView(.animation) { timeline in
                Canvas { ctx, size in
                    let t = timeline.date.timeIntervalSinceReferenceDate * speed
                    for b in bubbles {
                        let prog = (t * b.spd + b.phase).truncatingRemainder(dividingBy: 1.0)
                        let y = (1.0 - prog) * size.height
                        let wob = sin(t*1.2 + b.wob) * 8
                        let x = b.x * size.width + wob
                        let fade = sin(prog * Double.pi)   // fade in/out at ends
                        let rect = CGRect(x: x - b.r, y: y - b.r, width: b.r*2, height: b.r*2)
                        ctx.stroke(Path(ellipseIn: rect),
                                   with: .color(tint.opacity(0.35*fade)), lineWidth: 1)
                        ctx.fill(Path(ellipseIn: rect.insetBy(dx: b.r*0.55, dy: b.r*0.55)),
                                 with: .color(tint.opacity(0.5*fade)))
                    }
                }
            }
            .allowsHitTesting(false)
        }
    }
}

// MARK: - Marine snow (slowly sinking specks)

struct MarineSnowLayer: View {
    var count: Int = 40
    var enabled: Bool = true

    private struct Speck { let x: Double, r: Double, spd: Double, phase: Double }
    private let specks: [Speck]

    init(count: Int = 40, enabled: Bool = true) {
        self.count = count; self.enabled = enabled
        var arr: [Speck] = []
        var seed: UInt64 = 0xD1B54A32D192ED03
        func rnd() -> Double {
            seed ^= seed << 13; seed ^= seed >> 7; seed ^= seed << 17
            return Double(seed % 10_000) / 10_000.0
        }
        for _ in 0..<count {
            arr.append(Speck(x: rnd(), r: 0.8 + rnd()*2.0, spd: 0.015 + rnd()*0.03, phase: rnd()))
        }
        specks = arr
    }

    var body: some View {
        if enabled {
            TimelineView(.animation) { timeline in
                Canvas { ctx, size in
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    for s in specks {
                        let prog = (t * s.spd + s.phase).truncatingRemainder(dividingBy: 1.0)
                        let y = prog * size.height
                        let x = s.x * size.width + sin(t*0.4 + s.phase*6)*4
                        let rect = CGRect(x: x - s.r, y: y - s.r, width: s.r*2, height: s.r*2)
                        ctx.fill(Path(ellipseIn: rect), with: .color(Sea.ink.opacity(0.22)))
                    }
                }
            }
            .allowsHitTesting(false)
        }
    }
}

// MARK: - Pulsing bioluminescent dot

struct GlowDot: View {
    var color: Color = Sea.glow
    var size: CGFloat = 12
    var animate: Bool = true
    @State private var pulse = false
    var body: some View {
        ZStack {
            Circle().fill(color.opacity(0.28))
                .frame(width: size*2.2, height: size*2.2)
                .scaleEffect(pulse ? 1.15 : 0.85)
                .opacity(pulse ? 0.2 : 0.5)
            Circle().fill(color)
                .frame(width: size, height: size)
                .shadow(color: color.opacity(0.8), radius: size*0.6)
        }
        .onAppear {
            guard animate else { return }
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}

// MARK: - Soft radial glow behind a subject

struct RadialGlow: View {
    var color: Color = Sea.glow
    var radius: CGFloat = 120
    var opacity: Double = 0.5
    var body: some View {
        Circle()
            .fill(
                RadialGradient(colors: [color.opacity(opacity), color.opacity(0)],
                               center: .center, startRadius: 0, endRadius: radius)
            )
            .frame(width: radius*2, height: radius*2)
            .allowsHitTesting(false)
    }
}

// MARK: - Swim motion (each creature drifts on its own rhythm)

struct SwimMotion: ViewModifier {
    let seed: Int
    let enabled: Bool

    private var phase: Double { Double(abs(seed) % 100) / 100.0 * 6.283 }
    private var period: Double { 3.4 + Double(abs(seed) % 7) * 0.45 }

    func body(content: Content) -> some View {
        if enabled {
            TimelineView(.animation) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let a = (t / period) * 6.283 + phase
                content
                    .offset(x: CGFloat(sin(a) * 9), y: CGFloat(cos(a * 0.7) * 5))
                    .rotationEffect(.degrees(sin(a * 0.85) * 2.6))
            }
        } else {
            content
        }
    }
}

extension View {
    /// Gentle, per-creature drifting so the scene never looks nailed down.
    func swimming(seed: Int, enabled: Bool) -> some View {
        modifier(SwimMotion(seed: seed, enabled: enabled))
    }
}

// MARK: - Parallax particle layers

struct ParallaxDrift: View {
    var layers: Int = 3
    var enabled: Bool = true

    private struct Mote { let x: Double, y: Double, r: Double }

    private static func motes(_ n: Int, seedStart: UInt64) -> [Mote] {
        var seed = seedStart
        func rnd() -> Double {
            seed ^= seed << 13; seed ^= seed >> 7; seed ^= seed << 17
            return Double(seed % 10_000) / 10_000.0
        }
        return (0..<n).map { _ in Mote(x: rnd(), y: rnd(), r: 0.7 + rnd() * 2.3) }
    }

    private let sets: [[Mote]] = [
        ParallaxDrift.motes(26, seedStart: 0x2545F4914F6CDD1D),
        ParallaxDrift.motes(20, seedStart: 0x9E3779B97F4A7C15),
        ParallaxDrift.motes(14, seedStart: 0xD1B54A32D192ED03),
    ]

    var body: some View {
        if enabled {
            TimelineView(.animation) { timeline in
                Canvas { ctx, size in
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    for (i, set) in sets.prefix(max(1, layers)).enumerated() {
                        let speed = 0.010 + Double(i) * 0.012
                        let alpha = 0.30 - Double(i) * 0.07
                        let scale = 1.0 + Double(i) * 0.5
                        for m in set {
                            let prog = (m.y + t * speed).truncatingRemainder(dividingBy: 1.0)
                            let y = prog * size.height
                            let x = m.x * size.width + sin(t * 0.3 + m.x * 9) * 6
                            let r = m.r * scale
                            ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                                     with: .color(Sea.ink.opacity(alpha)))
                        }
                    }
                }
            }
            .allowsHitTesting(false)
        }
    }
}

// MARK: - Discovery burst

struct DiscoveryBurst: View {
    let color: Color
    @Binding var trigger: Bool
    // Starts at 1 so resting opacity (1 - wave) is 0 — nothing renders until a
    // discovery resets it to 0 and animates it back up. Otherwise this view
    // draws a stray ring dead-centre on screen at rest.
    @State private var wave: CGFloat = 1
    @State private var flash: Double = 0

    var body: some View {
        ZStack {
            Circle().stroke(color.opacity(0.85), lineWidth: 3)
                .scaleEffect(0.2 + wave * 1.6)
                .opacity(Double(1 - wave))
            Circle().stroke(color.opacity(0.5), lineWidth: 2)
                .scaleEffect(0.2 + wave * 2.4)
                .opacity(Double(1 - wave) * 0.7)
            Circle().fill(color.opacity(flash * 0.55))
                .blur(radius: 26)
                .scaleEffect(1.4)
        }
        .allowsHitTesting(false)
        .onChange(of: trigger) { fired in
            guard fired else { return }
            wave = 0; flash = 1
            withAnimation(.easeOut(duration: 0.75)) { wave = 1 }
            withAnimation(.easeOut(duration: 0.55)) { flash = 0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { trigger = false }
        }
    }
}

// MARK: - Lamp cone (the descent's darkness)

/// 0 at the surface, ramping to 1 between 400 m and 1,000 m.
func lampDarkness(atDepth depth: Double) -> Double {
    if depth <= 400 { return 0 }
    if depth >= 1_000 { return 1 }
    return (depth - 400) / 600.0
}

struct LampCone: View {
    var radius: CGFloat
    var darkness: Double      // 0...1

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                // The dark water, punched through by the lamp.
                Color.black.opacity(0.92 * darkness)
                    .mask(
                        ZStack {
                            Rectangle()
                            RadialGradient(colors: [.black, .black.opacity(0.35), .clear],
                                           center: .center,
                                           startRadius: 0,
                                           endRadius: max(1, radius))
                                .blendMode(.destinationOut)
                        }
                        .compositingGroup()
                    )
                // A soft warm halo where the beam falls.
                if radius > 0 && darkness > 0.05 {
                    RadialGradient(colors: [Sea.glow.opacity(0.16 * darkness), .clear],
                                   center: .center, startRadius: 0, endRadius: max(1, radius * 0.9))
                }
            }
            .frame(width: w, height: h)
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }
}
