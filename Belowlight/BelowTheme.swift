import SwiftUI

// MARK: - Palette (deep-ocean, theme independent — app forces its own colors)

enum Sea {
    // backgrounds, surface -> abyss
    static let surface   = Color(red: 0.180, green: 0.502, blue: 0.702)
    static let shallow   = Color(red: 0.086, green: 0.322, blue: 0.522)
    static let deep      = Color(red: 0.035, green: 0.153, blue: 0.310)
    static let abyss     = Color(red: 0.020, green: 0.078, blue: 0.180)
    static let trench    = Color(red: 0.012, green: 0.043, blue: 0.106)

    // panels & cards
    static let panel     = Color(red: 0.063, green: 0.153, blue: 0.290)
    static let panelSoft = Color(red: 0.094, green: 0.200, blue: 0.353)
    static let card      = Color(red: 0.078, green: 0.176, blue: 0.322)
    static let stroke    = Color(red: 0.235, green: 0.400, blue: 0.545)

    // text
    static let ink       = Color(red: 0.906, green: 0.945, blue: 0.988)
    static let inkSoft   = Color(red: 0.906, green: 0.945, blue: 0.988).opacity(0.68)
    static let inkFaint  = Color(red: 0.906, green: 0.945, blue: 0.988).opacity(0.40)

    // accents
    static let aqua      = Color(red: 0.376, green: 0.812, blue: 1.000)
    static let teal      = Color(red: 0.243, green: 0.741, blue: 0.749)
    static let glow      = Color(red: 0.588, green: 0.902, blue: 1.000)
    static let gold      = Color(red: 0.980, green: 0.820, blue: 0.451) // bioluminescence
    static let coral     = Color(red: 0.965, green: 0.514, blue: 0.463)
    static let violet    = Color(red: 0.612, green: 0.518, blue: 0.929)
    static let kelp      = Color(red: 0.416, green: 0.780, blue: 0.573)

    static let shadow    = Color.black.opacity(0.50)
}

// MARK: - Fonts

extension Font {
    static func belowTitle(_ size: CGFloat) -> Font { .system(size: size, weight: .bold, design: .rounded) }
    static func belowBody(_ size: CGFloat, _ weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
    static func belowMono(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}

// MARK: - Art loading (PNGs bundled under Art/)

final class OceanArt {
    static let shared = OceanArt()
    private var cache: [String: UIImage] = [:]
    private let lock = NSLock()

    private init() {
        NotificationCenter.default.addObserver(
            forName: UIApplication.didReceiveMemoryWarningNotification,
            object: nil, queue: .main) { [weak self] _ in
            guard let self = self else { return }
            self.lock.lock(); self.cache.removeAll(); self.lock.unlock()
        }
    }

    func image(_ name: String) -> UIImage? {
        lock.lock(); defer { lock.unlock() }
        if let img = cache[name] { return img }
        guard let url = Bundle.main.url(forResource: name, withExtension: "png", subdirectory: "Art"),
              let img = UIImage(contentsOfFile: url.path) else { return nil }
        cache[name] = img
        return img
    }
}

struct ArtImage: View {
    let name: String
    var contentMode: ContentMode = .fit
    var fallback: Color = Sea.panelSoft
    var body: some View {
        if let ui = OceanArt.shared.image(name) {
            Image(uiImage: ui).resizable().aspectRatio(contentMode: contentMode)
        } else {
            Rectangle().fill(fallback)
        }
    }
}

/// A creature cutout PNG (transparent).
struct CreatureImage: View {
    let slug: String
    var body: some View {
        ArtImage(name: "creature_\(slug)", contentMode: .fit, fallback: .clear)
    }
}

// MARK: - Backgrounds

/// Full-bleed vertical ocean gradient used across the app.
struct OceanBackdrop: View {
    var colors: [Color] = [Sea.shallow, Sea.deep, Sea.abyss]
    var body: some View {
        LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}

// MARK: - Shared components

struct GlassCard<Content: View>: View {
    var padding: CGFloat = 16
    var tint: Color = Sea.card
    var corner: CGFloat = 22
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(tint.opacity(0.88))
                    .overlay(
                        RoundedRectangle(cornerRadius: corner, style: .continuous)
                            .stroke(Sea.stroke.opacity(0.45), lineWidth: 1)
                    )
                    .shadow(color: Sea.shadow, radius: 12, x: 0, y: 6)
            )
    }
}

struct SectionHeader: View {
    let title: String
    var caption: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.belowTitle(21)).foregroundColor(Sea.ink)
            if let caption = caption {
                Text(caption).font(.belowBody(13)).foregroundColor(Sea.inkSoft)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PrimaryButton: View {
    let title: String
    var tint: Color = Sea.aqua
    var textColor: Color = Sea.trench
    var icon: AnyView? = nil
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                if let icon = icon { icon }
                Text(title).font(.belowBody(17, .bold))
            }
            .foregroundColor(textColor)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                Capsule().fill(tint)
                    .shadow(color: tint.opacity(0.45), radius: 12, x: 0, y: 5)
            )
        }
        .buttonStyle(PressStyle())
    }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct BelowSwitch: View {
    @Binding var isOn: Bool
    var body: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { isOn.toggle() }
        } label: {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(isOn ? Sea.aqua : Sea.stroke.opacity(0.5))
                    .frame(width: 52, height: 31)
                Circle().fill(Color.white).frame(width: 25, height: 25)
                    .shadow(color: Sea.shadow, radius: 2, x: 0, y: 1)
                    .padding(3)
            }
        }
        .buttonStyle(PressStyle())
    }
}

