import SwiftUI

// MARK: - Themed slides

/// Slides that a theme draws its own way: a trail map in Terrain, a high score table in Arcade, a movie poster
/// in Poster… Any slide not listed here uses the standard layout over the theme's background.
struct ThemedSlides: View {
    let style: WrappedStyle
    let slide: WrappedSlide
    let data: WrappedData
    let playingGenre: String?
    let songReceipt: (StatsStore.SongStat) -> Void
    let artistReceipt: (StatsStore.ArtistStat) -> Void
    let playGenre: (String) -> Void
    let share: () -> Void

    private static let slides: [WrappedStyle: Set<WrappedSlide>] = [
        .terrain: [.minutes, .biggestDay, .topSongs],
        .shapes: [.minutes, .topSongs, .topArtist, .genres, .soundStatus],
        .vinyl: [.topSongs],
        .riso: [.topSongs],
        .drive: [.minutes, .topSongs, .topArtist],
        .lava: [.minutes, .topSongs],
        .poster: [.topArtist, .topSongs, .biggestDay, .streak, .skipped, .minutes],
        .arcade: [.topSongs, .topArtist, .minutes, .genres, .summary],
        .collage: [.topArtist, .topSongs, .soundStatus, .minutes]
    ]

    static func isBespoke(_ style: WrappedStyle, _ slide: WrappedSlide) -> Bool {
        slides[style]?.contains(slide) ?? false
    }

    /// Which background scene a slide gets.
    static func scene(_ style: WrappedStyle, _ slide: WrappedSlide, position: Int) -> Int {
        switch style {
        case .terrain:
            return slide == .minutes ? 1 : (slide == .biggestDay ? 2 : 0)
        case .shapes:
            switch slide {
            case .topArtist, .streak, .compare, .discoveries: return 1
            case .minutes, .genres, .soundStatus: return 2
            default: return 0
            }
        case .drive:
            switch slide {
            case .topArtist: return 1
            case .minutes, .topSongs: return 2
            default: return [0, 2, 1][position % 3]
            }
        case .poster, .collage, .arcade:
            return isBespoke(style, slide) ? 1 : 0
        default:
            return 0
        }
    }

    /// Designs that fill the whole screen, so the background behind them can stop moving.
    static func coversScreen(_ style: WrappedStyle, _ slide: WrappedSlide) -> Bool {
        switch (style, slide) {
        case (.drive, .minutes), (.drive, .topSongs), (.poster, .topArtist), (.poster, .skipped), (.poster, .minutes): true
        default: false
        }
    }

    /// Some designs need light paper (a newspaper) or a dark room (a movie poster). nil means either is fine.
    static func wantsLight(_ style: WrappedStyle, _ slide: WrappedSlide) -> Bool? {
        guard style == .poster, isBespoke(style, slide) else { return nil }
        return !(slide == .topArtist || slide == .streak)
    }

    var body: some View {
        switch (style, slide) {
        case (.terrain, .minutes): TerrainSummit(data: data)
        case (.terrain, .biggestDay): TerrainTarget(data: data)
        case (.terrain, .topSongs): TerrainTrail(data: data, open: songReceipt)
        case (.shapes, .minutes): ShapesMinutes(data: data)
        case (.shapes, .topSongs): ShapesSongs(data: data, open: songReceipt)
        case (.shapes, .topArtist): ShapesArtist(data: data, open: artistReceipt)
        case (.shapes, .genres): ShapesGenres(data: data, playing: playingGenre, play: playGenre)
        case (.shapes, .soundStatus): ShapesStatus(data: data)
        case (.vinyl, .topSongs): VinylSleeve(data: data, open: songReceipt)
        case (.riso, .topSongs): RisoZine(data: data, open: songReceipt)
        case (.drive, .minutes): DriveDesktop(data: data)
        case (.drive, .topSongs): DriveTape(data: data, open: songReceipt)
        case (.drive, .topArtist): DriveArrival(data: data, open: artistReceipt)
        case (.lava, .minutes): LavaLamp(data: data)
        case (.lava, .topSongs): LavaBubbles(data: data, open: songReceipt)
        case (.poster, .topArtist): PosterMovie(data: data, open: artistReceipt)
        case (.poster, .topSongs): PosterLineup(data: data, open: songReceipt)
        case (.poster, .biggestDay): PosterNews(data: data)
        case (.poster, .streak): PosterDedication(data: data)
        case (.poster, .skipped): PosterWanted(data: data)
        case (.poster, .minutes): PosterCoffee(data: data)
        case (.arcade, .topSongs): ArcadeScores(data: data, open: songReceipt)
        case (.arcade, .topArtist): ArcadeBoss(data: data, open: artistReceipt)
        case (.arcade, .minutes): ArcadeDots(data: data)
        case (.arcade, .genres): ArcadeBlocks(data: data, playing: playingGenre, play: playGenre)
        case (.arcade, .summary): ArcadeOver(data: data, share: share)
        case (.collage, .topArtist): CollageTicket(data: data, open: artistReceipt)
        case (.collage, .topSongs): CollagePolaroids(data: data, open: songReceipt)
        case (.collage, .soundStatus): CollageRansom(data: data)
        case (.collage, .minutes): CollageReceipt(data: data)
        default: EmptyView()
        }
    }
}

// MARK: - Shared pieces

/// A full-screen slide that lines up exactly with the background. `top` is where content can start
/// (below the progress bars and buttons); `bottom` is the home indicator's space.
struct Bleed<Content: View>: View {
    let content: (CGSize, CGFloat, CGFloat) -> Content
    init(@ViewBuilder _ content: @escaping (CGSize, CGFloat, CGFloat) -> Content) { self.content = content }

    var body: some View {
        GeometryReader { g in
            content(g.size, g.safeAreaInsets.top + 74, max(g.safeAreaInsets.bottom, 12))
        }
        .ignoresSafeArea()
    }
}

/// Song artwork for a top song.
func wArt(_ s: StatsStore.SongStat, _ size: CGFloat) -> Artwork {
    Artwork(url: s.artworkURL, local: Paths.songArtwork(s.songID), size: size, seed: s.songID)
}

/// Black or white, whichever reads better on this color.
func wOn(_ c: Color) -> Color { RGBA(c).luminance > 0.55 ? Color(hex: "#111111") : .white }

