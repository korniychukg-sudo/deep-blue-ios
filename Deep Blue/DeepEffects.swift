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
