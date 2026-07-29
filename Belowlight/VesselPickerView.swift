import SwiftUI

struct VesselPickerView: View {
    @EnvironmentObject var store: BelowStore
    @Environment(\.presentationMode) var presentation

    var body: some View {
        ZStack {
            LinearGradient(colors: [Sea.deep, Sea.trench], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    VStack(spacing: 4) {
                        Text("Choose Your Craft").font(.belowTitle(24)).foregroundColor(Sea.ink)
                        Text("Each vessel reaches only so deep.")
                            .font(.belowBody(13)).foregroundColor(Sea.inkSoft)
                    }
                    .padding(.top, 18)

                    ForEach(Vessels.all) { v in
                        let unlocked = store.isVesselUnlocked(v)
                        Button {
                            guard unlocked else { return }
                            Haptics.light()
                            store.selectVessel(v.id)
                            presentation.wrappedValue.dismiss()
                        } label: {
                            VesselRow(vessel: v, unlocked: unlocked,
                                      selected: store.currentVesselID == v.id)
                        }
                        .buttonStyle(PressStyle())
                        .disabled(!unlocked)
                    }
                    Color.clear.frame(height: 24)
                }
                .frame(maxWidth: Adaptive.contentWidth)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 16)
            }
        }
        .overlay(alignment: .topTrailing) {
            Button { presentation.wrappedValue.dismiss() } label: {
                ZStack {
                    Circle().fill(Sea.trench.opacity(0.6))
                        .overlay(Circle().stroke(Sea.stroke.opacity(0.5), lineWidth: 1))
                    CloseGlyph(size: 16, color: Sea.ink)
                }
                .frame(width: 34, height: 34)
            }
            .padding(.trailing, 20).padding(.top, 16)
        }
    }
}

private struct VesselRow: View {
    let vessel: Vessel
    let unlocked: Bool
    let selected: Bool

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(unlocked ? vessel.accent.opacity(0.14) : Sea.panel.opacity(0.5))
                ArtImage(name: vessel.art, contentMode: .fit, fallback: .clear)
                    .frame(height: 54).padding(6)
                    .opacity(unlocked ? 1 : 0.35)
                if !unlocked { LockGlyph(size: 22, color: Sea.inkFaint) }
            }
            .frame(width: 84, height: 68)

            VStack(alignment: .leading, spacing: 3) {
                Text(vessel.name)
                    .font(.belowBody(16, .bold))
                    .foregroundColor(unlocked ? Sea.ink : Sea.inkSoft)
                Text(unlocked ? vessel.note : "Unlocks at \(Ranks.all[vessel.unlockRank - 1].name)")
                    .font(.belowBody(11.5)).foregroundColor(Sea.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
                Pill(text: "Reaches \(vessel.limitLabel)", color: vessel.accent)
                    .padding(.top, 2)
            }
            Spacer(minLength: 0)
            if selected { CheckGlyph(size: 20, color: vessel.accent) }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(selected ? vessel.accent.opacity(0.10) : Sea.card.opacity(0.7))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(selected ? vessel.accent.opacity(0.55) : Sea.stroke.opacity(0.3), lineWidth: 1))
        )
    }
}