/// How much you listened, in the unit that reads best: hours for a lot, minutes for a little.
struct WAmount {
    let value: Int
    let unit: String
    init(_ seconds: Double) {
        if seconds >= 3 * 3600 { value = Int((seconds / 3600).rounded()); unit = "hours" } else { value = Int(seconds / 60); unit = "minutes" }
    }
}

/// A little stepped blink, like an old screen.
struct Blink: ViewModifier {
    var period = 1.0
    func body(content: Content) -> some View {
        TimelineView(.periodic(from: .now, by: period / 2)) { ctx in
            let on = Int(ctx.date.timeIntervalSinceReferenceDate / (period / 2)) % 2 == 0
            content.opacity(on ? 1 : 0)
        }
    }
}

/// A gentle bob up and down.
struct Bob: ViewModifier {
    var amount: CGFloat = 8
    var duration = 2.4
    @State private var up = false
    func body(content: Content) -> some View {
        content.offset(y: up ? -amount : amount)
            .onAppear { withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) { up = true } }
    }
}

/// Lines of words that wrap onto more lines.
struct WFlow: Layout {
    var spacing: CGFloat = 6
    var lineSpacing: CGFloat = 6
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 340
        var x: CGFloat = 0, y: CGFloat = 0, rowH: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x + s.width > width && x > 0 { x = 0; y += rowH + lineSpacing; rowH = 0 }
            x += s.width + spacing
            rowH = max(rowH, s.height)
        }
        return CGSize(width: width, height: y + rowH)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowH: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x + s.width > bounds.maxX && x > bounds.minX { x = bounds.minX; y += rowH + lineSpacing; rowH = 0 }
            v.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(s))
            x += s.width + spacing
            rowH = max(rowH, s.height)
        }
    }
}

/// A smooth curve through points (Catmull-Rom).
func wSmooth(_ pts: [CGPoint]) -> Path {
    Path { p in
        guard let first = pts.first else { return }
        p.move(to: first)
        guard pts.count > 1 else { return }
        for i in 0..<(pts.count - 1) {
            let p0 = pts[max(0, i - 1)], p1 = pts[i], p2 = pts[i + 1], p3 = pts[min(pts.count - 1, i + 2)]
            let c1 = CGPoint(x: p1.x + (p2.x - p0.x) / 6, y: p1.y + (p2.y - p0.y) / 6)
            let c2 = CGPoint(x: p2.x - (p3.x - p1.x) / 6, y: p2.y - (p3.y - p1.y) / 6)
            p.addCurve(to: p2, control1: c1, control2: c2)
        }
    }
}

// MARK: - Terrain

/// Your listening time as the summit of a mountain, with the map's contour lines around it.
private struct TerrainSummit: View {
    let data: WrappedData
    @State private var shown = 0
    @Environment(\.wrapped) private var w

    var body: some View {
        let amount = WAmount(data.total)
        Bleed { size, top, bottom in
            let peak = CGPoint(x: size.width * 0.5, y: size.height * 0.3)
            ZStack(alignment: .topLeading) {
                // Summit marker.
                VStack(spacing: 4) {
                    Text("SUMMIT · \(amount.value) \(amount.unit == "hours" ? "H" : "MIN")")
                        .font(WrappedFonts.font(.interTight, size: 11, weight: 800)).tracking(1.5)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(w.palette.ink, in: Capsule())
                        .foregroundStyle(w.palette.bg)
                    Image(systemName: "triangle.fill").font(.system(size: 14)).foregroundStyle(w.palette.a)
                }
                .position(x: peak.x, y: peak.y - 18)
                .appear(0.5)
                Compass().stroke(w.palette.ink.opacity(0.7), lineWidth: 1.2)
                    .frame(width: 54, height: 54)
                    .overlay(alignment: .top) { Text("N").font(WrappedFonts.font(.interTight, size: 10, weight: 800)).offset(y: -14) }
                    .position(x: size.width - 50, y: top + 34)
                    .appear(0.3)
                VStack(alignment: .leading, spacing: 10) {
                    Kicker(text: "You listened for").appear(0.1)
                    Text("\(shown)")
                        .wDisplay(96).monospacedDigit()
                        .contentTransition(.numericText(value: Double(shown)))
                        .lineLimit(1).minimumScaleFactor(0.4)
                    Big(text: amount.unit, size: 36).appear(0.2)
                    Text("\(Int(data.total / 60).formatted()) minutes over \(Fmt.plural(data.daysListened, "day")), across \(Fmt.plural(data.songCount, "song")).")
                        .wFont(.title3).fixedSize(horizontal: false, vertical: true).appear(1.2)
                    ScaleBar(label: "\(amount.value) \(amount.unit)").appear(1.4)
                }
                .padding(.horizontal, 26)
                .frame(width: size.width, height: size.height - bottom - 30, alignment: .bottomLeading)
            }
            .frame(width: size.width, height: size.height)
        }
        .onAppear { withAnimation(.easeOut(duration: 1.6).delay(0.3)) { shown = amount.value } }
    }

    private struct Compass: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.addEllipse(in: r.insetBy(dx: 8, dy: 8))
            p.move(to: CGPoint(x: r.midX, y: r.minY)); p.addLine(to: CGPoint(x: r.midX + 5, y: r.midY)); p.addLine(to: CGPoint(x: r.midX, y: r.maxY))
            p.addLine(to: CGPoint(x: r.midX - 5, y: r.midY)); p.closeSubpath()
            p.move(to: CGPoint(x: r.minX, y: r.midY)); p.addLine(to: CGPoint(x: r.maxX, y: r.midY))
            return p
        }
    }

    private struct ScaleBar: View {
        let label: String
        @Environment(\.wrapped) private var w
        var body: some View {
            HStack(spacing: 8) {
                HStack(spacing: 0) {
                    Rectangle().fill(w.palette.ink).frame(width: 30, height: 5)
                    Rectangle().fill(w.palette.ink.opacity(0.25)).frame(width: 30, height: 5)
                    Rectangle().fill(w.palette.ink).frame(width: 30, height: 5)
                }
                .overlay(Rectangle().stroke(w.palette.ink, lineWidth: 1))
                Text("0 – \(label)").font(WrappedFonts.font(.interTight, size: 11, weight: 700)).opacity(0.8)
            }
            .padding(.top, 4)
        }
    }
}

