import SwiftUI

struct MoreView: View {
    @EnvironmentObject var store: BelowStore
    @State private var showPrivacy = false
    @State private var showReset = false
    @State private var showVessels = false

    @Environment(\.horizontalSizeClass) private var hSize
    private var awardCols: [GridItem] {
        Adaptive.grid(Adaptive.columns(2, 3, isRegular: hSize == .regular))
    }

    var body: some View {
        ZStack {
            OceanBackdrop(colors: [Sea.deep, Sea.abyss, Sea.trench])
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    BannerHeader(image: "banner_more",
                                 title: "The Explorer",
                                 caption: "Your progress, awards & settings")

                    factCard
                    awardsSection
                    profileSection
                    vesselSection
                    settingsSection
                    aboutSection
                    Color.clear.frame(height: 90)
                }
                .adaptiveColumn()
                .padding(.horizontal, 16).padding(.top, 8)
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showPrivacy) {
            BelowPrivacyView()
        }
        .sheet(isPresented: $showVessels) {
            VesselPickerView().environmentObject(store)
        }
        .alert("Reset all progress?", isPresented: $showReset) {
            Button("Reset", role: .destructive) {
                withAnimation { store.resetProgress() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This clears every discovery, your deepest dive and all awards. It cannot be undone.")
        }
    }

    // MARK: - Surface fact

    private var factCard: some View {
        let idx = dayIndex(Ocean.dailyFacts.count)
        return GlassCard(tint: Sea.panel) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    SunGlyph(size: 18, color: Sea.gold)
                    Text("Surface Fact").font(.belowBody(13, .bold)).foregroundColor(Sea.gold)
                    Spacer()
                }
                Text(Ocean.dailyFacts[idx])
                    .font(.belowBody(15)).foregroundColor(Sea.ink)
                    .fixedSize(horizontal: false, vertical: true).lineSpacing(2)
            }
        }
    }

    private func dayIndex(_ count: Int) -> Int {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 0
        return count == 0 ? 0 : ((day % count) + count) % count
    }

    // MARK: - Awards

    private var awardsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionHeader(title: "Awards",
                              caption: "\(store.unlockedAwardsCount) of \(Ocean.awards.count) earned")
                Spacer()
            }
            LazyVGrid(columns: awardCols, spacing: 12) {
                ForEach(Ocean.awards) { award in
                    AwardCard(award: award,
                              unlocked: store.isAwardUnlocked(award),
                              progress: award.progress(store))
                }
            }
        }
    }

    // MARK: - Profile & vessel

    private var profileSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "About you",
                          caption: "Optional — makes depth and size personal")
            GlassCard {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Height").font(.belowBody(14, .semibold)).foregroundColor(Sea.ink)
                            Spacer()
                            Text(store.profileHeightCM > 0
                                 ? String(format: "%.0f cm", store.profileHeightCM)
                                 : "not set")
                                .font(.belowMono(13, .bold)).foregroundColor(Sea.aqua)
                        }
                        Slider(value: $store.profileHeightCM, in: 0...220, step: 1)
                            .accentColor(Sea.aqua)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Weight").font(.belowBody(14, .semibold)).foregroundColor(Sea.ink)
                            Spacer()
                            Text(store.profileWeightKG > 0
                                 ? String(format: "%.0f kg", store.profileWeightKG)
                                 : "not set")
                                .font(.belowMono(13, .bold)).foregroundColor(Sea.aqua)
                        }
                        Slider(value: $store.profileWeightKG, in: 0...200, step: 1)
                            .accentColor(Sea.aqua)
                    }
                    if store.hasProfile {
                        Text(BodyScale.pressurePhrase(depth: 1_000,
                                                      heightCM: store.profileHeightCM,
                                                      weightKG: store.profileWeightKG)
                             + " — at 1,000 m.")
                            .font(.belowBody(12)).foregroundColor(Sea.glow)
                            .fixedSize(horizontal: false, vertical: true)
                        Button { store.clearProfile() } label: {
                            Text("Clear").font(.belowBody(13, .semibold)).foregroundColor(Sea.coral)
                        }
                    }
                    Text("Stored only on this device.")
                        .font(.belowBody(11)).foregroundColor(Sea.inkFaint)
                }
            }
        }
    }

    private var vesselSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Your craft",
                          caption: "\(Ranks.unlockedVessels(xp: store.xp).count) of \(Vessels.all.count) unlocked")
            Button { showVessels = true } label: {
                GlassCard(tint: Sea.panel) {
                    HStack(spacing: 12) {
                        ArtImage(name: store.vessel.art, contentMode: .fit, fallback: .clear)
                            .frame(width: 58, height: 44)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(store.vessel.name)
                                .font(.belowBody(15, .bold)).foregroundColor(Sea.ink)
                            Text("Reaches \(store.vessel.limitLabel)")
                                .font(.belowBody(12)).foregroundColor(Sea.inkSoft)
                        }
                        Spacer()
                        ChevronGlyph(pointing: .trailing, size: 15, color: Sea.inkFaint)
                    }
                }
            }
            .buttonStyle(PressStyle())
        }
    }

    // MARK: - Settings

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Settings")
            GlassCard(padding: 6) {
                VStack(spacing: 0) {
                    settingRow(title: "Motion & bubbles",
                               subtitle: "Drifting bubbles and marine snow",
                               isOn: $store.bubblesOn)
                    divider
                    settingRow(title: "Haptics",
                               subtitle: "Gentle taps on discovery",
                               isOn: $store.hapticsOn)
                    divider
                    settingRow(title: "Scientific names",
                               subtitle: "Show Latin species names",
                               isOn: $store.showLatin)
                }
            }
        }
    }

    private var divider: some View {
        Rectangle().fill(Sea.stroke.opacity(0.25)).frame(height: 1).padding(.horizontal, 10)
    }

    private func settingRow(title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.belowBody(15, .semibold)).foregroundColor(Sea.ink)
                Text(subtitle).font(.belowBody(11.5)).foregroundColor(Sea.inkSoft)
            }
            Spacer()
            BelowSwitch(isOn: isOn)
        }
        .padding(.horizontal, 12).padding(.vertical, 12)
    }

    // MARK: - About

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "About")
            GlassCard {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Belowlight is a calm, offline journey down through the ocean's five great layers — from the sunlit surface to the crushing dark of the trenches. Every creature waits at its real depth, and every landmark is drawn to true scale, so you can feel just how deep the sea really goes.")
                        .font(.belowBody(14)).foregroundColor(Sea.inkSoft)
                        .fixedSize(horizontal: false, vertical: true).lineSpacing(2)
                    Text("All \(Ocean.total) creatures, \(Ocean.zones.count) zones and \(Ocean.landmarks.count) landmarks are stored on your device. No account, no internet, no tracking.")
                        .font(.belowBody(12)).foregroundColor(Sea.inkFaint)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Button { showPrivacy = true } label: {
                aboutRow(title: "Privacy Policy", accent: Sea.teal)
            }.buttonStyle(PressStyle())

            Button { showReset = true } label: {
                aboutRow(title: "Reset Progress", accent: Sea.coral)
            }.buttonStyle(PressStyle())

            Text("Version 1.0")
                .font(.belowBody(11, .semibold)).foregroundColor(Sea.inkFaint)
                .frame(maxWidth: .infinity)
                .padding(.top, 4)
        }
    }

    private func aboutRow(title: String, accent: Color) -> some View {
        HStack {
            Text(title).font(.belowBody(15, .semibold)).foregroundColor(accent)
            Spacer()
            ChevronGlyph(pointing: .trailing, size: 15, color: Sea.inkFaint)
        }
        .padding(.horizontal, 16).padding(.vertical, 15)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(Sea.card.opacity(0.7))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Sea.stroke.opacity(0.3), lineWidth: 1)))
    }
}

