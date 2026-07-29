import SwiftUI

// All icons are custom Shape/Canvas drawings — no SF Symbols, no emoji.

// MARK: - Shapes

enum ChevronDir { case up, down, leading, trailing }

/// A downward-pointing chevron (used stacked for the "dive" motif).
struct ChevronShape: Shape {
    var pointing: ChevronDir = .down
    func path(in r: CGRect) -> Path {
        var p = Path()
        let w = r.width, h = r.height
        switch pointing {
        case .down:
            p.move(to: CGPoint(x: 0, y: h*0.25))
            p.addLine(to: CGPoint(x: w*0.5, y: h*0.75))
            p.addLine(to: CGPoint(x: w, y: h*0.25))
        case .up:
            p.move(to: CGPoint(x: 0, y: h*0.75))
            p.addLine(to: CGPoint(x: w*0.5, y: h*0.25))
            p.addLine(to: CGPoint(x: w, y: h*0.75))
        case .leading:
            p.move(to: CGPoint(x: w*0.75, y: 0))
            p.addLine(to: CGPoint(x: w*0.25, y: h*0.5))
            p.addLine(to: CGPoint(x: w*0.75, y: h))
        case .trailing:
            p.move(to: CGPoint(x: w*0.25, y: 0))
            p.addLine(to: CGPoint(x: w*0.75, y: h*0.5))
            p.addLine(to: CGPoint(x: w*0.25, y: h))
        }
        return p
    }
}

/// A gentle sine wave across the rect.
struct WaveShape: Shape {
    var amplitude: CGFloat = 0.22
    var cycles: CGFloat = 1.4
    func path(in r: CGRect) -> Path {
        var p = Path()
        let steps = 60
        for i in 0...steps {
            let t = CGFloat(i)/CGFloat(steps)
            let x = r.minX + t*r.width
            let y = r.midY + sin(t*cycles*2*CGFloat.pi)*r.height*amplitude
            if i == 0 { p.move(to: CGPoint(x: x, y: y)) } else { p.addLine(to: CGPoint(x: x, y: y)) }
        }
        return p
    }
}

/// A simple stylised fish silhouette.
struct FishShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let w = r.width, h = r.height
        p.move(to: CGPoint(x: w*0.16, y: h*0.5))
        p.addQuadCurve(to: CGPoint(x: w*0.72, y: h*0.5),
                       control: CGPoint(x: w*0.44, y: h*0.06))
        p.addLine(to: CGPoint(x: w*1.0, y: h*0.22))
        p.addLine(to: CGPoint(x: w*0.86, y: h*0.5))
        p.addLine(to: CGPoint(x: w*1.0, y: h*0.78))
        p.addLine(to: CGPoint(x: w*0.72, y: h*0.5))
        p.addQuadCurve(to: CGPoint(x: w*0.16, y: h*0.5),
                       control: CGPoint(x: w*0.44, y: h*0.94))
        p.closeSubpath()
        return p
    }
}

/// A five-point star.
struct StarShape: Shape {
    var points: Int = 5
    func path(in r: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: r.midX, y: r.midY)
        let outer = min(r.width, r.height)/2
        let inner = outer*0.44
        let n = points*2
        for i in 0..<n {
            let ang = -CGFloat.pi/2 + CGFloat(i)*CGFloat.pi/CGFloat(points)
            let rad = i.isMultiple(of: 2) ? outer : inner
            let pt = CGPoint(x: c.x + cos(ang)*rad, y: c.y + sin(ang)*rad)
            if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
        }
        p.closeSubpath()
        return p
    }
}

/// Teardrop / water droplet.
struct DropShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let w = r.width, h = r.height
        p.move(to: CGPoint(x: w*0.5, y: 0))
        p.addQuadCurve(to: CGPoint(x: w, y: h*0.62), control: CGPoint(x: w*1.05, y: h*0.28))
        p.addArc(center: CGPoint(x: w*0.5, y: h*0.62), radius: w*0.5,
                 startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false)
        p.addQuadCurve(to: CGPoint(x: w*0.5, y: 0), control: CGPoint(x: -w*0.05, y: h*0.28))
        p.closeSubpath()
        return p
    }
}

// MARK: - Icon views (line style, tab bar & inline)