/// Your biggest day, marked with a crosshair on the map.
private struct TerrainTarget: View {
    let data: WrappedData
    @State private var turn = false
    @Environment(\.wrapped) private var w

    var body: some View {
        Bleed { size, top, bottom in
            let spot = CGPoint(x: size.width * 0.62, y: size.height * 0.3)
            ZStack(alignment: .topLeading) {
                ZStack {
                    Circle().stroke(w.palette.ink, style: StrokeStyle(lineWidth: 1.4, dash: [6, 5]))
                        .frame(width: 128, height: 128)
                        .rotationEffect(.degrees(turn ? 360 : 0))
                    Circle().stroke(w.palette.ink, lineWidth: 1.6).frame(width: 70, height: 70)
                    Circle().fill(w.palette.a).frame(width: 12, height: 12)
                    Crosshair().stroke(w.palette.ink, lineWidth: 1.4).frame(width: 190, height: 190)
                }
                .position(spot)
                .appear(0.3)
                if let b = data.biggest {
                    Text("\(Fmt.day(b.day, wide: false).uppercased()) · \(Fmt.listening(b.seconds).uppercased())")
                        .font(WrappedFonts.font(.interTight, size: 11, weight: 800)).tracking(1.2)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(w.palette.ink, in: Capsule())
                        .foregroundStyle(w.palette.bg)
                        .position(x: max(90, spot.x - 70), y: spot.y + 92)
                        .appear(0.6)
                }
                VStack(alignment: .leading, spacing: 12) {
                    Kicker(text: "Your biggest day").appear(0.1)
                    if let b = data.biggest {
                        Big(text: Fmt.day(b.day, weekday: true), size: 40).appear(0.25)
                        Text("\(Int(b.seconds / 60)) minutes of music in one day.").wFont(.title3).appear(0.45)
                        if let s = b.topSong {
                            HStack(spacing: 12) {
                                Artwork(url: s.artworkURL, local: Paths.songArtwork(s.songID), size: 56, seed: s.songID)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("On repeat that day").wFont(.caption, weight: 700).opacity(0.7)
                                    Text(s.title).wFont(.headline).lineLimit(1)
                                    Text(s.artist.name).wFont(.subheadline).opacity(0.8).lineLimit(1)
                                }
                            }
                            .appear(0.7)
                        }
                    }
                }
                .padding(.horizontal, 26)
                .frame(width: size.width, height: size.height - bottom - 30, alignment: .bottomLeading)
            }
            .frame(width: size.width, height: size.height)
        }
        .onAppear { withAnimation(.linear(duration: 18).repeatForever(autoreverses: false)) { turn = true } }
    }

    private struct Crosshair: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            let gap: CGFloat = 40
            p.move(to: CGPoint(x: r.minX, y: r.midY)); p.addLine(to: CGPoint(x: r.midX - gap, y: r.midY))
            p.move(to: CGPoint(x: r.midX + gap, y: r.midY)); p.addLine(to: CGPoint(x: r.maxX, y: r.midY))
            p.move(to: CGPoint(x: r.midX, y: r.minY)); p.addLine(to: CGPoint(x: r.midX, y: r.midY - gap))
            p.move(to: CGPoint(x: r.midX, y: r.midY + gap)); p.addLine(to: CGPoint(x: r.midX, y: r.maxY))
            return p
        }
    }
}

/// Your top songs as waypoints on a trail up the map, with #1 at the top.
private struct TerrainTrail: View {
    let data: WrappedData
    let open: (StatsStore.SongStat) -> Void
    @State private var drawn: CGFloat = 0
    @Environment(\.wrapped) private var w

    var body: some View {
        let songs = Array(data.topSongs.prefix(5))
        Bleed { size, top, bottom in
            let y0 = top + 86, y1 = size.height - bottom - 56
            let xs: [CGFloat] = [0.38, 0.64, 0.28, 0.6, 0.22]
            let fr: [CGFloat] = [0.0, 0.25, 0.5, 0.75, 1.0]
            let pts = songs.indices.map { i in CGPoint(x: size.width * xs[i], y: y0 + (y1 - y0) * fr[i]) }
            ZStack(alignment: .topLeading) {
                wSmooth(pts.reversed())
                    .trim(from: 0, to: drawn)
                    .stroke(w.palette.ink, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, dash: [2, 7]))
                ForEach(Array(songs.enumerated()), id: \.element.id) { i, s in
                    let p = pts[i]
                    let right = p.x < size.width * 0.5
                    Button { open(s) } label: {
                        HStack(spacing: 10) {
                            if !right { label(s, i, trailing: true) }
                            Text("\(i + 1)")
                                .font(WrappedFonts.font(.interTight, size: i == 0 ? 18 : 14, weight: 900))
                                .frame(width: i == 0 ? 40 : 32, height: i == 0 ? 40 : 32)
                                .background(i == 0 ? w.palette.a : w.palette.ink, in: Circle())
                                .foregroundStyle(i == 0 ? wOn(w.palette.a) : w.palette.bg)
                                .frame(width: 40, height: 40)
                            if right { label(s, i, trailing: false) }
                        }
                        .frame(width: 210, alignment: right ? .leading : .trailing)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .position(x: right ? p.x + 85 : p.x - 85, y: p.y)
                    .appear(0.4 + Double(4 - i) * 0.25)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Kicker(text: "Your top songs").appear(0.1)
                    Text("The trail to your #1. Tap one for its receipt.").wFont(.caption, weight: 600).opacity(0.7).appear(0.2)
                }
                .padding(.horizontal, 26)
                .offset(y: top)
            }
            .frame(width: size.width, height: size.height)
        }
        .onAppear { withAnimation(.easeInOut(duration: 1.8).delay(0.3)) { drawn = 1 } }
    }

    private func label(_ s: StatsStore.SongStat, _ i: Int, trailing: Bool) -> some View {
        VStack(alignment: trailing ? .trailing : .leading, spacing: 1) {
            Text(s.title).wFont(i == 0 ? .headline : .subheadline, weight: 800).lineLimit(1)
            Text("\(s.artist.name) · \(Fmt.plural(s.plays, "play"))").wFont(.caption).opacity(0.75).lineLimit(1)
        }
        .multilineTextAlignment(trailing ? .trailing : .leading)
        .frame(maxWidth: 160, alignment: trailing ? .trailing : .leading)
    }
}