struct Pill: View {
    let text: String
    var color: Color = Sea.aqua
    var body: some View {
        Text(text)
            .font(.belowBody(11, .bold))
            .foregroundColor(color)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(Capsule().fill(color.opacity(0.16)))
            .overlay(Capsule().stroke(color.opacity(0.42), lineWidth: 1))
    }
}

struct StatChip: View {
    let label: String
    let value: String
    var accent: Color = Sea.teal
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label.uppercased())
                .font(.belowBody(10, .bold)).foregroundColor(Sea.inkFaint)
                .lineLimit(1)
            Text(value).font(.belowBody(16, .bold)).foregroundColor(Sea.ink)
                .lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12).padding(.vertical, 11)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Sea.panel.opacity(0.7))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(accent.opacity(0.25), lineWidth: 1)
                )
        )
    }
}

struct BannerHeader: View {
    let image: String
    let title: String
    let caption: String
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            ArtImage(name: image, contentMode: .fill, fallback: Sea.panel)
                .frame(maxWidth: .infinity)
                .frame(height: 150)
                .clipped()
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0.0),
                    .init(color: Color.black.opacity(0.55), location: 0.5),
                    .init(color: Color.black.opacity(0.88), location: 1.0)
                ],
                startPoint: UnitPoint(x: 0.5, y: 0.62), endPoint: .bottom)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.belowTitle(27)).foregroundColor(.white)
                Text(caption).font(.belowBody(13)).foregroundColor(.white.opacity(0.92))
            }
            .padding(.horizontal, 18).padding(.bottom, 14)
        }
        .frame(height: 150)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Sea.stroke.opacity(0.45), lineWidth: 1)
        )
        .shadow(color: Sea.shadow, radius: 12, x: 0, y: 6)
    }
}

// MARK: - Progress ring

struct ProgressRing: View {
    var progress: Double          // 0...1
    var size: CGFloat = 54
    var lineWidth: CGFloat = 6
    var color: Color = Sea.aqua
    var body: some View {
        ZStack {
            Circle().stroke(Sea.stroke.opacity(0.35), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.001, min(1, progress)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(Int((progress*100).rounded()))%")
                .font(.belowBody(size*0.24, .bold)).foregroundColor(Sea.ink)
        }
        .frame(width: size, height: size)
    }
}
