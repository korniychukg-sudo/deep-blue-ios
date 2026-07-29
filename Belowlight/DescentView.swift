import SwiftUI

// The cinematic descent: the craft sinks on its own, the water darkens until
// only the lamp is left, and creatures drift into the beam out of the black.

struct DescentView: View {
    @EnvironmentObject var store: BelowStore
    @Environment(\.presentationMode) var presentation

    @State private var depth: Double = 0
    @State private var speed: Double = 1          // 0 = paused, 1 = 1x, 2 = 2x
    @State private var ascending = false
    @State private var selected: Creature? = nil
    @State private var atLimit = false
    @State private var showPicker = false
    @State private var burst = false
    @State private var lastTick: Date = Date()
    @State private var lastRecordedDepth: Double = 0

    private var vessel: Vessel { store.vessel }
    private var limit: Double { Double(vessel.limit) }
    private var darkness: Double { lampDarkness(atDepth: depth) }

    /// How far from the current depth a creature may be to appear in the beam.
    private let nearbyWindow: Double = 90
    /// At most this many creatures render at once, closest to depth first —
    /// otherwise dense zones (e.g. the 13 Sunlight-zone creatures) pile up.
    private let nearbyCap = 6

    /// Creatures whose home depth is close enough to be in view right now.
    private var nearby: [Creature] {
        let inWindow = Ocean.creatures.filter { abs(Double($0.appear) - depth) < nearbyWindow }
        let closestIDs = Set(
            inWindow
                .sorted { abs(Double($0.appear) - depth) < abs(Double($1.appear) - depth) }
                .prefix(nearbyCap)
                .map { $0.id }
        )
        return inWindow.filter { closestIDs.contains($0.id) }.sorted { $0.appear < $1.appear }
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [waterColor(depth), waterColor(depth + 700)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            ParallaxDrift(layers: 3, enabled: store.bubblesOn).ignoresSafeArea()
            if depth < 900 {
                BubblesLayer(count: 14, tint: Sea.glow, speed: 1.1, enabled: store.bubblesOn)
                    .ignoresSafeArea()
            }

            creatureField
            LampCone(radius: vessel.lampRadius > 0 ? vessel.lampRadius : 420, darkness: darkness)

            VStack {
                hud
                Spacer()
                if atLimit { limitCard } else { controls }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 22)
            .frame(maxWidth: Adaptive.contentWidth)
        }
        .onAppear { lastTick = Date(); depth = 0; lastRecordedDepth = 0 }
        .background(tick)
        .sheet(item: $selected) { c in
            CreatureDetailView(creature: c).environmentObject(store)
        }
        .sheet(isPresented: $showPicker) {
            VesselPickerView().environmentObject(store)
        }
    }

    // Drives the sink using wall-clock deltas so pausing is exact.
    private var tick: some View {
        TimelineView(.animation) { timeline in
            Color.clear.onChange(of: timeline.date) { now in
                let dt = min(0.05, now.timeIntervalSince(lastTick))
                lastTick = now
                guard !atLimit, speed > 0 || ascending else { return }
                if ascending {
                    depth = max(0, depth - vessel.sinkSpeed * 2.2 * dt)
                    if depth <= 0 { ascending = false }
                } else {
                    let next = depth + vessel.sinkSpeed * speed * dt
                    if next >= limit {
                        depth = limit
                        lastRecordedDepth = limit
                        atLimit = true
                        store.recordDepth(Int(limit))
                        if store.hapticsOn { Haptics.light() }
                    } else {
                        depth = next
                        // Record on a 100 m crossing rather than an exact multiple —
                        // at speed the frame-to-frame depth delta usually skips right
                        // over any single integer value, so an exact-multiple test
                        // would miss most crossings and still write to disk from a
                        // 60 Hz tick when it did land.
                        if Int(depth) / 100 != Int(lastRecordedDepth) / 100 {
                            lastRecordedDepth = depth
                            store.recordDepth(Int(depth))
                        }
                    }
                }
            }
        }
        .frame(width: 0, height: 0)
    }

    // MARK: - Creatures in the beam