// MARK: - Shapes

/// Your listening time, stacked up out of shapes.
private struct ShapesMinutes: View {
    let data: WrappedData
    @State private var shown = 0
    @State private var spin = false
    @Environment(\.wrapped) private var w

    var body: some View {
        let amount = WAmount(data.total)
        Bleed { size, top, bottom in
            let u = min(size.width / 390, size.height / 844, 1.15)
            ZStack(alignment: .topLeading) {
                UnevenRoundedRectangle(bottomTrailingRadius: 120 * u)
                    .fill(w.palette.a).frame(width: 128 * u, height: 210 * u)
                    .offset(x: 0, y: top + 44)
                Circle().fill(w.palette.b).frame(width: 104 * u, height: 104 * u)
                    .offset(x: 140 * u, y: top + 56)
                Rectangle().fill(w.palette.c).frame(width: 100 * u, height: 100 * u)
                    .rotationEffect(.degrees(spin ? 360 : 0))
                    .offset(x: size.width - 128 * u, y: top + 60)
                Text("\(shown)")
                    .font(WrappedFonts.font(.jakarta, size: 168 * u, weight: 800))
                    .tracking(-6)
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(shown)))
                    .lineLimit(1).minimumScaleFactor(0.4)
                    .frame(width: size.width - 30, alignment: .leading)
                    .offset(x: 18, y: top + 74)
                ZStack {
                    Circle().fill(w.palette.ink)
                    VStack(spacing: 2) {
                        Text(amount.unit.uppercased()).font(WrappedFonts.font(.jakarta, size: 26 * u, weight: 800))
                        Text("of music").font(WrappedFonts.font(.jakarta, size: 14 * u, weight: 600))
                    }
                    .foregroundStyle(w.palette.bg)
                }
                .frame(width: 164 * u, height: 164 * u)
                .offset(x: size.width - 190 * u, y: top + 290 * u)
                .appear(0.6)
                Triangle().fill(w.palette.d).frame(width: 104 * u, height: 92 * u)
                    .modifier(Bob(amount: 6, duration: 1.3))
                    .offset(x: 52 * u, y: top + 330 * u)
                    .appear(0.8)
                VStack(alignment: .leading, spacing: 8) {
                    Kicker(text: "You listened for").appear(0.1)
                    Spacer()
                    Text(line).wFont(.title3, weight: 700).fixedSize(horizontal: false, vertical: true).appear(1.2)
                }
                .padding(.horizontal, 26)
                .padding(.top, top)
                .padding(.bottom, bottom + 34)
                .frame(width: size.width, height: size.height, alignment: .leading)
            }
            .frame(width: size.width, height: size.height, alignment: .topLeading)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.5).delay(0.2)) { shown = amount.value }
            withAnimation(.linear(duration: 16).repeatForever(autoreverses: false)) { spin = true }
        }
    }

    private var line: String {
        let minutes = Int(data.total / 60)
        let days = data.total / 86_400
        if days >= 1.5 { return "\(minutes.formatted()) minutes. Back to back, that's \(Int(days.rounded())) full days." }
        return "\(minutes.formatted()) minutes over \(Fmt.plural(data.daysListened, "day"))."
    }
}

struct Triangle: Shape {
    func path(in r: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: r.midX, y: r.minY)); p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
            p.addLine(to: CGPoint(x: r.minX, y: r.maxY)); p.closeSubpath()
        }
    }
}

/// Your top songs as blocks, as long as their play counts.
private struct ShapesSongs: View {
    let data: WrappedData
    let open: (StatsStore.SongStat) -> Void
    @State private var grow = false
    @Environment(\.wrapped) private var w

    var body: some View {
        let songs = Array(data.topSongs.prefix(5))
        let most = Double(max(songs.first?.plays ?? 1, 1))
        Bleed { size, top, bottom in
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Kicker(text: "Your top songs").appear(0.1)
                    Big(text: "Stacked by plays", size: 38).appear(0.2)
                    Text("Tap one for its receipt").wFont(.caption, weight: 600).opacity(0.7).appear(0.3)
                }
                .padding(.horizontal, 26)
                Spacer(minLength: 0)
                ForEach(Array(songs.enumerated()), id: \.element.id) { i, s in
                    let color = [w.palette.a, w.palette.b, w.palette.c, w.palette.d, w.palette.ink][i % 5]
                    let full = size.width - 80
                    let width = 130 + (full - 130) * CGFloat(Double(s.plays) / most)
                    Button { open(s) } label: {
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 1) {
                                Text(s.title).wFont(i == 0 ? .headline : .subheadline, weight: 800).lineLimit(1)
                                Text(s.artist.name).wFont(.caption, weight: 600).opacity(0.85).lineLimit(1)
                            }
                            .foregroundStyle(wOn(color))
                            .padding(.leading, 26).padding(.trailing, 14)
                            .frame(width: grow ? width : 40, height: i == 0 ? 66 : 54, alignment: .leading)
                            .background(color, in: blockShape(i))
                            Text("\(s.plays)").wDisplay(18).monospacedDigit()
                        }
                    }
                    .buttonStyle(.plain)
                    .animation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.25 + Double(i) * 0.1), value: grow)
                }
            }
            .padding(.top, top)
            .padding(.bottom, bottom + 30)
            .frame(width: size.width, height: size.height, alignment: .topLeading)
        }
        .onAppear { grow = true }
    }

    private func blockShape(_ i: Int) -> UnevenRoundedRectangle {
        switch i % 4 {
        case 0: UnevenRoundedRectangle(bottomTrailingRadius: 33, topTrailingRadius: 33)
        case 1: UnevenRoundedRectangle()
        case 2: UnevenRoundedRectangle(topTrailingRadius: 30)
        default: UnevenRoundedRectangle(bottomTrailingRadius: 27, topTrailingRadius: 27)
        }
    }
}

/// Your top artist on the Stripes look: the name cut into colored bands, and the numbers on bars.
private struct ShapesArtist: View {
    let data: WrappedData
    let open: (StatsStore.ArtistStat) -> Void
    @State private var slide = false
    @Environment(\.wrapped) private var w