struct DiveGlyph: View {   // three descending chevrons — "dive down"
    var size: CGFloat = 24
    var color: Color = Sea.ink
    var body: some View {
        VStack(spacing: size*0.11) {
            ChevronShape(pointing: .down).stroke(color, style: .init(lineWidth: size*0.11, lineCap: .round, lineJoin: .round))
                .frame(width: size*0.7, height: size*0.28).opacity(0.55)
            ChevronShape(pointing: .down).stroke(color, style: .init(lineWidth: size*0.12, lineCap: .round, lineJoin: .round))
                .frame(width: size*0.82, height: size*0.32).opacity(0.8)
            ChevronShape(pointing: .down).stroke(color, style: .init(lineWidth: size*0.13, lineCap: .round, lineJoin: .round))
                .frame(width: size*0.94, height: size*0.36)
        }
        .frame(width: size, height: size)
    }
}

struct JournalGlyph: View {   // open book
    var size: CGFloat = 24
    var color: Color = Sea.ink
    var body: some View {
        Canvas { ctx, s in
            let w = s.width, h = s.height
            let lw = size*0.09
            var spine = Path(); spine.move(to: .init(x: w*0.5, y: h*0.18)); spine.addLine(to: .init(x: w*0.5, y: h*0.86))
            ctx.stroke(spine, with: .color(color), lineWidth: lw)
            for side in [0,1] {
                var pg = Path()
                let x0 = side == 0 ? w*0.5 : w*0.5
                let dir: CGFloat = side == 0 ? -1 : 1
                pg.move(to: .init(x: x0, y: h*0.18))
                pg.addQuadCurve(to: .init(x: x0 + dir*w*0.36, y: h*0.24),
                                control: .init(x: x0 + dir*w*0.2, y: h*0.14))
                pg.addLine(to: .init(x: x0 + dir*w*0.36, y: h*0.88))
                pg.addQuadCurve(to: .init(x: x0, y: h*0.86),
                                control: .init(x: x0 + dir*w*0.2, y: h*0.82))
                pg.closeSubpath()
                ctx.stroke(pg, with: .color(color), style: .init(lineWidth: lw, lineJoin: .round))
            }
            // text lines
            for i in 0..<3 {
                let y = h*(0.42 + Double(i)*0.15)
                var l = Path(); l.move(to: .init(x: w*0.2, y: y)); l.addLine(to: .init(x: w*0.4, y: y))
                ctx.stroke(l, with: .color(color.opacity(0.6)), lineWidth: lw*0.7)
                var r = Path(); r.move(to: .init(x: w*0.6, y: y)); r.addLine(to: .init(x: w*0.8, y: y))
                ctx.stroke(r, with: .color(color.opacity(0.6)), lineWidth: lw*0.7)
            }
        }
        .frame(width: size, height: size)
    }
}

struct ZonesGlyph: View {   // stacked wave layers
    var size: CGFloat = 24
    var color: Color = Sea.ink
    var body: some View {
        VStack(spacing: size*0.16) {
            ForEach(0..<3) { i in
                WaveShape(amplitude: 0.5, cycles: 1.3)
                    .stroke(color.opacity(1 - Double(i)*0.22),
                            style: .init(lineWidth: size*0.11, lineCap: .round))
                    .frame(width: size, height: size*0.16)
            }
        }
        .frame(width: size, height: size)
    }
}

