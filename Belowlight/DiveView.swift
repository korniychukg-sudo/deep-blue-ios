import SwiftUI

// The continuous vertical dive: a single water column from 0 m to the trench
// floor. Depth is mapped through a gentle power curve so the life-dense shallows
// get room to breathe while the sparse deep stays reachable — the readout, the
// darkening water, the zone markers, the landmarks and every creature all share
// one continuous, monotonic scale. Scale references live on a left rail;
// creatures swim in two lanes on the right, so nothing ever overlaps.

private let divePOW: Double = 0.62
private let diveColH: CGFloat = 11_000        // total column height (points)
private let topInset: CGFloat = 140           // 0 m sits just under the HUD
private let bottomPad: CGFloat = 150          // clearance for the tab bar

private var diveFMax: Double { pow(Double(Ocean.maxDepth), divePOW) }
private var diveYScale: CGFloat { diveColH / CGFloat(diveFMax) }
private func depthY(_ d: Int) -> CGFloat { CGFloat(pow(Double(max(0, d)), divePOW)) * diveYScale + topInset }
private var contentHeight: CGFloat { depthY(Ocean.maxDepth) + bottomPad }
private func yToDepth(_ pix: CGFloat) -> Double { pow(Double(max(0, pix)) / Double(diveYScale), 1.0/divePOW) }

// Which landmarks appear on the dive rail (zone-boundary & extreme ones are shown
// as zone markers / the floor instead, to keep the rail uncluttered).
private let diveLandmarkIDs: Set<String> = ["surface", "scuba", "freedive", "gabr", "penguin", "spermdive", "titanic", "everest"]

struct DiveView: View {
    @EnvironmentObject var store: BelowStore

    @State private var offset: CGFloat = 0
    @State private var lastRecorded: Int = 0
    @State private var selected: Creature? = nil
    @State private var showDescent = false
    @State private var sonarActive = false
    @State private var sonarDepth: Double = -99_999
    @State private var burst = false