    var body: some View {
        Bleed { size, top, bottom in
            if let a = data.topArtists.first {
                let bars: [(String, Color)] = [
                    (Fmt.listening(a.seconds).uppercased(), w.palette.a),
                    ("\(max(1, Int(a.seconds / max(data.total, 1) * 100)))% OF EVERYTHING", w.palette.b),
                    (Fmt.plural(a.plays, "PLAY", "PLAYS"), w.palette.c)
                ]
                VStack(alignment: .leading, spacing: 10) {
                    Spacer()
                    Kicker(text: "Your top artist").padding(.horizontal, 26).appear(0.1)
                    Text(a.artist.name)
                        .font(WrappedFonts.font(.jakarta, size: 76, weight: 800))
                        .tracking(-2)
                        .lineLimit(2).minimumScaleFactor(0.4)
                        .foregroundStyle(LinearGradient(stops: bandStops, startPoint: .top, endPoint: .bottom))
                        .padding(.horizontal, 22)
                        .appear(0.2)
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(bars.enumerated()), id: \.offset) { i, b in
                            Text(b.0)
                                .font(WrappedFonts.font(.jakarta, size: 22, weight: 800))
                                .lineLimit(1).minimumScaleFactor(0.6)
                                .foregroundStyle(wOn(b.1))
                                .padding(.horizontal, 26).padding(.vertical, 10)
                                .background(b.1)
                                .offset(x: slide ? 0 : -size.width)
                                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.5 + Double(i) * 0.12), value: slide)
                        }
                    }
                    .padding(.top, 6)
                    HStack {
                        Text("Nobody else came close.").wFont(.body).opacity(0.85)
                        Spacer()
                        ReceiptButton { open(a) }
                    }
                    .padding(.horizontal, 26)
                    .padding(.top, 8)
                    .appear(1.0)
                }
                .padding(.bottom, bottom + 30)
                .frame(width: size.width, height: size.height, alignment: .bottomLeading)
            }
        }
        .onAppear { slide = true }
    }

    /// Ink with thin colored bands running through it.
    private var bandStops: [Gradient.Stop] {
        let ink = w.palette.ink
        let cols = [w.palette.a, w.palette.b, w.palette.c]
        var stops: [Gradient.Stop] = []
        var y = 0.0
        for i in 0..<3 {
            stops.append(.init(color: ink, location: y))
            stops.append(.init(color: ink, location: y + 0.24))
            stops.append(.init(color: cols[i], location: y + 0.24))
            stops.append(.init(color: cols[i], location: y + 0.31))
            y += 0.31
        }
        stops.append(.init(color: ink, location: y))
        stops.append(.init(color: ink, location: 1))
        return stops
    }
}

/// Your genres as vertical stripes, as wide as their share. Tap one to hear it.
private struct ShapesGenres: View {
    let data: WrappedData
    let playing: String?
    let play: (String) -> Void
    @State private var grow = false
    @Environment(\.wrapped) private var w

    var body: some View {
        Bleed { size, top, bottom in
            let genres = Array(data.genres.prefix(5))
            let total = max(genres.reduce(0) { $0 + $1.share }, 0.01)
            let minW: CGFloat = 46
            let spare = max(0, size.width - minW * CGFloat(genres.count))
            VStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 8) {
                    Kicker(text: "Your sound").appear(0.1)
                    if let g = genres.first { Big(text: g.name, size: 42).appear(0.2) }
                    Text("Your year in stripes. Tap one to hear it.").wFont(.caption, weight: 600).opacity(0.7).appear(0.3)
                }
                .padding(.horizontal, 26)
                .padding(.top, top)
                HStack(spacing: 0) {
                    ForEach(Array(genres.enumerated()), id: \.offset) { i, g in
                        let color = [w.palette.a, w.palette.b, w.palette.c, w.palette.d, w.palette.ink][i % 5]
                        let width = minW + spare * CGFloat(g.share / total)
                        Button { play(g.name) } label: {
                            ZStack {
                                color
                                VStack(spacing: 6) {
                                    Text("\(Int((g.share * 100).rounded()))%").font(WrappedFonts.font(.jakarta, size: 16, weight: 800))
                                    if playing == g.name {
                                        Image(systemName: "speaker.wave.2.fill").font(.system(size: 14, weight: .bold))
                                            .symbolEffect(.variableColor.iterative)
                                    }
                                    Spacer()
                                    Text(g.name)
                                        .font(WrappedFonts.font(.jakarta, size: width > 90 ? 26 : 18, weight: 800))
                                        .lineLimit(1).minimumScaleFactor(0.5)
                                        .frame(width: 280, alignment: .leading)
                                        .rotationEffect(.degrees(-90))
                                        .frame(width: 30, height: 280)
                                }
                                .padding(.vertical, 16)
                                .foregroundStyle(wOn(color))
                            }
                            .frame(width: width)
                            .brightness(playing == g.name ? 0.06 : 0)
                        }
                        .buttonStyle(.plain)
                        .scaleEffect(x: 1, y: grow ? 1 : 0.02, anchor: .bottom)
                        .animation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.3 + Double(i) * 0.08), value: grow)
                    }
                }
                .frame(maxHeight: .infinity)
            }
            .frame(width: size.width, height: size.height, alignment: .top)
        }
        .onAppear { grow = true }
    }
}

/// Your sound status inside a big circle, with the reasons underneath.
private struct ShapesStatus: View {
    let data: WrappedData
    @Environment(\.wrapped) private var w