struct MoreGlyph: View {   // compass-like ring with a needle
    var size: CGFloat = 24
    var color: Color = Sea.ink
    var body: some View {
        ZStack {
            Circle().stroke(color, lineWidth: size*0.10)
            Path { p in
                let c = CGPoint(x: size/2, y: size/2)
                p.move(to: CGPoint(x: c.x, y: c.y - size*0.26))
                p.addLine(to: CGPoint(x: c.x + size*0.14, y: c.y))
                p.addLine(to: CGPoint(x: c.x, y: c.y + size*0.26))
                p.addLine(to: CGPoint(x: c.x - size*0.14, y: c.y))
                p.closeSubpath()
            }.fill(color)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Small inline glyphs

struct LockGlyph: View {
    var size: CGFloat = 18
    var color: Color = Sea.inkFaint
    var body: some View {
        Canvas { ctx, s in
            let w = s.width, h = s.height, lw = size*0.1
            let body = CGRect(x: w*0.22, y: h*0.44, width: w*0.56, height: h*0.42)
            ctx.fill(Path(roundedRect: body, cornerRadius: w*0.1), with: .color(color))
            var shackle = Path()
            shackle.addArc(center: .init(x: w*0.5, y: h*0.44), radius: w*0.2,
                           startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
            ctx.stroke(shackle, with: .color(color), lineWidth: lw*1.4)
        }
        .frame(width: size, height: size)
    }
}

struct CheckGlyph: View {
    var size: CGFloat = 18
    var color: Color = Sea.aqua
    var body: some View {
        Path { p in
            p.move(to: CGPoint(x: size*0.2, y: size*0.55))
            p.addLine(to: CGPoint(x: size*0.42, y: size*0.76))
            p.addLine(to: CGPoint(x: size*0.82, y: size*0.28))
        }
        .stroke(color, style: .init(lineWidth: size*0.13, lineCap: .round, lineJoin: .round))
        .frame(width: size, height: size)
    }
}

struct CloseGlyph: View {
    var size: CGFloat = 18
    var color: Color = Sea.ink
    var body: some View {
        Path { p in
            p.move(to: CGPoint(x: size*0.25, y: size*0.25)); p.addLine(to: CGPoint(x: size*0.75, y: size*0.75))
            p.move(to: CGPoint(x: size*0.75, y: size*0.25)); p.addLine(to: CGPoint(x: size*0.25, y: size*0.75))
        }
        .stroke(color, style: .init(lineWidth: size*0.12, lineCap: .round))
        .frame(width: size, height: size)
    }
}

struct ChevronGlyph: View {
    var pointing: ChevronDir = .trailing
    var size: CGFloat = 16
    var color: Color = Sea.inkSoft
    var body: some View {
        ChevronShape(pointing: pointing)
            .stroke(color, style: .init(lineWidth: size*0.14, lineCap: .round, lineJoin: .round))
            .frame(width: size*0.6, height: size)
    }
}

/// Thermometer (temperature).
struct ThermoGlyph: View {
    var size: CGFloat = 20
    var color: Color = Sea.coral
    var body: some View {
        Canvas { ctx, s in
            let w = s.width, h = s.height, lw = size*0.1
            var stem = Path()
            stem.addRoundedRect(in: CGRect(x: w*0.42, y: h*0.1, width: w*0.16, height: h*0.55), cornerSize: .init(width: w*0.08, height: w*0.08))
            ctx.stroke(stem, with: .color(color), lineWidth: lw)
            ctx.fill(Path(ellipseIn: CGRect(x: w*0.32, y: h*0.58, width: w*0.36, height: h*0.36)), with: .color(color))
            ctx.fill(Path(roundedRect: CGRect(x: w*0.46, y: h*0.28, width: w*0.08, height: h*0.42), cornerRadius: w*0.04), with: .color(color))
        }
        .frame(width: size, height: size)
    }
}

/// Pressure gauge (semicircle + needle).
struct GaugeGlyph: View {
    var size: CGFloat = 20
    var color: Color = Sea.teal
    var body: some View {
        Canvas { ctx, s in
            let w = s.width, h = s.height, lw = size*0.1
            var arc = Path()
            arc.addArc(center: .init(x: w*0.5, y: h*0.7), radius: w*0.4,
                       startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
            ctx.stroke(arc, with: .color(color), style: .init(lineWidth: lw, lineCap: .round))
            var needle = Path()
            needle.move(to: .init(x: w*0.5, y: h*0.7))
            needle.addLine(to: .init(x: w*0.72, y: h*0.42))
            ctx.stroke(needle, with: .color(color), style: .init(lineWidth: lw, lineCap: .round))
            ctx.fill(Path(ellipseIn: CGRect(x: w*0.44, y: h*0.64, width: w*0.12, height: w*0.12)), with: .color(color))
        }
        .frame(width: size, height: size)
    }
}

/// Sun / light glyph.
struct SunGlyph: View {
    var size: CGFloat = 20
    var color: Color = Sea.gold
    var body: some View {
        Canvas { ctx, s in
            let c = CGPoint(x: s.width/2, y: s.height/2)
            let r = size*0.2
            ctx.fill(Path(ellipseIn: CGRect(x: c.x-r, y: c.y-r, width: r*2, height: r*2)), with: .color(color))
            for i in 0..<8 {
                let a = CGFloat(i)*CGFloat.pi/4
                var ray = Path()
                ray.move(to: .init(x: c.x + cos(a)*r*1.5, y: c.y + sin(a)*r*1.5))
                ray.addLine(to: .init(x: c.x + cos(a)*r*2.3, y: c.y + sin(a)*r*2.3))
                ctx.stroke(ray, with: .color(color), style: .init(lineWidth: size*0.09, lineCap: .round))
            }
        }
        .frame(width: size, height: size)
    }
}

/// Depth glyph — down arrow with tick marks.
struct DepthGlyph: View {
    var size: CGFloat = 20
    var color: Color = Sea.aqua
    var body: some View {
        Canvas { ctx, s in
            let w = s.width, h = s.height, lw = size*0.1
            var shaft = Path(); shaft.move(to: .init(x: w*0.5, y: h*0.12)); shaft.addLine(to: .init(x: w*0.5, y: h*0.82))
            ctx.stroke(shaft, with: .color(color), style: .init(lineWidth: lw, lineCap: .round))
            var head = Path()
            head.move(to: .init(x: w*0.3, y: h*0.62)); head.addLine(to: .init(x: w*0.5, y: h*0.86)); head.addLine(to: .init(x: w*0.7, y: h*0.62))
            ctx.stroke(head, with: .color(color), style: .init(lineWidth: lw, lineCap: .round, lineJoin: .round))
            for (i, y) in [0.24, 0.42, 0.6].enumerated() {
                var t = Path(); t.move(to: .init(x: w*0.72, y: h*y)); t.addLine(to: .init(x: w*(0.72+0.14+Double(i)*0.0), y: h*y))
                ctx.stroke(t, with: .color(color.opacity(0.6)), lineWidth: lw*0.8)
            }
        }
        .frame(width: size, height: size)
    }
}

/// Learn tab — an open book above a wave.
struct LearnGlyph: View {
    var size: CGFloat = 24
    var color: Color = Sea.ink
    var body: some View {
        Canvas { ctx, s in
            let w = s.width, h = s.height
            let lw = size * 0.085
            var left = Path()
            left.move(to: .init(x: w*0.5, y: h*0.24))
            left.addLine(to: .init(x: w*0.14, y: h*0.34))
            left.addLine(to: .init(x: w*0.14, y: h*0.66))
            left.addLine(to: .init(x: w*0.5, y: h*0.56))
            ctx.stroke(left, with: .color(color), style: .init(lineWidth: lw, lineJoin: .round))
            var right = Path()
            right.move(to: .init(x: w*0.5, y: h*0.24))
            right.addLine(to: .init(x: w*0.86, y: h*0.34))
            right.addLine(to: .init(x: w*0.86, y: h*0.66))
            right.addLine(to: .init(x: w*0.5, y: h*0.56))
            ctx.stroke(right, with: .color(color), style: .init(lineWidth: lw, lineJoin: .round))
            var spine = Path()
            spine.move(to: .init(x: w*0.5, y: h*0.24))
            spine.addLine(to: .init(x: w*0.5, y: h*0.56))
            ctx.stroke(spine, with: .color(color), lineWidth: lw)
            var wave = Path()
            wave.move(to: .init(x: w*0.10, y: h*0.82))
            for i in 0...24 {
                let t = Double(i)/24.0
                wave.addLine(to: .init(x: w*(0.10 + 0.80*t),
                                       y: h*0.82 + sin(t*6.0)*h*0.05))
            }
            ctx.stroke(wave, with: .color(color.opacity(0.8)),
                       style: .init(lineWidth: lw*0.9, lineCap: .round))
        }
        .frame(width: size, height: size)
    }
}

/// Award medallion.
struct AwardGlyph: View {
    var size: CGFloat = 22
    var color: Color = Sea.gold
    var locked: Bool = false
    var body: some View {
        ZStack {
            Circle().fill(locked ? Sea.stroke.opacity(0.4) : color.opacity(0.22))
            Circle().stroke(locked ? Sea.stroke : color, lineWidth: size*0.07)
            if locked {
                LockGlyph(size: size*0.5, color: Sea.inkFaint)
            } else {
                StarShape().fill(color).frame(width: size*0.5, height: size*0.5)
            }
        }
        .frame(width: size, height: size)
    }
}