    var body: some View {
        GeometryReader { geo in
            let screenH = geo.size.height
            let width = geo.size.width
            let curDepth = min(Double(Ocean.maxDepth), yToDepth(max(0, offset)))
            let topScreenDepth = yToDepth(max(0, offset - topInset))
            let botScreenDepth = min(Double(Ocean.maxDepth), yToDepth(max(0, offset + screenH - topInset)))

            ZStack(alignment: .top) {
                LinearGradient(colors: [waterColor(topScreenDepth), waterColor(botScreenDepth)],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()

                if curDepth < 1400 {
                    BubblesLayer(count: 18, tint: Sea.glow, speed: 1.0, enabled: store.bubblesOn)
                        .ignoresSafeArea()
                }
                if curDepth > 650 {
                    MarineSnowLayer(count: 46, enabled: store.bubblesOn).ignoresSafeArea()
                }

                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        ZStack(alignment: .topLeading) {
                            Color.clear.frame(width: width, height: contentHeight)

                            GeometryReader { g -> Color in
                                let minY = g.frame(in: .named("dive")).minY
                                DispatchQueue.main.async { updateOffset(-minY) }
                                return Color.clear
                            }
                            .frame(height: 0)

                            zoneDividers(width: width)
                            railMarkers(width: width)
                            jumpAnchors()
                            creatureMarkers(width: width, center: curDepth)
                            floorMarker(width: width)
                        }
                    }
                    .coordinateSpace(name: "dive")
                    .overlay(alignment: .trailing) {
                        JumpRail { anchor in
                            Haptics.soft()
                            withAnimation(.easeInOut(duration: 0.6)) { proxy.scrollTo(anchor, anchor: .top) }
                        }
                        .padding(.trailing, 6)
                    }
                }

                VStack(spacing: 10) {
                    DiveHUD(depth: curDepth)
                    if curDepth < 60 {          // the hub only shows near the surface
                        ExpeditionCard()
                        Button {
                            Haptics.light()
                            showDescent = true
                        } label: {
                            HStack(spacing: 12) {
                                ArtImage(name: store.vessel.art, contentMode: .fit, fallback: .clear)
                                    .frame(width: 54, height: 40)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text("Begin Descent")
                                        .font(.belowBody(16, .bold)).foregroundColor(Sea.trench)
                                    Text("\(store.vessel.name) · to \(store.vessel.limitLabel)")
                                        .font(.belowBody(11.5, .semibold)).foregroundColor(Sea.trench.opacity(0.75))
                                }
                                Spacer()
                                ChevronGlyph(pointing: .trailing, size: 16, color: Sea.trench.opacity(0.7))
                            }
                            .padding(.horizontal, 16).padding(.vertical, 12)
                            .background(Capsule().fill(Sea.aqua)
                                .shadow(color: Sea.aqua.opacity(0.45), radius: 12, x: 0, y: 5))
                        }
                        .buttonStyle(PressStyle())
                    }
                }
                .padding(.horizontal, 14).padding(.top, 6)
                .adaptiveColumn()
            }
            .onDisappear { store.recordDepth(Int(curDepth)) }
            .sheet(item: $selected) { c in
                CreatureDetailView(creature: c).environmentObject(store)
            }
            .overlay(alignment: .bottomLeading) {
                SonarPingButton(active: $sonarActive) { sonarDepth = curDepth }
                    .padding(.leading, 18).padding(.bottom, 96)
            }
            .overlay {
                SonarRings(active: $sonarActive)
                    .frame(width: 320, height: 320)
            }
            .overlay {
                DiscoveryBurst(color: Sea.glow, trigger: $burst)
                    .frame(width: 240, height: 240)
            }
            .fullScreenCover(isPresented: $showDescent) {
                DescentView().environmentObject(store)
            }
            .onAppear { store.refreshExpedition() }
        }
    }

    private func updateOffset(_ new: CGFloat) {
        offset = new
        let d = Int(min(Double(Ocean.maxDepth), yToDepth(max(0, new))))
        if d - lastRecorded > 200 {
            lastRecorded = d
            store.recordDepth(d)
        }
    }

    // MARK: - Zone dividers (subtle full-width hairlines at each boundary)

    private func zoneDividers(width: CGFloat) -> some View {
        ForEach(Ocean.zones.filter { $0.top > 0 }) { z in
            Rectangle()
                .fill(z.accent.opacity(0.30))
                .frame(width: width, height: 1)
                .position(x: width/2, y: depthY(z.top))
        }
    }

    // MARK: - Left rail (surface, landmarks, zone entries)

    private func railMarkers(width: CGFloat) -> some View {
        let railW = width * 0.40
        return ZStack(alignment: .topLeading) {
            // landmarks
            ForEach(Ocean.landmarks.filter { diveLandmarkIDs.contains($0.id) }) { m in
                RailMarker(depth: m.depth, title: m.title, accent: Sea.gold)
                    .frame(width: railW, alignment: .leading)
                    .position(x: railW/2, y: depthY(m.depth))
            }
            // zone entries (boundaries)
            ForEach(Ocean.zones.filter { $0.top > 0 }) { z in
                RailMarker(depth: z.top, title: "\(z.name)", accent: z.accent, isZone: true)
                    .frame(width: railW, alignment: .leading)
                    .position(x: railW/2, y: depthY(z.top))
            }
        }
    }

    // MARK: - Jump anchors

    private func jumpAnchors() -> some View {
        Group {
            Color.clear.frame(width: 1, height: 1)
                .position(x: 2, y: max(1, depthY(0) - 40)).id("surface")
            ForEach(Ocean.zones) { z in
                Color.clear.frame(width: 1, height: 1)
                    .position(x: 2, y: max(1, depthY(z.top) - 30)).id("zone\(z.id)")
            }
            Color.clear.frame(width: 1, height: 1)
                .position(x: 2, y: depthY(Ocean.maxDepth) - 30).id("floor")
        }
    }

    // MARK: - Creatures (two right lanes, windowed)

    private func creatureMarkers(width: CGFloat, center: Double) -> some View {
        let lo = center - 2200, hi = center + 2200
        // Lane centres keep every marker (plus the full ±9pt swim drift) clear
        // of both the leading landmark rail (~0.40w) and the trailing JumpRail
        // (~rightmost 8% + 6pt padding), so nothing ever slides underneath them.
        let laneA = width * 0.54
        let laneB = width * 0.76
        let laneWidth = width * 0.19
        return ForEach(Ocean.byDepth.filter { Double($0.appear) >= lo && Double($0.appear) <= hi }) { c in
            let idx = Ocean.byDepth.firstIndex(where: { $0.id == c.id }) ?? 0
            let pinged = sonarActive
                && !store.isDiscovered(c.id)
                && abs(Double(c.appear) - sonarDepth) < 1_500
            ZStack {
                if pinged { SonarHighlight(color: Sea.aqua) }
                CreatureMarker(creature: c,
                               discovered: store.isDiscovered(c.id),
                               bubbles: store.bubblesOn,
                               maxLabelWidth: laneWidth) { tap(c) }
            }
            .swimming(seed: c.id.hashValue, enabled: store.bubblesOn)
            .frame(width: laneWidth)
            .position(x: idx.isMultiple(of: 2) ? laneA : laneB, y: depthY(c.appear))
        }
    }

    private func floorMarker(width: CGFloat) -> some View {
        VStack(spacing: 7) {
            Rectangle().fill(Sea.ink.opacity(0.3)).frame(height: 2)
            Text("THE FLOOR").font(.belowMono(13, .bold))
                .foregroundColor(Sea.ink.opacity(0.7)).tracking(3)
            Text("Challenger Deep · \(Ocean.maxDepth.formattedDepth) m")
                .font(.belowBody(12)).foregroundColor(Sea.inkSoft)
            Text("You have reached the deepest place in any ocean.")
                .font(.belowBody(12)).foregroundColor(Sea.inkFaint)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 24).frame(width: width - 40)
        .position(x: width/2, y: depthY(Ocean.maxDepth) - 6)
    }

    private func tap(_ c: Creature) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            if store.discover(c.id) { burst = true }
        }
        selected = c
    }
}