    var body: some View {
        Bleed { size, top, bottom in
            if let st = data.soundStatus {
                let d = min(size.width - 56, size.height * 0.4, 330)
                ZStack(alignment: .topLeading) {
                    Circle().fill(w.palette.b).frame(width: 150, height: 150).offset(x: -60, y: top - 40)
                    Rectangle().fill(w.palette.c).frame(width: 96, height: 96).rotationEffect(.degrees(14))
                        .offset(x: size.width - 70, y: top + 10)
                    VStack(spacing: 16) {
                        ZStack {
                            Circle().fill(w.palette.a)
                            VStack(spacing: 8) {
                                Text("YOUR SOUND STATUS").font(WrappedFonts.font(.jakarta, size: 12, weight: 800)).tracking(2)
                                Text(st.kind.rawValue.uppercased())
                                    .font(WrappedFonts.font(.jakarta, size: 40, weight: 800))
                                    .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.5)
                                Text(st.blurb).font(WrappedFonts.font(.jakarta, size: 14, weight: 600))
                                    .multilineTextAlignment(.center).frame(maxWidth: d * 0.7)
                            }
                            .padding(24)
                            .foregroundStyle(wOn(w.palette.a))
                        }
                        .frame(width: d, height: d)
                        .appear(0.15)
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(Array(st.reasons.enumerated()), id: \.offset) { i, r in
                                HStack(alignment: .center, spacing: 14) {
                                    reasonShape(i).frame(width: 22, height: 22)
                                    Text(r.0).wDisplay(22).lineLimit(1).minimumScaleFactor(0.5).frame(width: 84, alignment: .leading)
                                    Text(r.1).wFont(.subheadline).fixedSize(horizontal: false, vertical: true)
                                }
                                .appear(0.6 + Double(i) * 0.15)
                            }
                        }
                        .padding(.horizontal, 26)
                    }
                    .frame(width: size.width)
                    .padding(.top, top + 6)
                }
                .frame(width: size.width, height: size.height, alignment: .topLeading)
            }
        }
    }

    @ViewBuilder
    private func reasonShape(_ i: Int) -> some View {
        switch i % 3 {
        case 0: Circle().fill(w.palette.b)
        case 1: Rectangle().fill(w.palette.c)
        default: Triangle().fill(w.palette.d)
        }
    }
}

// MARK: - Vinyl

/// The record at the top of every Vinyl slide: spinning, with the slide's words round the label and the song
/// (or artist) on it. Big on story slides, tucked into the corner on busy ones.
struct VinylDeck: View {
    enum Size { case full, compact }
    struct Art: Hashable {
        var url: URL?
        var local: URL?
        var seed: Int
    }

    /// Slides with room for the big record.
    static let full: Set<WrappedSlide> = [.intro, .introTrack, .whereItBegan, .minutes, .biggestDay, .topArtist, .obsessed,
                                          .rideOrDie, .comeback, .skipped, .timeMachine, .soundStatus, .guessTime, .compare]
    static var diameter: CGFloat {
        let s = UIScreen.main.bounds.size
        return min(s.width * 0.7, s.height * 0.33)
    }
    static var contentTop: CGFloat { 66 + diameter + 16 }

    let size: Size
    let ring: String
    let art: Art?
    let label: Color
    @State private var armDown = false

    var body: some View {
        GeometryReader { g in
            let w = g.size.width
            let d: CGFloat = size == .full ? Self.diameter : 150
            let c = size == .full ? CGPoint(x: w / 2, y: 66 + d / 2) : CGPoint(x: w - 30, y: 96)
            ZStack(alignment: .topLeading) {
                SpinningRecord(diameter: d, label: label, ring: ring, art: art)
                    .position(c)
                Tonearm(diameter: d)
                    .frame(width: d * 0.55, height: d * 0.95)
                    .rotationEffect(.degrees(armDown ? 0 : -26), anchor: UnitPoint(x: (d * 0.55 - 18) / (d * 0.55), y: 18 / (d * 0.95)))
                    .position(x: c.x + d * 0.48 - (d * 0.55 - 18) + d * 0.275, y: c.y - d * 0.46 - 18 + d * 0.475)
                    .opacity(size == .full ? 1 : 0)
            }
        }
        .allowsHitTesting(false)
        .task(id: ring) {
            withAnimation(.easeOut(duration: 0.2)) { armDown = false }
            try? await Task.sleep(for: .milliseconds(350))
            withAnimation(.spring(response: 0.9, dampingFraction: 0.8)) { armDown = true }
        }
    }
}

/// The disc itself, drawn like the vinyl player style: grooves, a sheen, the label and words round it.
private struct SpinningRecord: View {
    let diameter: CGFloat
    let label: Color
    let ring: String
    let art: VinylDeck.Art?
    @State private var spin = false

    var body: some View {
        let labelD = diameter * 0.5
        ZStack {
            Canvas { gc, size in
                let r = size.width / 2
                let c = CGPoint(x: r, y: r)
                gc.fill(Path(ellipseIn: CGRect(origin: .zero, size: size)), with: .color(Color(white: 0.07)))
                var grooves = Path()
                var gr = r - 6
                while gr > r * 0.52 {
                    grooves.addEllipse(in: CGRect(x: c.x - gr, y: c.y - gr, width: gr * 2, height: gr * 2))
                    gr -= 3.2
                }
                gc.stroke(grooves, with: .color(.white.opacity(0.05)), lineWidth: 1)
                var wedges = Path()
                for k in 0..<2 {
                    wedges.move(to: c)
                    wedges.addArc(center: c, radius: r, startAngle: .radians(Double(k) * .pi + 0.3), endAngle: .radians(Double(k) * .pi + 0.85), clockwise: false)
                    wedges.closeSubpath()
                }
                gc.fill(wedges, with: .color(.white.opacity(0.06)))
                let lr = r * 0.5
                gc.fill(Path(ellipseIn: CGRect(x: c.x - lr, y: c.y - lr, width: lr * 2, height: lr * 2)), with: .color(label))
                // The words, evenly spaced all the way round.
                let words = Array(Self.ringText(ring))
                let fontSize = max(7, lr * 0.15)
                var glyphs: [Character: GraphicsContext.ResolvedText] = [:]
                for ch in Set(words) {
                    glyphs[ch] = gc.resolve(Text(String(ch)).font(WrappedFonts.font(.spaceMonoBold, size: fontSize)).foregroundStyle(wOn(label).opacity(0.8)))
                }
                var ringGC = gc
                ringGC.translateBy(x: c.x, y: c.y)
                for (i, ch) in words.enumerated() {
                    guard let glyph = glyphs[ch] else { continue }
                    var g = ringGC
                    g.rotate(by: .radians(Double(i) / Double(words.count) * 2 * .pi))
                    g.draw(glyph, at: CGPoint(x: 0, y: -lr * 0.8))
                }
            }
            if let art {
                Artwork(url: art.url, local: art.local, size: labelD * 0.58, seed: art.seed)
                    .clipShape(Circle())
                    .id(art)
                    .transition(.opacity)
            }
            Circle().fill(Color(white: 0.05)).frame(width: 9, height: 9)
        }
        .frame(width: diameter, height: diameter)
        .rotationEffect(.degrees(spin ? 360 : 0))
        .animation(.linear(duration: 3.6).repeatForever(autoreverses: false), value: spin)
        .shadow(color: .black.opacity(0.6), radius: 24, y: 14)
        .animation(.easeInOut(duration: 0.4), value: art)
        .onAppear { spin = true }
    }