    private var creatureField: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ForEach(Array(nearby.enumerated()), id: \.element.id) { idx, c in
                let delta = Double(c.appear) - depth              // -nearbyWindow...nearbyWindow
                let y = h * 0.5 + CGFloat(delta / nearbyWindow) * h * 0.42
                let x = idx.isMultiple(of: 2) ? w * 0.32 : w * 0.68
                let found = store.isDiscovered(c.id)
                Button {
                    if store.discover(c.id) { burst = true }
                    selected = c
                } label: {
                    ZStack {
                        if found || c.glows {
                            RadialGlow(color: c.accent, radius: 66,
                                       opacity: c.glows ? 0.45 : 0.22)
                        }
                        CreatureImage(slug: c.id)
                            .frame(height: 104)
                            .modifier(DescentDim(active: !found))
                        if found {
                            Text(c.name)
                                .font(.belowBody(11.5, .bold)).foregroundColor(Sea.ink)
                                .lineLimit(1).minimumScaleFactor(0.7)
                                .padding(.horizontal, 9).padding(.vertical, 3)
                                .background(Capsule().fill(Sea.trench.opacity(0.6)))
                                .offset(y: 64)
                        }
                    }
                }
                .buttonStyle(PressStyle())
                .swimming(seed: c.id.hashValue, enabled: store.bubblesOn)
                .position(x: x, y: y)
                .opacity(abs(delta) > nearbyWindow - 20 ? 0 : 1)
            }
            DiscoveryBurst(color: Sea.glow, trigger: $burst)
                .frame(width: 260, height: 260)
                .position(x: w * 0.5, y: h * 0.5)
        }
    }

    // MARK: - HUD

    private var hud: some View {
        VStack(spacing: 8) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(vessel.name.uppercased())
                        .font(.belowBody(10, .bold)).foregroundColor(vessel.accent).tracking(2)
                    Text("\(Int(depth).formattedDepth) m")
                        .font(.belowMono(32, .bold)).foregroundColor(Sea.ink)
                    Text("Hull limit \(vessel.limitLabel)")
                        .font(.belowBody(11)).foregroundColor(Sea.inkFaint)
                }
                Spacer()
                Button { presentation.wrappedValue.dismiss() } label: {
                    ZStack {
                        Circle().fill(Sea.trench.opacity(0.6))
                            .overlay(Circle().stroke(Sea.stroke.opacity(0.5), lineWidth: 1))
                        CloseGlyph(size: 15, color: Sea.ink)
                    }
                    .frame(width: 32, height: 32)
                }
            }
            HStack(spacing: 8) {
                stat(AnyView(ThermoGlyph(size: 15, color: Sea.coral)), OceanPhysics.tempText(at: Int(depth)))
                stat(AnyView(GaugeGlyph(size: 15, color: Sea.teal)), OceanPhysics.pressureText(at: Int(depth)))
                stat(AnyView(SunGlyph(size: 15, color: Sea.gold)), OceanPhysics.lightText(at: Int(depth)))
            }
            if store.hasProfile {
                Text(BodyScale.pressurePhrase(depth: Int(depth),
                                              heightCM: store.profileHeightCM,
                                              weightKG: store.profileWeightKG))
                    .font(.belowBody(12, .semibold)).foregroundColor(Sea.glow)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Sea.trench.opacity(0.62))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Sea.stroke.opacity(0.35), lineWidth: 1))
        )
    }

    private func stat(_ icon: AnyView, _ value: String) -> some View {
        HStack(spacing: 6) {
            icon
            Text(value).font(.belowBody(12.5, .semibold)).foregroundColor(Sea.ink)
                .lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 6)
        .background(RoundedRectangle(cornerRadius: 11, style: .continuous).fill(Sea.panel.opacity(0.55)))
    }

    // MARK: - Controls

    private var controls: some View {
        HStack(spacing: 10) {
            ctlButton(speed == 0 ? "Resume" : "Pause", Sea.panelSoft) {
                Haptics.soft(); speed = speed == 0 ? 1 : 0; ascending = false
            }
            ctlButton(speed >= 2 ? "1×" : "2×", Sea.panelSoft) {
                Haptics.soft(); speed = speed >= 2 ? 1 : 2; ascending = false
            }
            ctlButton("Ascend", vessel.accent, dark: true) {
                Haptics.soft(); ascending = true; speed = 0
            }
        }
    }

    private func ctlButton(_ title: String, _ tint: Color, dark: Bool = false,
                           _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.belowBody(15, .bold))
                .foregroundColor(dark ? Sea.trench : Sea.ink)
                .frame(maxWidth: .infinity).padding(.vertical, 13)
                .background(Capsule().fill(tint))
        }
        .buttonStyle(PressStyle())
    }

    private var limitCard: some View {
        VStack(spacing: 12) {
            Text("Hull limit reached").font(.belowTitle(20)).foregroundColor(Sea.ink)
            Text(deeperHint)
                .font(.belowBody(13)).foregroundColor(Sea.inkSoft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                ctlButton("Ascend", Sea.panelSoft) {
                    atLimit = false; ascending = true; speed = 0
                }
                ctlButton("Change craft", vessel.accent, dark: true) { showPicker = true }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Sea.trench.opacity(0.8))
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(vessel.accent.opacity(0.5), lineWidth: 1))
        )
    }

    private var deeperHint: String {
        let deeper = Vessels.all.filter { $0.limit > vessel.limit }
        guard let next = deeper.min(by: { $0.limit < $1.limit }) else {
            return "This is the deepest place in any ocean. There is nothing below."
        }
        if store.isVesselUnlocked(next) {
            return "\(next.name) can take you to \(next.limitLabel)."
        }
        return "\(next.name) reaches \(next.limitLabel) — it unlocks at \(Ranks.all[next.unlockRank - 1].name)."
    }
}

private struct DescentDim: ViewModifier {
    let active: Bool
    func body(content: Content) -> some View {
        if active { content.colorMultiply(Color(red: 0.07, green: 0.12, blue: 0.2)).opacity(0.95) }
        else { content }
    }
}