// MARK: - Rail marker

private struct RailMarker: View {
    let depth: Int
    let title: String
    var accent: Color
    var isZone: Bool = false

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(spacing: 4) {
                Circle().fill(accent).frame(width: 9, height: 9)
                    .overlay(Circle().stroke(Color.white.opacity(0.4), lineWidth: 1))
                    .shadow(color: accent.opacity(0.6), radius: 3)
            }
            .frame(width: 14)
            VStack(alignment: .leading, spacing: 1) {
                Text("\(depth.formattedDepth) m")
                    .font(.belowMono(11, .bold)).foregroundColor(accent)
                Text(title)
                    .font(.belowBody(isZone ? 12 : 11, isZone ? .bold : .semibold))
                    .foregroundColor(isZone ? Sea.ink : Sea.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// MARK: - Water colour by depth

private let waterAnchors: [(Double, (Double, Double, Double))] = [
    (0,      (0.20, 0.55, 0.78)),
    (200,    (0.10, 0.36, 0.58)),
    (1000,   (0.04, 0.18, 0.36)),
    (4000,   (0.02, 0.09, 0.20)),
    (6000,   (0.012, 0.05, 0.12)),
    (11000,  (0.004, 0.02, 0.05)),
]

func waterColor(_ depth: Double) -> Color {
    let d = max(0, min(Double(Ocean.maxDepth), depth))
    for i in 1..<waterAnchors.count {
        let (d1, c1) = waterAnchors[i]
        if d <= d1 {
            let (d0, c0) = waterAnchors[i-1]
            let t = d1 == d0 ? 0 : (d - d0)/(d1 - d0)
            return Color(red: c0.0 + (c1.0-c0.0)*t,
                         green: c0.1 + (c1.1-c0.1)*t,
                         blue: c0.2 + (c1.2-c0.2)*t)
        }
    }
    let last = waterAnchors.last!.1
    return Color(red: last.0, green: last.1, blue: last.2)
}

// MARK: - HUD

private struct DiveHUD: View {
    @EnvironmentObject var store: BelowStore
    let depth: Double
    private var zone: DepthZone { Ocean.zone(Ocean.zoneIndex(forDepth: Int(depth))) }

    var body: some View {
        VStack(spacing: 8) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 1) {
                    Text("DEPTH").font(.belowBody(10, .bold)).foregroundColor(Sea.inkFaint).tracking(2)
                    Text("\(Int(depth).formattedDepth) m").font(.belowMono(30, .bold)).foregroundColor(Sea.ink)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Pill(text: zone.name, color: zone.accent)
                    Text("\(store.discoveredCount)/\(Ocean.total) found")
                        .font(.belowBody(11, .semibold)).foregroundColor(Sea.inkSoft)
                }
            }
            HStack(spacing: 8) {
                miniStat(AnyView(ThermoGlyph(size: 16, color: Sea.coral)), OceanPhysics.tempText(at: Int(depth)))
                miniStat(AnyView(GaugeGlyph(size: 16, color: Sea.teal)), OceanPhysics.pressureText(at: Int(depth)))
                miniStat(AnyView(SunGlyph(size: 16, color: Sea.gold)), OceanPhysics.lightText(at: Int(depth)))
            }
        }
        .padding(.horizontal, 15).padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Sea.trench.opacity(0.6))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Sea.stroke.opacity(0.35), lineWidth: 1))
                .background(RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(.ultraThinMaterial).opacity(0.6))
        )
    }

    private func miniStat(_ icon: AnyView, _ value: String) -> some View {
        HStack(spacing: 6) {
            icon
            Text(value).font(.belowBody(13, .semibold)).foregroundColor(Sea.ink)
                .lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 7)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Sea.panel.opacity(0.55)))
    }
}