    /// The words repeated to go round the label once, with a dot between each.
    static func ringText(_ s: String) -> String {
        let unit = s.isEmpty ? "TUNES WRAPPED · " : "\(s) · "
        let target = 44
        guard unit.count < target else { return String(unit.prefix(52)) }
        let times = max(1, target / unit.count)
        return String(repeating: unit, count: times)
    }
}

/// The tone arm: a pivot in the top right and the needle resting on the record.
private struct Tonearm: View {
    let diameter: CGFloat
    var body: some View {
        Canvas { gc, size in
            let d = diameter
            let pivot = CGPoint(x: size.width - 18, y: 18)
            let needle = CGPoint(x: pivot.x - d * 0.21, y: pivot.y + d * 0.61)
            let elbow = CGPoint(x: pivot.x - d * 0.03, y: pivot.y + d * 0.42)
            var arm = Path()
            arm.move(to: pivot); arm.addLine(to: elbow); arm.addLine(to: needle)
            gc.stroke(arm, with: .color(Color(white: 0.55)), style: StrokeStyle(lineWidth: max(3, d * 0.02), lineCap: .round, lineJoin: .round))
            gc.stroke(arm, with: .color(Color(white: 0.85)), style: StrokeStyle(lineWidth: max(1, d * 0.007), lineCap: .round, lineJoin: .round))
            var head = gc
            head.translateBy(x: needle.x, y: needle.y)
            head.rotate(by: .degrees(28))
            head.fill(Path(roundedRect: CGRect(x: -d * 0.035, y: -d * 0.022, width: d * 0.07, height: d * 0.045), cornerRadius: 2), with: .color(Color(white: 0.88)))
            let base = d * 0.06
            gc.fill(Path(ellipseIn: CGRect(x: pivot.x - base, y: pivot.y - base, width: base * 2, height: base * 2)), with: .color(Color(white: 0.22)))
            gc.stroke(Path(ellipseIn: CGRect(x: pivot.x - base, y: pivot.y - base, width: base * 2, height: base * 2)), with: .color(Color(white: 0.5)), lineWidth: 1)
            gc.fill(Path(ellipseIn: CGRect(x: pivot.x - 4, y: pivot.y - 4, width: 8, height: 8)), with: .color(Color(white: 0.75)))
        }
        .shadow(color: .black.opacity(0.5), radius: 6, y: 4)
    }
}

/// Your top songs as the tracklist on the back of the sleeve.
private struct VinylSleeve: View {
    let data: WrappedData
    let open: (StatsStore.SongStat) -> Void
    private let paper = Color(hex: "#EDE6DA")
    private let ink = Color(hex: "#1C1917")

    var body: some View {
        Bleed { size, top, bottom in
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("TUNES RECORDS").font(WrappedFonts.font(.spaceMono, size: 10))
                    Spacer()
                    Text("SIDE A").font(WrappedFonts.font(.spaceMonoBold, size: 10))
                }
                Text("Your top songs").font(WrappedFonts.font(.spaceGrotesk, size: 34, weight: 700)).tracking(-1)
                VStack(spacing: 0) {
                    ForEach(Array(data.topSongs.prefix(5).enumerated()), id: \.element.id) { i, s in
                        Button { open(s) } label: {
                            HStack(spacing: 10) {
                                Text("A\(i + 1)").font(WrappedFonts.font(.spaceMonoBold, size: 13)).frame(width: 28, alignment: .leading)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(s.title).font(WrappedFonts.font(.spaceGrotesk, size: 16, weight: 700)).lineLimit(1)
                                    Text(s.artist.name).font(WrappedFonts.font(.spaceGrotesk, size: 13, weight: 400)).opacity(0.65).lineLimit(1)
                                }
                                Spacer(minLength: 8)
                                Text("\(s.plays)×").font(WrappedFonts.font(.spaceMono, size: 13))
                            }
                            .padding(.vertical, 9)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .overlay(alignment: .bottom) { Rectangle().fill(ink.opacity(0.15)).frame(height: 1) }
                    }
                }
                HStack(alignment: .bottom) {
                    Text("RECORDED \(data.periodName.uppercased())\nTAP A TRACK FOR ITS RECEIPT")
                        .font(WrappedFonts.font(.spaceMono, size: 9)).lineSpacing(3).opacity(0.7)
                    Spacer()
                    HStack(spacing: 1.5) {
                        ForEach(0..<28, id: \.self) { i in Rectangle().frame(width: CGFloat(1 + (i * 7) % 3), height: 30) }
                    }
                }
                .padding(.top, 6)
            }
            .foregroundStyle(ink)
            .padding(22)
            .background(paper, in: RoundedRectangle(cornerRadius: 4))
            .shadow(color: .black.opacity(0.6), radius: 26, y: 16)
            .rotationEffect(.degrees(-2.5))
            .padding(.horizontal, 22)
            .appear(0.15)
            .padding(.top, top + 120)
            .frame(width: size.width, height: size.height, alignment: .top)
        }
    }
}

// MARK: - Riso

/// Your top songs cut out and pasted into a zine, each strip printed in halftone.
private struct RisoZine: View {
    let data: WrappedData
    let open: (StatsStore.SongStat) -> Void
    @Environment(\.wrapped) private var w