// MARK: - Privacy

private struct BelowPrivacyView: View {
    @Environment(\.presentationMode) private var presentationMode

    var body: some View {
        NavigationView {
            ZStack {
                OceanBackdrop(colors: [Sea.deep, Sea.abyss, Sea.trench])
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        policySection("Overview",
                                      "Belowlight works entirely on your device. The app does not require an account, does not connect to the internet and does not send any information anywhere.")
                        policySection("What is stored",
                                      "Your discoveries, deepest dive, awards, optional height and weight, and settings are saved only in the app's private storage on this device. Nothing is uploaded or shared.")
                        policySection("Analytics & tracking",
                                      "Belowlight contains no analytics, no advertising and no third-party code that collects data. The app never tracks you across other apps or websites.")
                        policySection("Your control",
                                      "You can erase everything at any time with \"Reset Progress\" in About, or by deleting the app. Removing the app removes all of its data.")
                    }
                    .padding(16)
                }
            }
            .navigationBarTitle("Privacy Policy", displayMode: .inline)
            .navigationBarItems(trailing: Button("Done") {
                presentationMode.wrappedValue.dismiss()
            })
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .preferredColorScheme(.dark)
    }

    private func policySection(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.belowBody(15, .semibold))
                .foregroundColor(Sea.ink)
            Text(text)
                .font(.belowBody(13))
                .foregroundColor(Sea.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Award card

private struct AwardCard: View {
    let award: Award
    let unlocked: Bool
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                AwardGlyph(size: 40, color: award.accent, locked: !unlocked)
                Spacer()
                if unlocked {
                    CheckGlyph(size: 18, color: award.accent)
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(award.title)
                    .font(.belowBody(14, .bold))
                    .foregroundColor(unlocked ? Sea.ink : Sea.inkSoft)
                    .lineLimit(1).minimumScaleFactor(0.7)
                Text(award.detail)
                    .font(.belowBody(11.5)).foregroundColor(Sea.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if !unlocked {
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Sea.stroke.opacity(0.3)).frame(height: 5)
                        Capsule().fill(award.accent).frame(width: g.size.width * CGFloat(progress), height: 5)
                    }
                }
                .frame(height: 5)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 148, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(unlocked ? award.accent.opacity(0.12) : Sea.card.opacity(0.7))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(unlocked ? award.accent.opacity(0.5) : Sea.stroke.opacity(0.3), lineWidth: 1))
        )
    }
}