// MARK: - Creature marker

private struct CreatureMarker: View {
    let creature: Creature
    let discovered: Bool
    let bubbles: Bool
    var maxLabelWidth: CGFloat
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                ZStack {
                    if discovered {
                        RadialGlow(color: creature.accent, radius: 70,
                                   opacity: creature.glows ? 0.5 : 0.26)
                    } else if creature.glows {
                        GlowDot(color: creature.accent, size: 9, animate: bubbles).offset(y: -6)
                    }
                    CreatureImage(slug: creature.id)
                        .frame(height: 96)
                        .modifier(SilhouetteIf(active: !discovered))
                }
                .frame(height: 104)

                if discovered {
                    Text(creature.name)
                        .font(.belowBody(11.5, .bold)).foregroundColor(Sea.ink)
                        .lineLimit(1).minimumScaleFactor(0.65)
                        .padding(.horizontal, 9).padding(.vertical, 3)
                        .frame(maxWidth: maxLabelWidth)
                        .background(Capsule().fill(Sea.trench.opacity(0.6)))
                } else {
                    Text("Tap to identify")
                        .font(.belowBody(10, .semibold)).foregroundColor(Sea.inkFaint)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .frame(maxWidth: maxLabelWidth)
                }
            }
        }
        .buttonStyle(PressStyle())
    }
}

private struct SilhouetteIf: ViewModifier {
    let active: Bool
    func body(content: Content) -> some View {
        if active { content.colorMultiply(Color(red: 0.05, green: 0.10, blue: 0.17)).opacity(0.92) }
        else { content }
    }
}

// MARK: - Jump rail

private struct JumpRail: View {
    var onJump: (String) -> Void
    var body: some View {
        VStack(spacing: 9) {
            railDot(Sea.glow, "surface")
            ForEach(Ocean.zones) { z in railDot(z.accent, "zone\(z.id)") }
            railDot(Sea.coral, "floor")
        }
        .padding(.vertical, 11).padding(.horizontal, 6)
        .background(Capsule().fill(Sea.trench.opacity(0.5))
            .overlay(Capsule().stroke(Sea.stroke.opacity(0.3), lineWidth: 1)))
    }
    private func railDot(_ color: Color, _ id: String) -> some View {
        Button { onJump(id) } label: {
            Circle().fill(color).frame(width: 10, height: 10)
                .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 1))
                .shadow(color: color.opacity(0.6), radius: 3)
        }
        .buttonStyle(PressStyle())
    }
}