    var body: some View {
        Bleed { size, top, bottom in
            VStack(alignment: .leading, spacing: 16) {
                Text("TUNES ZINE · \(data.periodName.uppercased())").font(WrappedFonts.font(.dmMono, size: 12)).tracking(1.4).appear(0.1)
                Big(text: "Your top 5", size: 52).appear(0.2)
                ForEach(Array(data.topSongs.prefix(5).enumerated()), id: \.element.id) { i, s in
                    let ink = i % 2 == 0 ? w.palette.a : w.palette.b
                    Button { open(s) } label: {
                        HStack(spacing: 12) {
                            Text("\(i + 1)").font(WrappedFonts.font(.bricolage, size: 36, weight: 800)).foregroundStyle(ink).frame(width: 34)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(s.title).font(WrappedFonts.font(.bricolage, size: 18, weight: 800)).lineLimit(1)
                                Text("\(s.artist.name) · \(s.plays)×").font(WrappedFonts.font(.dmMono, size: 12)).lineLimit(1)
                            }
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(w.palette.bg)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .frame(width: size.width - 90)
                        .background { Halftone(color: ink).background(w.palette.bg) }
                        .overlay(Rectangle().stroke(w.palette.ink, lineWidth: 1.5))
                        .foregroundStyle(w.palette.ink)
                    }
                    .buttonStyle(.plain)
                    .rotationEffect(.degrees([-2, 1.5, -1, 2, -1.5][i]))
                    .offset(x: [0, 26, 8, 34, 14][i])
                    .appear(0.3 + Double(i) * 0.1)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, top + 10)
            .frame(width: size.width, height: size.height, alignment: .topLeading)
        }
    }

    /// A flat halftone fill, printed once (no animation).
    private struct Halftone: View {
        let color: Color
        var body: some View {
            Canvas { gc, size in
                var dots = Path()
                var y: CGFloat = 3
                var row = 0
                while y < size.height {
                    var x: CGFloat = row % 2 == 0 ? 3 : 6.5
                    while x < size.width {
                        dots.addEllipse(in: CGRect(x: x - 1.9, y: y - 1.9, width: 3.8, height: 3.8))
                        x += 7
                    }
                    y += 6
                    row += 1
                }
                gc.fill(dots, with: .color(color))
            }
            .blendMode(.multiply)
        }
    }
}

// MARK: - Arcade

/// Scanlines and a dark edge over the whole screen, like an old arcade monitor. Drawn once.
struct ArcadeScreen: View {
    var body: some View {
        Canvas { gc, size in
            var lines = Path()
            var y: CGFloat = 0
            while y < size.height {
                lines.addRect(CGRect(x: 0, y: y, width: size.width, height: 1))
                y += 3
            }
            gc.fill(lines, with: .color(.black.opacity(0.2)))
            gc.fill(Path(CGRect(origin: .zero, size: size)),
                    with: .radialGradient(Gradient(colors: [.clear, .black.opacity(0.55)]), center: CGPoint(x: size.width / 2, y: size.height / 2),
                                          startRadius: size.width * 0.5, endRadius: size.height * 0.78))
        }
    }
}

/// Arcade text: Press Start at sizes that keep its pixels sharp.
private func px(_ size: CGFloat) -> Font { WrappedFonts.font(.pressStart, size: size) }
private func vt(_ size: CGFloat) -> Font { WrappedFonts.font(.vt323, size: size) }

/// A sprite from rows of characters: "X" is the main color, "o" the second, "." is empty.
struct Sprite: View {
    let rows: [String]
    let pixel: CGFloat
    let main: Color
    var second: Color = .white
    var body: some View {
        Canvas { gc, _ in
            var a = Path(), b = Path()
            for (y, row) in rows.enumerated() {
                for (x, ch) in row.enumerated() {
                    let r = CGRect(x: CGFloat(x) * pixel, y: CGFloat(y) * pixel, width: pixel, height: pixel)
                    if ch == "X" { a.addRect(r) } else if ch == "o" { b.addRect(r) }
                }
            }
            gc.fill(a, with: .color(main))
            gc.fill(b, with: .color(second))
        }
        .frame(width: CGFloat(rows.first?.count ?? 0) * pixel, height: CGFloat(rows.count) * pixel)
    }
}

/// Your top songs as an arcade high score table.
private struct ArcadeScores: View {
    let data: WrappedData
    let open: (StatsStore.SongStat) -> Void
    @Environment(\.wrapped) private var w

    var body: some View {
        let songs = Array(data.topSongs.prefix(5))
        let colors = [w.palette.b, w.palette.a, w.palette.c, w.palette.ink, w.palette.a]
        Bleed { size, top, bottom in
            VStack(spacing: 0) {
                Text("HIGH SCORES").font(px(24)).foregroundStyle(w.palette.b)
                    .shadow(color: w.palette.c, radius: 0, x: 3, y: 3)
                    .padding(.top, top + 24)
                Text("YOUR TOP SONGS").font(px(8)).foregroundStyle(w.palette.a).padding(.top, 14)
                HStack {
                    Text("RANK"); Spacer(); Text("SCORE")
                }
                .font(px(8)).foregroundStyle(w.palette.ink.opacity(0.6))
                .padding(.top, 30).padding(.bottom, 10)
                VStack(spacing: 14) {
                    ForEach(Array(songs.enumerated()), id: \.element.id) { i, s in
                        Button { open(s) } label: {
                            HStack(spacing: 10) {
                                Text(["1ST", "2ND", "3RD", "4TH", "5TH"][i]).font(px(16)).frame(width: 54, alignment: .leading)
                                Text(Self.initials(s.artist.name)).font(px(16)).frame(width: 52, alignment: .leading)
                                Text(s.title.uppercased()).font(vt(26)).lineLimit(1).frame(maxWidth: .infinity, alignment: .leading)
                                Text(String(format: "%05d", min(s.plays, 99_999))).font(px(16)).monospacedDigit()
                            }
                            .foregroundStyle(colors[i])
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .appear(0.2 + Double(i) * 0.15)
                    }
                }
                Text("\(songs.reduce(0) { $0 + $1.plays }) PLAYS ON THE TOP 5").font(px(8)).foregroundStyle(w.palette.ink)
                    .padding(.top, 34)
                Text("TAP A SCORE FOR ITS RECEIPT").font(px(8)).foregroundStyle(w.palette.ink.opacity(0.55)).padding(.top, 12)
                Spacer()
                Text("INSERT COIN TO CONTINUE").font(px(8)).foregroundStyle(w.palette.c).modifier(Blink())
                    .padding(.bottom, bottom + 40)
            }
            .padding(.horizontal, 20)
            .frame(width: size.width, height: size.height)
        }
    }

    static func initials(_ name: String) -> String {
        let letters = name.uppercased().filter { $0.isLetter || $0.isNumber }
        return String((letters + "???").prefix(3))
    }
}
