import SwiftUI

// MARK: - Palettes

/// One color variation of a Wrapped theme: the background, up to four accents and the text color.
struct WPalette: Equatable {
    var bg: Color
    var a: Color
    var b: Color
    var c: Color
    var d: Color
    var ink: Color
    /// Extra colors some themes use (Stripes' bands, Lava's blobs).
    var extra: [Color] = []

    init(_ bg: String, _ a: String, _ b: String? = nil, _ c: String? = nil, _ d: String? = nil, ink: String, extra: [String] = []) {
        self.bg = Color(hex: bg)
        self.a = Color(hex: a)
        self.b = Color(hex: b ?? a)
        self.c = Color(hex: c ?? b ?? a)
        self.d = Color(hex: d ?? c ?? b ?? a)
        self.ink = Color(hex: ink)
        self.extra = extra.map { Color(hex: $0) }
    }
}

/// Slides that keep their own colors in every theme.
enum WMood {
    case romantic, violet, gold, night
}

// MARK: - Typography

struct WType {
    var display: WFamily
    var displayWeight: CGFloat = 800
    var displayScale: CGFloat = 1
    var uppercase = false
    var tracking: CGFloat = -0.5
    var kicker: WFamily
    var kickerWeight: CGFloat = 700
    var kickerSize: CGFloat = 14
    var body: WFamily
    var bodyWeight: CGFloat = 500
    var bodyScale: CGFloat = 1
    /// A handwritten accent font for little notes (Collage).
    var note: WFamily? = nil
}

// MARK: - Themes

enum WrappedStyle: String, CaseIterable, Identifiable {
    case classic, terrain, aurora, shapes, vinyl, riso, drive, lava, poster, arcade, collage

    var id: String { rawValue }

    var title: String {
        switch self {
        case .classic: "Classic"
        case .terrain: "Terrain"
        case .aurora: "Aurora"
        case .shapes: "Shapes"
        case .vinyl: "Vinyl"
        case .riso: "Riso"
        case .drive: "Night Drive"
        case .lava: "Lava"
        case .poster: "Poster"
        case .arcade: "Arcade"
        case .collage: "Collage"
        }
    }

    var blurb: String {
        switch self {
        case .classic: "Soft color, slowly drifting"
        case .terrain: "Contour maps that shift with the beat"
        case .aurora: "Northern lights over a still lake"
        case .shapes: "Bold shapes and stripes"
        case .vinyl: "Your year on a spinning record"
        case .riso: "A two-color printed zine"
        case .drive: "Neon roads and vaporwave sunsets"
        case .lava: "Warm blobs that melt together"
        case .poster: "A different poster on every slide"
        case .arcade: "Old-school games and high scores"
        case .collage: "Tickets, polaroids and tape"
        }
    }

    /// Where slide text starts, so it sits below the artwork in themes that draw something big at the top.
    var contentTop: CGFloat {
        switch self {
        case .shapes: 280
        case .collage: 270
        default: 70
        }
    }

    /// Room kept free at the bottom (Arcade's equalizer, Poster's ticker, Night Drive's road).
    var contentBottom: CGFloat {
        switch self {
        case .arcade: 170
        case .poster: 76
        case .drive: 236
        default: 40
        }
    }

    /// How many frames a second the background needs. The slow, heavy ones run at 30.
    var fps: Double {
        switch self {
        case .lava, .riso: 30
        default: 60
        }
    }

    var type: WType {
        switch self {
        case .terrain: WType(display: .interTight, displayWeight: 900, kicker: .interTight, body: .interTight)
        case .classic: WType(display: .systemRounded, displayWeight: 900, tracking: 0, kicker: .system, kickerWeight: 800, body: .system, bodyWeight: 600)
        case .aurora: WType(display: .outfit, displayWeight: 800, kicker: .outfit, kickerWeight: 600, body: .outfit, bodyWeight: 400)
        case .shapes: WType(display: .jakarta, displayWeight: 800, kicker: .jakarta, body: .jakarta)
        case .vinyl: WType(display: .spaceGrotesk, displayWeight: 700, tracking: -1.5, kicker: .spaceMonoBold, kickerSize: 12, body: .spaceGrotesk, bodyWeight: 400)
        case .riso: WType(display: .bricolage, displayWeight: 800, displayScale: 1.06, tracking: -1.5, kicker: .dmMono, kickerWeight: 400, kickerSize: 12, body: .dmMono, bodyWeight: 400, bodyScale: 0.92)
        case .drive: WType(display: .orbitron, displayWeight: 900, displayScale: 0.78, uppercase: true, tracking: 1, kicker: .orbitron, kickerWeight: 500, kickerSize: 11, body: .sora, bodyWeight: 400)
        case .lava: WType(display: .fraunces, displayWeight: 800, displayScale: 1.02, tracking: -0.5, kicker: .manrope, kickerWeight: 700, kickerSize: 12, body: .manrope, bodyWeight: 500)
        case .poster: WType(display: .anton, displayWeight: 400, displayScale: 1.1, uppercase: true, tracking: 0, kicker: .spaceMono, kickerWeight: 400, kickerSize: 11, body: .spaceMono, bodyWeight: 400, bodyScale: 0.88)
        case .arcade: WType(display: .pressStart, displayWeight: 400, displayScale: 0.5, uppercase: true, tracking: 0, kicker: .pressStart, kickerWeight: 400, kickerSize: 9, body: .vt323, bodyWeight: 400, bodyScale: 1.35)
        case .collage: WType(display: .fraunces, displayWeight: 800, tracking: -0.8, kicker: .courierPrime, kickerWeight: 400, kickerSize: 12, body: .courierPrime, bodyWeight: 400, bodyScale: 0.95, note: .caveat)
        }
    }

    var variations: [WPalette] {
        switch self {
        case .terrain: [
            WPalette("#F1EADB", "#B45309", "#78716C", ink: "#292524"),
            WPalette("#120E1F", "#FDBA74", "#F97316", ink: "#FFF7ED"),
            WPalette("#0B3B2E", "#A7F3D0", "#34D399", ink: "#ECFDF5"),
            WPalette("#2A0A1A", "#F9A8D4", "#EC4899", ink: "#FDF2F8"),
            WPalette("#1E1B4B", "#C4B5FD", "#8B5CF6", ink: "#F5F3FF"),
            WPalette("#0B1230", "#7DD3FC", "#38BDF8", ink: "#F0F9FF")]
        case .classic: [
            WPalette("#7C3AED", "#EC4899", "#F59E0B", ink: "#FFFFFF"),
            WPalette("#0EA5E9", "#22D3EE", "#A7F3D0", ink: "#082F49"),
            WPalette("#111827", "#34D399", "#065F46", ink: "#FFFFFF"),
            WPalette("#F97316", "#FACC15", "#FB7185", ink: "#3B0A0A"),
            WPalette("#1E1B4B", "#6366F1", "#C084FC", ink: "#FFFFFF"),
            WPalette("#84CC16", "#FDE047", "#14532D", ink: "#052E16"),
            WPalette("#BE123C", "#FB923C", "#4C0519", ink: "#FFFFFF"),
            WPalette("#F5F5F4", "#F9A8D4", "#93C5FD", ink: "#1C1917")]
        case .aurora: [
            WPalette("#040814", "#34D399", "#22D3EE", "#A78BFA", ink: "#FFFFFF"),
            WPalette("#070414", "#A3E635", "#F472B6", "#818CF8", ink: "#FFFFFF"),
            WPalette("#03100C", "#4ADE80", "#2DD4BF", "#F0ABFC", ink: "#FFFFFF"),
            WPalette("#0A0614", "#F472B6", "#A78BFA", "#60A5FA", ink: "#FFFFFF"),
            WPalette("#020A12", "#22D3EE", "#34D399", "#FDE68A", ink: "#FFFFFF")]
        case .shapes: [
            WPalette("#F5F1E8", "#2563EB", "#F59E0B", "#EF4444", "#10B981", ink: "#111827"),
            WPalette("#FDF6F0", "#818CF8", "#FB923C", "#F472B6", "#34D399", ink: "#1F2937"),
            WPalette("#EFE7DA", "#B45309", "#65A30D", "#1D4ED8", "#0F766E", ink: "#1C1917"),
            WPalette("#FFF7FB", "#EC4899", "#8B5CF6", "#06B6D4", "#F59E0B", ink: "#3B0764"),
            WPalette("#111111", "#F97316", "#FACC15", "#22C55E", "#3B82F6", ink: "#FFFFFF")]
        case .vinyl: [
            WPalette("#0A0A0A", "#F97316", ink: "#FAFAF9"),
            WPalette("#0A0A0A", "#E11D48", ink: "#FAFAF9"),
            WPalette("#0A0A0A", "#34D399", ink: "#FAFAF9"),
            WPalette("#0A0A0A", "#3B82F6", ink: "#FAFAF9"),
            WPalette("#0A0A0A", "#EAB308", ink: "#FAFAF9"),
            WPalette("#0A0A0A", "#F5F5F4", ink: "#FAFAF9")]
        case .riso: [
            WPalette("#F4EFE6", "#FF48B0", "#0078BF", ink: "#1C1917"),
            WPalette("#F6EFE3", "#FF6C2F", "#00838A", ink: "#1C1917"),
            WPalette("#F2EFE6", "#00A95C", "#765BA7", ink: "#1C1917"),
            WPalette("#F5EFE6", "#FF4C65", "#1C1917", ink: "#1C1917"),
            WPalette("#F7F1E3", "#FFB511", "#1F3A93", ink: "#1C1917")]
        case .drive: [
            // ground, neon, sky top, sky at the horizon, sun top · extra: sun bottom, second neon
            WPalette("#12002A", "#FF4FD8", "#140026", "#FF7A9E", "#FFE66D", ink: "#FDF4FF", extra: ["#FF3CAC", "#7EF9FF"]),
            WPalette("#020617", "#22D3EE", "#020617", "#7C3AED", "#FDE68A", ink: "#ECFEFF", extra: ["#F472B6", "#E879F9"]),
            WPalette("#1A0510", "#FB923C", "#1E0B3A", "#F97316", "#FEF08A", ink: "#FFF7ED", extra: ["#EC4899", "#22D3EE"]),
            WPalette("#03140F", "#2DD4BF", "#041F1A", "#A855F7", "#FDE047", ink: "#F0FDFA", extra: ["#F43F5E", "#A3E635"])]
        case .lava: [
            WPalette("#14060D", "#FF6A3D", "#FF3D7F", "#FFB347", ink: "#FFF4E0"),
            WPalette("#0B0A1F", "#7C3AED", "#EC4899", "#38BDF8", ink: "#F5F3FF"),
            WPalette("#04140F", "#10B981", "#A3E635", "#22D3EE", ink: "#ECFDF5"),
            WPalette("#1A0B02", "#F97316", "#FACC15", "#EF4444", ink: "#FFF7ED"),
            WPalette("#0A1022", "#38BDF8", "#818CF8", "#F472B6", ink: "#F0F9FF")]
        case .poster: [
            WPalette("#F5F5F0", "#2563EB", ink: "#111111"),
            WPalette("#111111", "#FACC15", ink: "#FAFAFA"),
            WPalette("#E11D48", "#FFF1F2", ink: "#111111"),
            WPalette("#F1EDE2", "#15803D", ink: "#111111"),
            WPalette("#FFFFFF", "#EA580C", ink: "#111111"),
            WPalette("#0F172A", "#F97316", ink: "#F8FAFC")]
        case .arcade: [
            WPalette("#07070D", "#22D3EE", "#FDE047", "#F43F5E", ink: "#F8FAFC"),
            WPalette("#0A050D", "#F472B6", "#FDE047", "#22D3EE", ink: "#F8FAFC"),
            WPalette("#06100A", "#9BBC0F", "#C4E538", "#306230", ink: "#E8F5C8"),
            WPalette("#0D0905", "#FBBF24", "#F97316", "#FDE68A", ink: "#FFFBEB"),
            WPalette("#08060F", "#A78BFA", "#22D3EE", "#F472B6", ink: "#F5F3FF")]
        case .collage: [
            WPalette("#EFE6D6", "#F97316", "#1D4ED8", ink: "#1C1917"),
            WPalette("#F6E7E7", "#E11D48", "#FDA4AF", ink: "#1C1917"),
            WPalette("#E7EEF6", "#1D4ED8", "#F59E0B", ink: "#0F172A"),
            WPalette("#EDEBE6", "#111111", "#DC2626", ink: "#111111"),
            WPalette("#E6F2EC", "#0F766E", "#F472B6", ink: "#10201B")]
        }
    }

    /// Light backgrounds (dark text) in their usual variations.
    var isLight: Bool {
        switch self {
        case .shapes, .riso, .poster, .collage: true
        default: false
        }
    }

    /// The colors a mood slide uses in this theme.
    func palette(for mood: WMood) -> WPalette {
        if self == .classic {
            switch mood {
            case .romantic: return WPalette("#E11D48", "#FB7185", "#9F1239", "#F43F5E", "#FDA4AF", ink: "#FFFFFF")
            case .violet: return WPalette("#4C1D95", "#8B5CF6", "#C084FC", "#6366F1", "#A78BFA", ink: "#FFFFFF")
            case .gold: return WPalette("#CA8A04", "#FACC15", "#F59E0B", "#FDE047", "#EAB308", ink: "#422006")
            case .night: return WPalette("#0B1230", "#1E3A8A", "#38BDF8", "#312E81", "#0EA5E9", ink: "#F0F9FF")
            }
        }
        if self == .drive {
            switch mood {
            case .romantic: return WPalette("#1A0410", "#FB7185", "#1A0410", "#E11D48", "#FECDD3", ink: "#FFF1F2", extra: ["#F43F5E", "#FDA4AF"])
            case .violet: return WPalette("#0E0726", "#A78BFA", "#0E0726", "#7C3AED", "#F5D0FE", ink: "#F5F3FF", extra: ["#C084FC", "#22D3EE"])
            case .gold: return WPalette("#140C02", "#FACC15", "#1C1003", "#EA580C", "#FEF9C3", ink: "#FEFCE8", extra: ["#F59E0B", "#FDE68A"])
            case .night: return WPalette("#020617", "#38BDF8", "#020617", "#1E3A8A", "#E0F2FE", ink: "#F0F9FF", extra: ["#60A5FA", "#7DD3FC"])
            }
        }
        if isLight {
            switch mood {
            case .romantic: return WPalette("#FFF1F2", "#E11D48", "#FB7185", "#9F1239", "#FDA4AF", ink: "#4C0519")
            case .violet: return WPalette("#F5F3FF", "#7C3AED", "#C4B5FD", "#4C1D95", "#A78BFA", ink: "#2E1065")
            case .gold: return WPalette("#FEFCE8", "#CA8A04", "#FACC15", "#A16207", "#FDE047", ink: "#422006")
            case .night: return WPalette("#E0F2FE", "#1E3A8A", "#0EA5E9", "#312E81", "#38BDF8", ink: "#0B1230")
            }
        }
        let dark = self == .vinyl
        switch mood {
        case .romantic: return WPalette(dark ? "#0A0A0A" : "#2A0612", "#E11D48", "#FB7185", "#FDA4AF", "#BE123C", ink: "#FFF1F2")
        case .violet: return WPalette(dark ? "#0A0A0A" : "#1E1B4B", "#8B5CF6", "#C4B5FD", "#6D28D9", "#A78BFA", ink: "#F5F3FF")
        case .gold: return WPalette(dark ? "#0A0A0A" : "#422006", "#FACC15", "#FDE68A", "#CA8A04", "#EAB308", ink: "#FEFCE8")
        case .night: return WPalette("#070B19", "#38BDF8", "#1E3A8A", "#7DD3FC", "#0EA5E9", ink: "#F0F9FF")
        }
    }
}

extension WPalette {
    /// True when the background is light enough for dark text.
    var isLight: Bool { RGBA(bg).luminance > 0.55 }
}

// MARK: - Environment

struct WrappedLook: Equatable {
    var style: WrappedStyle = .classic
    var palette: WPalette = WrappedStyle.classic.variations[0]
    /// Which scene the background draws (Night Drive's highway or beach, Shapes or Stripes…).
    var scene: Int = 0
}

private struct WrappedLookKey: EnvironmentKey {
    static let defaultValue = WrappedLook()
}

extension EnvironmentValues {
    var wrapped: WrappedLook {
        get { self[WrappedLookKey.self] }
        set { self[WrappedLookKey.self] = newValue }
    }
}

/// Text sizes inside Wrapped, set in the theme's own fonts.
enum WLevel {
    case title, title2, title3, headline, body, subheadline, caption, caption2

    var size: CGFloat {
        switch self {
        case .title: 28
        case .title2: 22
        case .title3: 20
        case .headline: 17
        case .body: 17
        case .subheadline: 15
        case .caption: 12.5
        case .caption2: 11
        }
    }

    var bold: Bool { self == .headline || self == .title || self == .title2 }
}

private struct WFontModifier: ViewModifier {
    let level: WLevel
    var weight: CGFloat?
    @Environment(\.wrapped) private var w

    func body(content: Content) -> some View {
        let t = w.style.type
        let base: CGFloat = level.bold ? max(t.bodyWeight + 200, 600) : t.bodyWeight
        content.font(WrappedFonts.font(t.body, size: level.size * t.bodyScale, weight: weight ?? base))
    }
}

extension View {
    /// Text in the current Wrapped theme's body font.
    func wFont(_ level: WLevel, weight: CGFloat? = nil) -> some View { modifier(WFontModifier(level: level, weight: weight)) }
}

// MARK: - Backgrounds

/// Each slide gets its own arrangement of the theme's artwork (where things sit, how big, which way they lean).
/// Between slides it moves smoothly from one arrangement to the next, like Classic's blobs drifting to new spots.
struct WLay {
    var a: Int
    var b: Int
    var k: Double

    init(_ a: Int, _ b: Int, _ k: Double) { self.a = a; self.b = b; self.k = k }
    init(_ one: Int) { a = one; b = one; k = 1 }

    /// A value 0...1 for this slide and this `i`, blended between the old and new slide.
    func r(_ i: Int) -> Double {
        let x = Self.hash(a, i), y = Self.hash(b, i)
        return x + (y - x) * k
    }

    /// Same but -1...1.
    func s(_ i: Int) -> Double { r(i) * 2 - 1 }

    static func hash(_ seed: Int, _ i: Int) -> Double {
        var z = UInt64(bitPattern: Int64(seed &* 7919 &+ i &* 104_729 &+ 17))
        z ^= z >> 33; z &*= 0xFF51_AFD7_ED55_8CCD
        z ^= z >> 33; z &*= 0xC4CE_B9FE_1A85_EC53
        z ^= z >> 33
        return Double(z % 10_000) / 10_000
    }
}

/// Colors as numbers, so one palette can blend into the next.
struct RGBA {
    var r, g, b, a: Double
    init(_ c: Color) {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(c).getRed(&r, green: &g, blue: &b, alpha: &a)
        self.r = r; self.g = g; self.b = b; self.a = a
    }
    var luminance: Double { 0.2126 * r + 0.7152 * g + 0.0722 * b }
    static func mix(_ x: Color, _ y: Color, _ k: Double) -> Color {
        let p = RGBA(x), q = RGBA(y)
        return Color(.sRGB, red: p.r + (q.r - p.r) * k, green: p.g + (q.g - p.g) * k, blue: p.b + (q.b - p.b) * k, opacity: p.a + (q.a - p.a) * k)
    }
}

extension WPalette {
    static func mix(_ x: WPalette, _ y: WPalette, _ k: Double) -> WPalette {
        guard k < 1 else { return y }
        var out = y
        out.bg = RGBA.mix(x.bg, y.bg, k)
        out.a = RGBA.mix(x.a, y.a, k)
        out.b = RGBA.mix(x.b, y.b, k)
        out.c = RGBA.mix(x.c, y.c, k)
        out.d = RGBA.mix(x.d, y.d, k)
        out.ink = RGBA.mix(x.ink, y.ink, k)
        if x.extra.count == y.extra.count { out.extra = zip(x.extra, y.extra).map { RGBA.mix($0, $1, k) } }
        return out
    }

    /// An extra color, or a fallback when the palette has none.
    func x(_ i: Int, _ fallback: Color) -> Color { extra.indices.contains(i) ? extra[i] : fallback }
}

/// Draws a theme's moving background. `layout` is the slide number: each slide gets its own arrangement, and a new
/// slide (or theme, scene or colors) blends in smoothly from the last. `beat` pulses on each beat of the song playing.
struct WrappedStyleBackground: View {
    let look: WrappedLook
    var layout: Int = 0
    var place: ListeningPlace? = nil
    var still = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Snap: Equatable {
        var look: WrappedLook
        var layout: Int
        var place: ListeningPlace?
    }
    @State private var from: Snap?
    @State private var changed = Date.distantPast
    private let blend = 1.1

    var body: some View {
        let moving = !still && !reduceMotion && AppModel.shared.prefs.data.animations
        let fps: Double = ProcessInfo.processInfo.isLowPowerModeEnabled ? min(30, look.style.fps) : look.style.fps
        let now = Snap(look: look, layout: layout, place: place)
        TimelineView(.animation(minimumInterval: 1 / fps, paused: !moving && from == nil)) { ctx in
            let t = moving ? ctx.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 10_000) : 12
            let audio = AppModel.shared.wrappedAudio
            let beat = moving ? audio.beatPulse() : 0
            let tempo = audio.tempo
            let raw = min(1, ctx.date.timeIntervalSince(changed) / blend)
            let k = raw * raw * (3 - 2 * raw) // smoothstep
            let old = raw < 1 ? from : nil
            Canvas(rendersAsynchronously: true) { gc, size in
                if let old, old.look.style != now.look.style || old.look.scene != now.look.scene || old.place != now.place {
                    // A different theme or scene: the old one fades out under the new one.
                    Self.draw(old, lay: WLay(old.layout, now.layout, k), &gc, size, t, beat, tempo)
                    var top = gc
                    top.opacity = k
                    Self.draw(now, lay: WLay(old.layout, now.layout, k), &top, size, t, beat, tempo)
                } else if let old {
                    // Same theme: colors blend and the artwork glides to its new spots.
                    var mixed = now
                    mixed.look.palette = WPalette.mix(old.look.palette, now.look.palette, k)
                    Self.draw(mixed, lay: WLay(old.layout, now.layout, k), &gc, size, t, beat, tempo)
                } else {
                    Self.draw(now, lay: WLay(now.layout), &gc, size, t, beat, tempo)
                }
            }
        }
        .background(place == nil ? look.palette.bg : Color(hex: "#070B19"))
        .onChange(of: now) { old, _ in
            from = old
            let stamp = Date.now
            changed = stamp
            // Once the blend is done, forget the old look so a still background can stop redrawing.
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(blend + 0.1))
                if changed == stamp { from = nil }
            }
        }
    }

    private static func draw(_ s: Snap, lay: WLay, _ gc: inout GraphicsContext, _ size: CGSize, _ t: Double, _ beat: Double, _ tempo: Double) {
        if let p = s.place {
            PlacePainter.paint(p, &gc, size, t)
        } else {
            WPainter.paint(s.look.style, s.look.palette, lay, s.look.scene, &gc, size, t, beat, tempo)
        }
    }
}

/// The drawing for each theme. Everything is drawn in one canvas, with soft gradients instead of blur, so it stays smooth.
enum WPainter {
    static func paint(_ style: WrappedStyle, _ p: WPalette, _ lay: WLay, _ scene: Int, _ gc: inout GraphicsContext, _ s: CGSize,
                      _ t: Double, _ beat: Double, _ tempo: Double) {
        gc.fill(Path(CGRect(origin: .zero, size: s)), with: .color(p.bg))
        switch style {
        case .terrain: terrain(p, lay, scene, &gc, s, t, beat)
        case .classic: classic(p, lay, &gc, s, t, beat)
        case .aurora: aurora(p, lay, &gc, s, t, beat)
        case .shapes:
            if scene == 1 { stripes(p, lay, &gc, s, t, tempo) } else if scene == 2 { paper(p, &gc, s, specks: 160) } else { shapes(p, lay, &gc, s, t, beat) }
        case .vinyl: vinyl(p, lay, &gc, s, t)
        case .riso: riso(p, lay, &gc, s, t)
        case .drive: drive(p, lay, scene, &gc, s, t, tempo, beat)
        case .lava: lava(p, lay, &gc, s, t)
        case .poster: if scene == 1 { paper(p, &gc, s, specks: 360) } else { poster(p, lay, &gc, s, t) }
        case .arcade: arcade(p, lay, scene, &gc, s, t, beat)
        case .collage: if scene == 1 { paper(p, &gc, s, specks: 420) } else { collage(p, lay, &gc, s, t) }
        }
    }

    /// Fades artwork into the background above the text.
    static func scrim(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, from y0: CGFloat, to y1: CGFloat) {
        gc.fill(Path(CGRect(x: 0, y: y0, width: s.width, height: s.height - y0)),
                with: .linearGradient(Gradient(colors: [p.bg.opacity(0), p.bg]), startPoint: CGPoint(x: 0, y: y0), endPoint: CGPoint(x: 0, y: y1)))
    }

    /// A soft round glow (a blurred blob without the cost of a blur).
    static func soft(_ gc: inout GraphicsContext, _ c: CGPoint, _ r: CGFloat, _ color: Color, _ alpha: Double = 0.85) {
        gc.fill(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)),
                with: .radialGradient(Gradient(stops: [.init(color: color.opacity(alpha), location: 0),
                                                       .init(color: color.opacity(alpha * 0.55), location: 0.45),
                                                       .init(color: color.opacity(0), location: 1)]),
                                      center: c, startRadius: 0, endRadius: r))
    }

    /// Plain paper with a little grain, for slides that draw their own artwork on top.
    static func paper(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, specks: Int) {
        var rng = SeededRNG(seed: 5)
        var dark = Path(), light = Path()
        for i in 0..<specks {
            let x = Double.random(in: 0...1, using: &rng) * s.width
            let y = Double.random(in: 0...1, using: &rng) * s.height
            let r = Double.random(in: 0.4...1.3, using: &rng)
            if i % 3 == 0 { light.addRect(CGRect(x: x, y: y, width: r, height: r)) } else { dark.addRect(CGRect(x: x, y: y, width: r, height: r)) }
        }
        gc.fill(dark, with: .color(p.ink.opacity(0.07)))
        gc.fill(light, with: .color(.white.opacity(0.18)))
    }

    // MARK: Terrain

    /// A height map of a few slowly drifting hills, drawn as contour lines (marching squares). Lines of one map
    /// can merge, split and nest, but never cross. Scene 1 puts a big summit in the middle, scene 2 a peak on the right.
    static func terrain(_ p: WPalette, _ lay: WLay, _ scene: Int, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, _ beat: Double) {
        let cell: CGFloat = 11
        let cols = Int(s.width / cell) + 2, rows = Int(s.height / cell) + 2
        let w = Double(s.width), h = Double(s.height)
        var hx = [Double](repeating: 0, count: 5), hy = hx, ha = hx, hs = hx
        for i in 0..<5 {
            let k = Double(i)
            hx[i] = w * (0.05 + 0.9 * lay.r(i * 3 + 1)) + 26 * sin(t * 0.05 + k * 1.9)
            hy[i] = h * (0.04 + 0.92 * lay.r(i * 3 + 2)) + 22 * cos(t * 0.04 + k * 1.3)
            ha[i] = 0.5 + 0.6 * lay.r(i * 3 + 3)
            hs[i] = w * (0.15 + 0.13 * lay.r(i + 40))
        }
        if scene == 1 { hx[0] = w * 0.5 + 6 * sin(t * 0.1); hy[0] = h * 0.3; ha[0] = 1.75; hs[0] = w * 0.3 }
        if scene == 2 { hx[0] = w * 0.62; hy[0] = h * 0.3 + 4 * sin(t * 0.1); ha[0] = 1.45; hs[0] = w * 0.21 }
        let swell = 1 + 0.035 * beat
        var v = [Double](repeating: 0, count: cols * rows)
        for r in 0..<rows {
            let y = Double(r) * Double(cell)
            for c in 0..<cols {
                let x = Double(c) * Double(cell)
                var f = 0.1 * sin(x * 0.011 + y * 0.006 + t * 0.06)
                for i in 0..<5 {
                    let dx = x - hx[i], dy = y - hy[i]
                    f += ha[i] * exp(-(dx * dx + dy * dy) / (2 * hs[i] * hs[i]))
                }
                v[r * cols + c] = f * swell
            }
        }
        var minor = Path(), major = Path()
        let step = 0.11
        for li in 1...17 {
            let level = Double(li) * step
            let isMajor = li % 5 == 0
            for r in 0..<(rows - 1) {
                for c in 0..<(cols - 1) {
                    let tl = v[r * cols + c], tr = v[r * cols + c + 1]
                    let br = v[(r + 1) * cols + c + 1], bl = v[(r + 1) * cols + c]
                    var idx = 0
                    if tl > level { idx |= 8 }
                    if tr > level { idx |= 4 }
                    if br > level { idx |= 2 }
                    if bl > level { idx |= 1 }
                    if idx == 0 || idx == 15 { continue }
                    let x0 = CGFloat(c) * cell, y0 = CGFloat(r) * cell
                    let top = CGPoint(x: x0 + cell * CGFloat((level - tl) / (tr - tl)), y: y0)
                    let right = CGPoint(x: x0 + cell, y: y0 + cell * CGFloat((level - tr) / (br - tr)))
                    let bottom = CGPoint(x: x0 + cell * CGFloat((level - bl) / (br - bl)), y: y0 + cell)
                    let left = CGPoint(x: x0, y: y0 + cell * CGFloat((level - tl) / (bl - tl)))
                    let center = (tl + tr + br + bl) / 4 > level
                    func seg(_ a: CGPoint, _ b: CGPoint) {
                        if isMajor { major.move(to: a); major.addLine(to: b) } else { minor.move(to: a); minor.addLine(to: b) }
                    }
                    switch idx {
                    case 1, 14: seg(left, bottom)
                    case 2, 13: seg(bottom, right)
                    case 3, 12: seg(left, right)
                    case 4, 11: seg(top, right)
                    case 6, 9: seg(top, bottom)
                    case 7, 8: seg(left, top)
                    case 5: if center { seg(left, top); seg(bottom, right) } else { seg(top, right); seg(left, bottom) }
                    case 10: if center { seg(top, right); seg(left, bottom) } else { seg(left, top); seg(bottom, right) }
                    default: break
                    }
                }
            }
        }
        let style = StrokeStyle(lineWidth: 1, lineCap: .round, lineJoin: .round)
        gc.stroke(minor, with: .color(p.b.opacity(0.42 + 0.12 * beat)), style: style)
        gc.stroke(major, with: .color(p.a.opacity(0.75)), style: StrokeStyle(lineWidth: 1.7, lineCap: .round, lineJoin: .round))
    }

    // MARK: Classic

    // The original Wrapped look: big soft blobs, drifting to new spots on every slide.
    static func classic(_ p: WPalette, _ lay: WLay, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, _ beat: Double) {
        let colors = [p.a, p.b, p.c, p.a, p.b]
        let slow = t * 0.65
        for i in 0..<5 {
            let k = Double(i) + lay.r(i + 20) * 5
            let x = s.width * (0.5 + 0.42 * sin(slow * 0.21 + k * 1.7))
            let y = s.height * (0.5 + 0.4 * cos(slow * 0.17 + k * 2.3))
            let r = s.width * (0.62 + 0.18 * sin(slow * 0.3 + k)) * (1 + 0.03 * beat)
            soft(&gc, CGPoint(x: x, y: y), r, colors[i], 0.8)
        }
    }

    // MARK: Aurora

    /// Northern lights: three curtains with bright lower edges and rays reaching up, over mountains and a lake that
    /// mirrors them. Each slide changes where the curtains hang and how they lean.
    static func aurora(_ p: WPalette, _ lay: WLay, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, _ beat: Double) {
        let w = s.width, h = s.height
        let horizon = h * 0.68
        // A faint glow low in the sky.
        gc.fill(Path(CGRect(x: 0, y: h * 0.2, width: w, height: horizon - h * 0.2)),
                with: .linearGradient(Gradient(colors: [p.a.opacity(0), p.a.opacity(0.12)]), startPoint: CGPoint(x: 0, y: h * 0.2), endPoint: CGPoint(x: 0, y: horizon)))
        // Stars, twinkling in three groups.
        var rng = SeededRNG(seed: 21)
        var stars = [Path(), Path(), Path()]
        for i in 0..<90 {
            let x = Double.random(in: 0...1, using: &rng) * w
            let y = Double.random(in: 0...1, using: &rng) * horizon * 0.85
            let r = Double.random(in: 0.6...1.5, using: &rng)
            stars[i % 3].addEllipse(in: CGRect(x: x, y: y, width: r, height: r))
        }
        for i in 0..<3 { gc.fill(stars[i], with: .color(.white.opacity(0.35 + 0.3 * sin(t * 0.9 + Double(i) * 2.1)))) }

        func curtains(_ g: inout GraphicsContext, reflection: Bool) {
            let cols = [p.a, p.b, p.c]
            for i in 0..<3 {
                let k = Double(i)
                let col = cols[i], top = cols[(i + 2) % 3]
                let base = h * (0.24 + 0.09 * k + 0.05 * lay.s(i + 1))
                let height = h * (0.2 + 0.1 * lay.r(i + 5)) * (1 + 0.04 * beat)
                let amp = 26 + 30 * lay.r(i + 9)
                let freq = 0.006 + 0.007 * lay.r(i + 12)
                let lean = CGFloat(lay.s(i + 15) * 40)
                var edge: [CGPoint] = []
                var x: CGFloat = -40
                let dir: Double = i % 2 == 0 ? 1 : -1
                while x <= w + 40 {
                    let xd = Double(x)
                    let y = base + amp * sin(xd * freq + t * 0.16 * dir + k * 2.1) + 10 * sin(xd * 0.023 - t * 0.31 + k)
                    edge.append(CGPoint(x: x, y: y))
                    x += 12
                }
                guard let first = edge.first else { continue }
                var ribbon = Path()
                ribbon.move(to: first)
                for pt in edge.dropFirst() { ribbon.addLine(to: pt) }
                for pt in edge.reversed() {
                    let rise = height * (0.7 + 0.3 * sin(Double(pt.x) * 0.017 + t * 0.22 + k))
                    ribbon.addLine(to: CGPoint(x: pt.x + lean, y: pt.y - rise))
                }
                ribbon.closeSubpath()
                let shade = Gradient(stops: [.init(color: top.opacity(0), location: 0),
                                             .init(color: top.opacity(reflection ? 0.06 : 0.16), location: 0.4),
                                             .init(color: col.opacity(reflection ? 0.14 : 0.36), location: 0.82),
                                             .init(color: col.opacity(reflection ? 0.22 : 0.62), location: 1)])
                let gStart = CGPoint(x: 0, y: base - height - amp), gEnd = CGPoint(x: 0, y: base + amp)
                g.fill(ribbon, with: .linearGradient(shade, startPoint: gStart, endPoint: gEnd))
                guard !reflection else { continue }
                // Rays: thin streaks rising from the edge, flickering slowly.
                var rays = Path()
                for (j, pt) in edge.enumerated() where j % 2 == 0 {
                    let flick = 0.5 + 0.5 * sin(Double(j) * 1.7 + t * 0.9 + k * 3)
                    let rh = height * (0.35 + 0.75 * flick)
                    let rw: CGFloat = 2 + CGFloat(flick) * 3
                    var ray = Path()
                    ray.move(to: CGPoint(x: pt.x - rw, y: pt.y))
                    ray.addLine(to: CGPoint(x: pt.x + rw, y: pt.y))
                    ray.addLine(to: CGPoint(x: pt.x + lean * CGFloat(rh / height) + rw * 0.4, y: pt.y - rh))
                    ray.addLine(to: CGPoint(x: pt.x + lean * CGFloat(rh / height) - rw * 0.4, y: pt.y - rh))
                    ray.closeSubpath()
                    rays.addPath(ray)
                }
                g.fill(rays, with: .linearGradient(Gradient(colors: [top.opacity(0), col.opacity(0.32)]), startPoint: gStart, endPoint: gEnd))
                // The bright, glowing lower edge.
                var line = Path()
                line.move(to: first)
                for pt in edge.dropFirst() { line.addLine(to: pt) }
                g.stroke(line, with: .color(col.opacity(0.1)), lineWidth: 16)
                g.stroke(line, with: .color(col.opacity(0.22)), lineWidth: 6)
                g.stroke(line, with: .color(col.opacity(0.55)), lineWidth: 1.6)
            }
        }
        curtains(&gc, reflection: false)

        // Mountains.
        var back = Path(), front = Path()
        var mrng = SeededRNG(seed: 3)
        back.move(to: CGPoint(x: 0, y: horizon))
        var mx: CGFloat = 0
        while mx <= w {
            back.addLine(to: CGPoint(x: mx, y: horizon - CGFloat.random(in: 18...64, using: &mrng)))
            mx += CGFloat.random(in: 30...60, using: &mrng)
        }
        back.addLine(to: CGPoint(x: w, y: horizon)); back.closeSubpath()
        front.move(to: CGPoint(x: 0, y: horizon))
        mx = 0
        while mx <= w {
            front.addLine(to: CGPoint(x: mx, y: horizon - CGFloat.random(in: 4...30, using: &mrng)))
            mx += CGFloat.random(in: 24...46, using: &mrng)
        }
        front.addLine(to: CGPoint(x: w, y: horizon)); front.closeSubpath()
        gc.fill(back, with: .color(RGBA.mix(p.bg, p.a, 0.08)))
        gc.fill(front, with: .color(p.bg))

        // The lake, mirroring the sky.
        let lake = CGRect(x: 0, y: horizon, width: w, height: h - horizon)
        gc.fill(Path(lake), with: .color(RGBA.mix(p.bg, .black, 0.25)))
        var mirror = gc
        mirror.clip(to: Path(lake))
        mirror.translateBy(x: 0, y: horizon * 2)
        mirror.scaleBy(x: 1, y: -1)
        curtains(&mirror, reflection: true)
        var ripples = Path()
        for i in 0..<9 {
            let y = horizon + 8 + pow(Double(i), 1.5) * 9
            let x0 = Double(w) * (0.1 + 0.6 * WLay.hash(i, 3)) + 12 * sin(t * 0.4 + Double(i))
            ripples.move(to: CGPoint(x: x0, y: y))
            ripples.addLine(to: CGPoint(x: x0 + 40 + 60 * WLay.hash(i, 5), y: y))
        }
        gc.stroke(ripples, with: .color(.white.opacity(0.08)), lineWidth: 1)
        var shore = Path(); shore.move(to: CGPoint(x: 0, y: horizon)); shore.addLine(to: CGPoint(x: w, y: horizon))
        gc.stroke(shore, with: .color(p.a.opacity(0.18)), lineWidth: 1)
    }

    // MARK: Shapes and Stripes

    // Bold flat shapes bobbing and turning, rearranged on each slide, kept in the top part of the screen.
    static func shapes(_ p: WPalette, _ lay: WLay, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, _ beat: Double) {
        let u = s.width / 390
        func spot(_ i: Int) -> CGPoint {
            CGPoint(x: s.width * (0.12 + 0.76 * lay.r(i * 2)), y: (120 + 130 * lay.r(i * 2 + 1)) * u)
        }
        let c1 = spot(1), c2 = spot(2), c3 = spot(3), c4 = spot(4)
        let big = (90 + 40 * lay.r(30)) * u
        gc.fill(Path(ellipseIn: CGRect(x: c1.x - big, y: c1.y - big + 8 * sin(t * 0.8), width: big * 2, height: big * 2)), with: .color(p.a))
        var q = gc
        q.translateBy(x: c2.x, y: c2.y)
        q.rotate(by: .degrees(lay.r(31) * 360 + 10 * sin(t * 0.6)))
        var quarter = Path()
        let qr = (110 + 40 * lay.r(32)) * u
        quarter.move(to: .zero)
        quarter.addArc(center: .zero, radius: qr, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        quarter.closeSubpath()
        q.fill(quarter, with: .color(p.b))
        var sq = gc
        sq.translateBy(x: c3.x, y: c3.y)
        sq.rotate(by: .radians(t * 0.45 + lay.r(33) * 3))
        let side = (70 + 30 * lay.r(34)) * u
        sq.fill(Path(CGRect(x: -side / 2, y: -side / 2, width: side, height: side)), with: .color(p.c))
        var tri = Path()
        let ty = c4.y - 14 * beat
        let ts = (40 + 14 * lay.r(35)) * u
        tri.move(to: CGPoint(x: c4.x, y: ty - ts))
        tri.addLine(to: CGPoint(x: c4.x + ts, y: ty + ts * 0.8))
        tri.addLine(to: CGPoint(x: c4.x - ts, y: ty + ts * 0.8))
        tri.closeSubpath()
        gc.fill(tri, with: .color(p.d))
        scrim(p, &gc, s, from: 280 * u, to: 320 * u)
    }

    // Diagonal color bands sliding behind a clean cut; each slide changes the angle and band width.
    static func stripes(_ p: WPalette, _ lay: WLay, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, _ tempo: Double) {
        let bands = [p.a, p.b, p.c, p.d]
        let cutL = s.height * (0.26 + 0.08 * lay.r(1)), cutR = s.height * (0.2 + 0.08 * lay.r(2))
        var g = gc
        g.clip(to: Path { path in
            path.move(to: .zero)
            path.addLine(to: CGPoint(x: s.width, y: 0))
            path.addLine(to: CGPoint(x: s.width, y: cutR))
            path.addLine(to: CGPoint(x: 0, y: cutL))
            path.closeSubpath()
        })
        g.translateBy(x: s.width / 2, y: s.height * 0.15)
        g.rotate(by: .degrees(-40 + 80 * lay.r(3)))
        let w: CGFloat = 34 + 26 * lay.r(4)
        let shift = CGFloat((t * 34 * tempo).truncatingRemainder(dividingBy: Double(w) * Double(bands.count)))
        let total = Int((s.width * 2) / w) + bands.count * 2
        var paths = [Path](repeating: Path(), count: bands.count)
        for i in -total..<total {
            let x = CGFloat(i) * w + shift
            paths[((i % bands.count) + bands.count) % bands.count].addRect(CGRect(x: x, y: -s.height, width: w + 0.5, height: s.height * 2))
        }
        for (i, path) in paths.enumerated() { g.fill(path, with: .color(bands[i])) }
    }

    // MARK: Vinyl

    /// A dark room with a warm light over the turntable and dust in the air. The record itself is drawn by the slide.
    static func vinyl(_ p: WPalette, _ lay: WLay, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        soft(&gc, CGPoint(x: s.width * (0.5 + 0.1 * lay.s(1)), y: s.height * 0.2), s.width * 1.0, p.a, 0.16)
        soft(&gc, CGPoint(x: s.width * 0.5, y: s.height * 1.1), s.width * 0.9, p.a, 0.07)
        var rng = SeededRNG(seed: 8)
        var dust = Path()
        for _ in 0..<34 {
            let x0 = Double.random(in: 0...1, using: &rng) * s.width
            let y0 = Double.random(in: 0...1, using: &rng) * s.height
            let sp = Double.random(in: 3...9, using: &rng)
            let y = (y0 - t * sp).truncatingRemainder(dividingBy: Double(s.height))
            let yy = y < 0 ? y + s.height : y
            let x = x0 + 6 * sin(t * 0.3 + y0)
            dust.addEllipse(in: CGRect(x: x, y: yy, width: 1.6, height: 1.6))
        }
        gc.fill(dust, with: .color(.white.opacity(0.22)))
    }

    // MARK: Riso

    // Two halftone shapes overprinted, and paper grain. The dot grid is fixed to the page, so the shapes glide smoothly.
    static func riso(_ p: WPalette, _ lay: WLay, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        func halftone(_ clip: Path, _ bounds: CGRect, _ color: Color, dot: CGFloat, offset: CGFloat) {
            var g = gc
            g.blendMode = .multiply
            g.clip(to: clip)
            let step: CGFloat = 9
            var dots = Path()
            var y = (bounds.minY / step).rounded(.down) * step + offset
            while y < bounds.maxY + step {
                var x = (bounds.minX / step).rounded(.down) * step + offset
                while x < bounds.maxX + step {
                    dots.addEllipse(in: CGRect(x: x - dot / 2, y: y - dot / 2, width: dot, height: dot))
                    x += step
                }
                y += step
            }
            g.fill(dots, with: .color(color))
        }
        let slow = t * 0.35
        let c1 = CGPoint(x: s.width * (0.2 + 0.4 * lay.r(1)) + 14 * sin(slow), y: s.height * (0.16 + 0.24 * lay.r(2)) + 10 * cos(slow * 0.8))
        let r1 = s.width * (0.28 + 0.14 * lay.r(3))
        let b1 = CGRect(x: c1.x - r1, y: c1.y - r1, width: r1 * 2, height: r1 * 2)
        halftone(Path(ellipseIn: b1), b1, p.a, dot: 5.2, offset: 0)
        let c2 = CGPoint(x: s.width * (0.45 + 0.4 * lay.r(4)) + 12 * cos(slow * 0.9), y: s.height * (0.32 + 0.3 * lay.r(5)) + 12 * sin(slow * 1.1))
        let side = s.width * (0.36 + 0.14 * lay.r(6))
        var sq = Path(roundedRect: CGRect(x: -side / 2, y: -side / 2, width: side, height: side), cornerRadius: side * 0.18)
        sq = sq.applying(CGAffineTransform(rotationAngle: lay.r(7) * 1.2 + slow * 0.08)).applying(CGAffineTransform(translationX: c2.x, y: c2.y))
        halftone(sq, sq.boundingRect, p.b, dot: 4.6, offset: 4.5)
        var rng = SeededRNG(seed: 9)
        var grain = Path()
        for _ in 0..<700 {
            let x = Double.random(in: 0...1, using: &rng) * s.width
            let y = Double.random(in: 0...1, using: &rng) * s.height
            grain.addRect(CGRect(x: x, y: y, width: 1.2, height: 1.2))
        }
        gc.fill(grain, with: .color(Color.black.opacity(0.08)))
    }

    // MARK: Night Drive

    /// Vaporwave. Scene 0: a neon highway at sunset with a car driving away from you. Scene 1: a beach with the sun
    /// setting into the sea. Scene 2: a grid plain with wireframe mountains. The sun always sits on the horizon.
    static func drive(_ p: WPalette, _ lay: WLay, _ scene: Int, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, _ tempo: Double, _ beat: Double) {
        let w = s.width, h = s.height
        let horizon = h * 0.72
        let ground = h - horizon
        gc.fill(Path(CGRect(x: 0, y: 0, width: w, height: horizon)),
                with: .linearGradient(Gradient(colors: [p.b, p.b, p.c]), startPoint: .zero, endPoint: CGPoint(x: 0, y: horizon)))
        var stars = Path()
        var rng = SeededRNG(seed: 77)
        for _ in 0..<46 {
            let x = Double.random(in: 0...1, using: &rng) * w, y = Double.random(in: 0...0.5, using: &rng) * horizon
            let r = Double.random(in: 1...2, using: &rng)
            stars.addEllipse(in: CGRect(x: x, y: y, width: r, height: r))
        }
        gc.fill(stars, with: .color(.white.opacity(0.65)))

        // The sun, sitting on the horizon, with the classic cut stripes across its lower half.
        let sunX: CGFloat = scene == 1 ? w * (lay.r(4) < 0.5 ? 0.3 : 0.7) : w * 0.5
        let sr = w * (scene == 1 ? 0.2 : 0.22) * (1 + 0.015 * beat)
        soft(&gc, CGPoint(x: sunX, y: horizon), sr * 2.4, p.x(0, p.a), 0.35)
        var sun = gc
        var cut = Path(CGRect(x: 0, y: 0, width: w, height: horizon))
        for i in 0..<6 {
            let gy = horizon - sr * 0.62 + CGFloat(i) * sr * 0.11
            cut.addRect(CGRect(x: 0, y: gy, width: w, height: 1.5 + CGFloat(i) * 1.6))
        }
        sun.clip(to: cut, style: FillStyle(eoFill: true))
        sun.fill(Path(ellipseIn: CGRect(x: sunX - sr, y: horizon - sr, width: sr * 2, height: sr * 2)),
                 with: .linearGradient(Gradient(colors: [p.d, p.x(0, p.a)]), startPoint: CGPoint(x: 0, y: horizon - sr), endPoint: CGPoint(x: 0, y: horizon)))

        let phase = (t * 0.55 * max(0.6, tempo)).truncatingRemainder(dividingBy: 1)
        func yAt(_ z: Double) -> CGFloat { horizon + ground / CGFloat(z) }

        if scene == 1 {
            // The sea, with the sun's reflection shimmering on it.
            gc.fill(Path(CGRect(x: 0, y: horizon, width: w, height: ground)),
                    with: .linearGradient(Gradient(colors: [RGBA.mix(p.c, p.bg, 0.55), p.bg]), startPoint: CGPoint(x: 0, y: horizon), endPoint: CGPoint(x: 0, y: h)))
            var glints = Path()
            for k in 0..<11 {
                let kk = Double(k)
                let y = horizon + 5 + CGFloat(kk * kk) * 1.9
                let ww = sr * 1.7 * (1 - CGFloat(kk) * 0.07) * CGFloat(0.75 + 0.25 * sin(t * 1.6 + kk * 1.3))
                glints.addRect(CGRect(x: sunX - ww / 2, y: y, width: ww, height: 2 + CGFloat(kk) * 0.5))
            }
            gc.fill(glints, with: .color(p.d.opacity(0.55)))
            var waves = Path()
            for k in 0..<7 {
                let y = yAt(1 + Double(k) * 1.4 + (1 - phase) * 1.4)
                waves.move(to: CGPoint(x: 0, y: y)); waves.addLine(to: CGPoint(x: w, y: y))
            }
            gc.stroke(waves, with: .color(p.a.opacity(0.16)), lineWidth: 1)
            let sway = 0.05 * sin(t * 0.7)
            palm(&gc, base: CGPoint(x: w * 0.04, y: h + 6), height: h * 0.34, lean: 0.35 + sway, color: Color.black.opacity(0.82))
            palm(&gc, base: CGPoint(x: w * 0.97, y: h + 6), height: h * 0.29, lean: -0.32 - sway, color: Color.black.opacity(0.82))
            return
        }

        // Wireframe mountains along the horizon.
        mountains(&gc, p, w: w, horizon: horizon, tall: scene == 2 ? 1.6 : 1, seed: 4)
        gc.fill(Path(CGRect(x: 0, y: horizon, width: w, height: ground)), with: .color(p.bg))
        // The grid, moving toward you.
        let vx = w * 0.5
        var across = Path(), along = Path()
        for i in 1...26 {
            let z = Double(i) - phase
            guard z >= 0.95 else { continue }
            let y = yAt(z)
            across.move(to: CGPoint(x: 0, y: y)); across.addLine(to: CGPoint(x: w, y: y))
        }
        for i in -14...14 {
            along.move(to: CGPoint(x: vx, y: horizon))
            along.addLine(to: CGPoint(x: vx + CGFloat(i) * w * 0.17, y: h))
        }
        var grid = gc
        grid.clip(to: Path(CGRect(x: 0, y: horizon, width: w, height: ground)))
        grid.stroke(across, with: .color(p.a.opacity(0.55)), lineWidth: 1.2)
        grid.stroke(along, with: .color(p.a.opacity(0.4)), lineWidth: 1)
        // A fade at the horizon so the grid melts into the distance.
        gc.fill(Path(CGRect(x: 0, y: horizon, width: w, height: ground * 0.25)),
                with: .linearGradient(Gradient(colors: [p.bg, p.bg.opacity(0)]), startPoint: CGPoint(x: 0, y: horizon), endPoint: CGPoint(x: 0, y: horizon + ground * 0.25)))
        var line = Path(); line.move(to: CGPoint(x: 0, y: horizon)); line.addLine(to: CGPoint(x: w, y: horizon))
        gc.stroke(line, with: .color(p.a), lineWidth: 1.5)

        guard scene == 0 else { return }
        // The road: it narrows to the vanishing point, with dashes rushing toward you.
        let half = w * 0.36
        var road = Path()
        road.move(to: CGPoint(x: vx, y: horizon))
        road.addLine(to: CGPoint(x: vx + half, y: h))
        road.addLine(to: CGPoint(x: vx - half, y: h))
        road.closeSubpath()
        gc.fill(road, with: .linearGradient(Gradient(colors: [p.bg, RGBA.mix(p.bg, .black, 0.45)]), startPoint: CGPoint(x: 0, y: horizon), endPoint: CGPoint(x: 0, y: h)))
        var edges = Path()
        edges.move(to: CGPoint(x: vx, y: horizon)); edges.addLine(to: CGPoint(x: vx + half, y: h))
        edges.move(to: CGPoint(x: vx, y: horizon)); edges.addLine(to: CGPoint(x: vx - half, y: h))
        gc.stroke(edges, with: .color(p.a.opacity(0.25)), lineWidth: 7)
        gc.stroke(edges, with: .color(p.a), lineWidth: 2)
        var dashes = Path()
        var z = 1.0 - phase * 2
        while z < 40 {
            if z + 0.9 > 0.95 {
                let near = max(z, 0.95), far = z + 0.9
                let y1 = yAt(far), y2 = yAt(near)
                let w1 = 1.5 * (y1 - horizon) / ground * 6, w2 = 1.5 * (y2 - horizon) / ground * 6
                var d = Path()
                d.move(to: CGPoint(x: vx - w1, y: y1)); d.addLine(to: CGPoint(x: vx + w1, y: y1))
                d.addLine(to: CGPoint(x: vx + w2, y: y2)); d.addLine(to: CGPoint(x: vx - w2, y: y2)); d.closeSubpath()
                dashes.addPath(d)
            }
            z += 2
        }
        gc.fill(dashes, with: .color(p.x(1, p.a).opacity(0.9)))
        // Palms going past on both sides.
        for j in 0..<6 {
            let zp = (Double(j) * 3 + 6 - phase * 3).truncatingRemainder(dividingBy: 18) + 1.05
            let y = yAt(zp)
            let side: CGFloat = j % 2 == 0 ? -1 : 1
            let edgeX = vx + side * half * (y - horizon) / ground
            let scale = 1 / zp
            palm(&gc, base: CGPoint(x: edgeX + side * 70 * CGFloat(scale), y: y), height: 300 * CGFloat(scale), lean: Double(side) * 0.18,
                 color: Color.black.opacity(0.85))
        }
        // The car, in the right lane, driving away from you.
        let carY = h - 44 - 1.5 * beat
        let laneX = vx + half * (carY - horizon) / ground * 0.5
        car(&gc, p, center: laneX, bottom: carY, t: t)
    }

    private static func mountains(_ gc: inout GraphicsContext, _ p: WPalette, w: CGFloat, horizon: CGFloat, tall: CGFloat, seed: UInt64) {
        var rng = SeededRNG(seed: seed)
        var hills = Path(), wire = Path()
        for side in [0, 1] {
            var x: CGFloat = side == 0 ? -20 : w * 0.64
            let end: CGFloat = side == 0 ? w * 0.36 : w + 20
            hills.move(to: CGPoint(x: x, y: horizon))
            while x < end {
                let peakX = x + CGFloat.random(in: 26...50, using: &rng)
                let peakY = horizon - CGFloat.random(in: 26...62, using: &rng) * tall
                let nx = min(end, peakX + CGFloat.random(in: 26...50, using: &rng))
                hills.addLine(to: CGPoint(x: peakX, y: peakY))
                hills.addLine(to: CGPoint(x: nx, y: horizon - CGFloat.random(in: 0...10, using: &rng)))
                wire.move(to: CGPoint(x: peakX, y: peakY)); wire.addLine(to: CGPoint(x: (x + peakX) / 2 + 6, y: horizon))
                wire.move(to: CGPoint(x: peakX, y: peakY)); wire.addLine(to: CGPoint(x: (peakX + nx) / 2 - 4, y: horizon))
                x = nx
            }
            hills.addLine(to: CGPoint(x: end, y: horizon))
            hills.closeSubpath()
        }
        gc.fill(hills, with: .color(RGBA.mix(p.b, p.bg, 0.4)))
        gc.stroke(hills, with: .color(p.a.opacity(0.7)), lineWidth: 1.2)
        gc.stroke(wire, with: .color(p.a.opacity(0.3)), lineWidth: 0.8)
    }

    /// A palm tree silhouette. `lean` tips the trunk sideways (-1...1).
    static func palm(_ gc: inout GraphicsContext, base: CGPoint, height: CGFloat, lean: Double, color: Color) {
        guard height > 6 else { return }
        let top = CGPoint(x: base.x + CGFloat(lean) * height * 0.45, y: base.y - height)
        var trunk = Path()
        trunk.move(to: base)
        trunk.addQuadCurve(to: top, control: CGPoint(x: base.x + CGFloat(lean) * height * 0.05, y: base.y - height * 0.55))
        gc.stroke(trunk, with: .color(color), style: StrokeStyle(lineWidth: max(1.5, height * 0.04), lineCap: .round))
        var fronds = Path()
        let len = height * 0.42
        for (i, a) in [-170.0, -140.0, -110.0, -70.0, -40.0, -10.0].enumerated() {
            let ang = (a + lean * 12) * .pi / 180
            let droop = i == 0 || i == 5 ? 0.45 : 0.25
            let tip = CGPoint(x: top.x + len * CGFloat(cos(ang)), y: top.y + len * CGFloat(sin(ang)) + len * CGFloat(droop))
            let mid = CGPoint(x: (top.x + tip.x) / 2, y: (top.y + tip.y) / 2 - len * 0.22)
            let thick = len * 0.12
            fronds.move(to: top)
            fronds.addQuadCurve(to: tip, control: CGPoint(x: mid.x, y: mid.y - thick))
            fronds.addQuadCurve(to: top, control: CGPoint(x: mid.x, y: mid.y + thick))
        }
        gc.fill(fronds, with: .color(color))
        gc.fill(Path(ellipseIn: CGRect(x: top.x - height * 0.03, y: top.y - height * 0.02, width: height * 0.06, height: height * 0.05)), with: .color(color))
    }

    /// A car seen from behind, glowing tail lights and all.
    private static func car(_ gc: inout GraphicsContext, _ p: WPalette, center x: CGFloat, bottom y: CGFloat, t: Double) {
        let body = Color(hex: "#0D0016")
        let light = p.x(0, p.a)
        soft(&gc, CGPoint(x: x, y: y - 14), 70, light, 0.35)
        gc.fill(Path(ellipseIn: CGRect(x: x - 46, y: y - 5, width: 92, height: 12)), with: .color(.black.opacity(0.5)))
        gc.fill(Path(roundedRect: CGRect(x: x - 38, y: y - 8, width: 15, height: 9), cornerRadius: 2), with: .color(.black))
        gc.fill(Path(roundedRect: CGRect(x: x + 23, y: y - 8, width: 15, height: 9), cornerRadius: 2), with: .color(.black))
        var cabin = Path()
        cabin.move(to: CGPoint(x: x - 30, y: y - 27))
        cabin.addLine(to: CGPoint(x: x - 21, y: y - 45))
        cabin.addLine(to: CGPoint(x: x + 21, y: y - 45))
        cabin.addLine(to: CGPoint(x: x + 30, y: y - 27))
        cabin.closeSubpath()
        gc.fill(cabin, with: .color(body))
        var glass = Path()
        glass.move(to: CGPoint(x: x - 24, y: y - 29))
        glass.addLine(to: CGPoint(x: x - 18, y: y - 41))
        glass.addLine(to: CGPoint(x: x + 18, y: y - 41))
        glass.addLine(to: CGPoint(x: x + 24, y: y - 29))
        glass.closeSubpath()
        gc.fill(glass, with: .linearGradient(Gradient(colors: [p.c.opacity(0.55), p.b.opacity(0.3)]), startPoint: CGPoint(x: 0, y: y - 41), endPoint: CGPoint(x: 0, y: y - 29)))
        let shell = Path(roundedRect: CGRect(x: x - 42, y: y - 29, width: 84, height: 24), cornerRadius: 6)
        gc.fill(shell, with: .color(body))
        gc.stroke(shell, with: .color(p.a.opacity(0.45)), lineWidth: 1)
        let lights = [CGRect(x: x - 38, y: y - 23, width: 24, height: 5), CGRect(x: x + 14, y: y - 23, width: 24, height: 5)]
        for r in lights {
            soft(&gc, CGPoint(x: r.midX, y: r.midY), 22, light, 0.55)
            gc.fill(Path(roundedRect: r, cornerRadius: 1.5), with: .color(light))
        }
        gc.fill(Path(roundedRect: CGRect(x: x - 9, y: y - 15, width: 18, height: 7), cornerRadius: 1), with: .color(Color(white: 0.85)))
    }

    // MARK: Lava

    /// Blobs of hot wax rising and sinking. They really merge and split (a blur and a hard edge, the metaball trick),
    /// lit from below. Each slide sends them on new paths.
    static func lava(_ p: WPalette, _ lay: WLay, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        let w = s.width, h = s.height
        soft(&gc, CGPoint(x: w * 0.5, y: h * 1.05), w * 1.1, p.a, 0.5)
        soft(&gc, CGPoint(x: w * 0.5, y: -h * 0.05), w * 0.7, p.b, 0.18)
        var blobs: [CGRect] = []
        for i in 0..<7 {
            let k = Double(i)
            let period = 30 + 18 * lay.r(i + 30)
            let ph = (t / period + lay.r(i + 1)).truncatingRemainder(dividingBy: 1)
            let rise = 0.5 - 0.5 * cos(ph * 2 * .pi)
            let y = h * (1.02 - 1.04 * rise)
            let x = w * (0.14 + 0.72 * lay.r(i + 10)) + 22 * sin(t * 0.19 + k * 1.7)
            let r = w * (0.1 + 0.08 * lay.r(i + 20)) * (1 + 0.07 * sin(t * 0.45 + k))
            blobs.append(CGRect(x: x - r, y: y - r * 1.12, width: r * 2, height: r * 2.24))
        }
        blobs.append(CGRect(x: w * 0.5 - w * 0.62, y: h - w * 0.16, width: w * 1.24, height: w * 0.6))
        blobs.append(CGRect(x: w * 0.5 - w * 0.5, y: -w * 0.42, width: w, height: w * 0.56))
        gc.drawLayer { outer in
            outer.drawLayer { goo in
                goo.addFilter(.alphaThreshold(min: 0.5, color: .white))
                goo.addFilter(.blur(radius: 18))
                goo.drawLayer { shapes in
                    for b in blobs { shapes.fill(Path(ellipseIn: b), with: .color(.white)) }
                }
            }
            outer.blendMode = .sourceIn
            outer.fill(Path(CGRect(origin: .zero, size: s)),
                       with: .linearGradient(Gradient(colors: [p.b, p.a, p.c]), startPoint: CGPoint(x: w * 0.2, y: 0), endPoint: CGPoint(x: w * 0.8, y: h)))
        }
        // A soft shine on the top of each blob.
        for b in blobs.prefix(7) {
            soft(&gc, CGPoint(x: b.midX - b.width * 0.15, y: b.minY + b.height * 0.3), b.width * 0.3, .white, 0.12)
        }
    }

    // MARK: Poster

    // A strict grid, a big accent block placed per slide, and a ticker along the bottom.
    static func poster(_ p: WPalette, _ lay: WLay, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        let cols = 4 + Int(lay.r(1) * 3)
        var grid = Path()
        for i in 0...cols {
            let x = s.width * CGFloat(i) / CGFloat(cols)
            grid.move(to: CGPoint(x: x, y: 0)); grid.addLine(to: CGPoint(x: x, y: s.height))
        }
        gc.stroke(grid, with: .color(p.ink.opacity(0.08)), lineWidth: 1)
        let colW = s.width / CGFloat(cols)
        let bx = colW * CGFloat(Int(lay.r(2) * Double(cols - 1)))
        let by = s.height * (0.06 + 0.1 * lay.r(3))
        gc.fill(Path(CGRect(x: bx, y: by + 30, width: colW * (1 + CGFloat(Int(lay.r(4) * 2))), height: 10)), with: .color(p.a))
        gc.fill(Path(ellipseIn: CGRect(x: s.width - colW * 0.9, y: s.height * (0.15 + 0.5 * lay.r(5)), width: colW * 0.6, height: colW * 0.6)), with: .color(p.a.opacity(0.9)))
        let barY = s.height - 58
        gc.fill(Path(CGRect(x: 0, y: barY, width: s.width, height: 44)), with: .color(p.ink))
        let text = Text("TUNES WRAPPED — PLAY IT LOUD — TUNES WRAPPED — PLAY IT LOUD — ")
            .font(WrappedFonts.font(.anton, size: 24)).foregroundStyle(p.bg)
        let resolved = gc.resolve(text)
        let w = max(1, resolved.measure(in: CGSize(width: 10_000, height: 60)).width)
        let off = CGFloat((t * 40).truncatingRemainder(dividingBy: Double(w)))
        gc.draw(resolved, at: CGPoint(x: -off, y: barY + 22), anchor: .leading)
        gc.draw(resolved, at: CGPoint(x: -off + w, y: barY + 22), anchor: .leading)
    }

    // MARK: Arcade

    // A pixel starfield drifting down, and (scene 0) a pixel equalizer along the bottom.
    static func arcade(_ p: WPalette, _ lay: WLay, _ scene: Int, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, _ beat: Double) {
        var near = Path(), far = Path()
        var rng = SeededRNG(seed: 3)
        for i in 0..<48 {
            let x = (Double.random(in: 0...1, using: &rng) * s.width / 4).rounded() * 4
            let y0 = Double.random(in: 0...1, using: &rng) * s.height
            let speed = i % 3 == 0 ? 26.0 : 9.0
            let y = ((y0 + t * speed).truncatingRemainder(dividingBy: Double(s.height)) / 4).rounded() * 4
            if i % 3 == 0 { near.addRect(CGRect(x: x, y: y, width: 4, height: 4)) } else { far.addRect(CGRect(x: x, y: y, width: 2, height: 2)) }
        }
        gc.fill(far, with: .color(p.ink.opacity(0.35)))
        gc.fill(near, with: .color(p.a.opacity(0.55)))
        guard scene == 0 else { return }
        let bars = 12 + Int(lay.r(2) * 6) * 2
        let bw = ((s.width - 48) / CGFloat(bars)).rounded(.down)
        var low = Path(), mid = Path(), high = Path()
        for i in 0..<bars {
            let k = Double(i)
            let level = 0.25 + 0.55 * abs(sin(t * (1.6 + k.truncatingRemainder(dividingBy: 4) * 0.4) + k * 0.7)) + 0.25 * beat
            let blocks = Int(min(1, level) * 14)
            for b in 0..<blocks {
                let rect = CGRect(x: 24 + CGFloat(i) * bw, y: s.height - 54 - CGFloat(b) * 8, width: bw - 4, height: 6)
                if b > 11 { high.addRect(rect) } else if b > 8 { mid.addRect(rect) } else { low.addRect(rect) }
            }
        }
        gc.fill(low, with: .color(p.a)); gc.fill(mid, with: .color(p.b)); gc.fill(high, with: .color(p.c))
    }

    // MARK: Collage

    // Torn paper shapes, tape and a sticker, swaying gently; each slide shuffles where they're stuck.
    static func collage(_ p: WPalette, _ lay: WLay, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        paper(p, &gc, s, specks: 300)
        func torn(_ rect: CGRect, seed: UInt64) -> Path {
            var rng = SeededRNG(seed: seed)
            var path = Path()
            let n = 20
            for i in 0...n {
                let x = rect.minX + rect.width * CGFloat(i) / CGFloat(n)
                let pt = CGPoint(x: x, y: rect.minY + CGFloat.random(in: 0...10, using: &rng))
                if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
            }
            for i in stride(from: n, through: 0, by: -1) {
                let x = rect.minX + rect.width * CGFloat(i) / CGFloat(n)
                path.addLine(to: CGPoint(x: x, y: rect.maxY - CGFloat.random(in: 0...10, using: &rng)))
            }
            path.closeSubpath()
            return path
        }
        var a = gc
        a.translateBy(x: s.width * (0.15 + 0.3 * lay.r(1)), y: s.height * (0.15 + 0.08 * lay.r(2)))
        a.rotate(by: .degrees(-14 + 20 * lay.r(3) + 2 * sin(t * 0.8)))
        a.fill(torn(CGRect(x: -140, y: -110, width: 260, height: 210), seed: 1), with: .color(p.a))
        var b = gc
        b.translateBy(x: s.width * (0.55 + 0.3 * lay.r(4)), y: s.height * (0.18 + 0.1 * lay.r(5)))
        b.rotate(by: .degrees(-6 + 20 * lay.r(6) + 2 * sin(t * 0.7 + 1)))
        b.fill(torn(CGRect(x: -115, y: -90, width: 220, height: 175), seed: 2), with: .color(p.b))
        var tape = gc
        tape.translateBy(x: s.width * (0.3 + 0.4 * lay.r(7)), y: s.height * 0.1)
        tape.rotate(by: .degrees(-25 + 30 * lay.r(8)))
        tape.fill(Path(CGRect(x: -55, y: -15, width: 110, height: 30)), with: .color(Color(hex: "#FFFAEB").opacity(0.72)))
        let sticker = CGPoint(x: s.width * (0.15 + 0.7 * lay.r(9)), y: s.height * (0.08 + 0.12 * lay.r(10)))
        let pulse = 1 + 0.05 * sin(t * 2.4)
        let r = 48 * pulse
        gc.fill(Path(ellipseIn: CGRect(x: sticker.x - r, y: sticker.y - r, width: r * 2, height: r * 2)), with: .color(p.ink))
        var st = gc
        st.translateBy(x: sticker.x, y: sticker.y)
        st.rotate(by: .degrees(-10 + 30 * lay.r(11)))
        st.draw(Text("Wrapped!").font(WrappedFonts.font(.caveat, size: 26, weight: 600)).foregroundStyle(p.bg), at: .zero)
        scrim(p, &gc, s, from: s.height * 0.3, to: s.height * 0.35)
    }
}

// MARK: - Listening places

/// Where your music sounds like it's playing: picked from your moods, genres and listening hours.
enum ListeningPlace: String, CaseIterable {
    case platform, rooftop, club, roadTrip, cafe, neonCity, field, bedroom, bonfire, cityWalk

    var title: String {
        switch self {
        case .platform: "A rainy platform after midnight"
        case .rooftop: "A rooftop at golden hour"
        case .club: "A sweaty basement club"
        case .roadTrip: "The backseat on a long road trip"
        case .cafe: "A quiet café on a Sunday morning"
        case .neonCity: "Neon streets at 3 a.m."
        case .field: "An open field with no signal"
        case .bedroom: "Your room, lights off"
        case .bonfire: "A beach bonfire in summer"
        case .cityWalk: "Main character walk through the city"
        }
    }

    var line: String {
        switch self {
        case .platform: "Late nights, moody beats, a little drama."
        case .rooftop: "Warm, bright and easy. The sun's going down and nobody's in a hurry."
        case .club: "Loud, fast and close to the speakers."
        case .roadTrip: "Windows down, the same songs on repeat, miles going by."
        case .cafe: "Slow mornings, soft sounds, a second coffee."
        case .neonCity: "Heavy beats and bright lights after everyone else went home."
        case .field: "Calm and open, just you and the sky."
        case .bedroom: "Headphones on, feelings up."
        case .bonfire: "Sandy feet, sing-alongs and sparks."
        case .cityWalk: "Big energy on a regular day. You're the main character."
        }
    }
}

enum PlacePainter {
    static func paint(_ place: ListeningPlace, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        switch place {
        case .platform: platform(&gc, s, t)
        case .rooftop: sunsetScene(&gc, s, t, sky: ["#1E1B4B", "#9D174D", "#F97316", "#FDBA74"], buildings: true, water: false)
        case .club: club(&gc, s, t)
        case .roadTrip: road(&gc, s, t)
        case .cafe: cafe(&gc, s, t)
        case .neonCity: neon(&gc, s, t)
        case .field: field(&gc, s, t)
        case .bedroom: bedroom(&gc, s, t)
        case .bonfire: bonfire(&gc, s, t)
        case .cityWalk: sunsetScene(&gc, s, t, sky: ["#38BDF8", "#7DD3FC", "#BAE6FD", "#E0F2FE"], buildings: true, water: false, day: true)
        }
        // Fade into the text area at the bottom.
        gc.fill(Path(CGRect(x: 0, y: s.height * 0.42, width: s.width, height: s.height * 0.58)),
                with: .linearGradient(Gradient(colors: [Color(hex: "#070B19").opacity(0), Color(hex: "#070B19")]),
                                      startPoint: CGPoint(x: 0, y: s.height * 0.42), endPoint: CGPoint(x: 0, y: s.height * 0.62)))
    }

    private static func sky(_ gc: inout GraphicsContext, _ s: CGSize, _ hexes: [String], to y: CGFloat) {
        gc.fill(Path(CGRect(x: 0, y: 0, width: s.width, height: y)),
                with: .linearGradient(Gradient(colors: hexes.map { Color(hex: $0) }), startPoint: .zero, endPoint: CGPoint(x: 0, y: y)))
    }

    private static func rain(_ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, count: Int, color: Color) {
        var rng = SeededRNG(seed: 4)
        for _ in 0..<count {
            let x0 = Double.random(in: 0...1, using: &rng) * (s.width + 60)
            let sp = Double.random(in: 0.6...1.1, using: &rng)
            let off = Double.random(in: 0...1, using: &rng)
            let y = (off + t * sp).truncatingRemainder(dividingBy: 1) * s.height * 0.62 - 20
            var l = Path(); l.move(to: CGPoint(x: x0 - y * 0.2, y: y)); l.addLine(to: CGPoint(x: x0 - y * 0.2 - 6, y: y + 24))
            gc.stroke(l, with: .color(color.opacity(Double.random(in: 0.15...0.45, using: &rng))), lineWidth: 1.2)
        }
    }

    private static func stars(_ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, to y: CGFloat, count: Int) {
        var rng = SeededRNG(seed: 12)
        for i in 0..<count {
            let x = Double.random(in: 0...1, using: &rng) * s.width
            let yy = Double.random(in: 0...1, using: &rng) * y
            let tw = 0.4 + 0.6 * abs(sin(t * 1.3 + Double(i)))
            gc.fill(Path(ellipseIn: CGRect(x: x, y: yy, width: 1.8, height: 1.8)), with: .color(.white.opacity(tw)))
        }
    }

    private static func glow(_ gc: inout GraphicsContext, _ c: CGPoint, _ r: CGFloat, _ color: Color, _ a: Double) {
        gc.fill(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)),
                with: .radialGradient(Gradient(colors: [color.opacity(a), .clear]), center: c, startRadius: 0, endRadius: r))
    }

    static func platform(_ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        let h = s.height
        sky(&gc, s, ["#0B1230", "#1E2A5A"], to: h * 0.56)
        // Train sliding by.
        let trainX = ((t * 18).truncatingRemainder(dividingBy: Double(s.width) + 400)) - 200
        gc.fill(Path(CGRect(x: 0, y: h * 0.27, width: s.width, height: h * 0.09)), with: .color(Color(hex: "#111827")))
        for i in 0..<8 {
            let x = trainX + Double(i) * 52
            if x > -40 && x < s.width + 40 {
                gc.fill(Path(roundedRect: CGRect(x: x, y: h * 0.295, width: 36, height: h * 0.028), cornerRadius: 3), with: .color(Color(hex: "#FDE68A").opacity(0.6)))
            }
        }
        for lx in [0.18, 0.54, 0.9] {
            let x = s.width * lx
            var pole = Path(); pole.move(to: CGPoint(x: x, y: h * 0.36)); pole.addLine(to: CGPoint(x: x, y: h * 0.56))
            gc.stroke(pole, with: .color(Color(hex: "#0F172A")), lineWidth: 5)
            glow(&gc, CGPoint(x: x, y: h * 0.36), 50, Color(hex: "#FDE68A"), 0.45 + 0.05 * sin(t * 3 + lx * 9))
            gc.fill(Path(ellipseIn: CGRect(x: x - 6, y: h * 0.36 - 6, width: 12, height: 12)), with: .color(Color(hex: "#FDE68A")))
            glow(&gc, CGPoint(x: x, y: h * 0.62), 40, Color(hex: "#FDE68A"), 0.18)
        }
        gc.fill(Path(CGRect(x: 0, y: h * 0.56, width: s.width, height: 6)), with: .color(Color(hex: "#FACC15").opacity(0.8)))
        rain(&gc, s, t, count: 80, color: Color(hex: "#BAE6FD"))
    }

    static func sunsetScene(_ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, sky hexes: [String], buildings: Bool, water: Bool, day: Bool = false) {
        let h = s.height
        sky(&gc, s, hexes, to: h * 0.6)
        let sunY = h * (day ? 0.14 : 0.42)
        glow(&gc, CGPoint(x: s.width * 0.62, y: sunY), 140, Color(hex: day ? "#FFFFFF" : "#FDE68A"), 0.55)
        gc.fill(Path(ellipseIn: CGRect(x: s.width * 0.62 - 34, y: sunY - 34, width: 68, height: 68)), with: .color(Color(hex: day ? "#FEF9C3" : "#FDBA74")))
        if day {
            for i in 0..<3 {
                let cx = (Double(i) * 160 + t * 8).truncatingRemainder(dividingBy: Double(s.width) + 160) - 80
                let cy = h * (0.08 + 0.06 * Double(i))
                for (dx, r) in [(0.0, 22.0), (22.0, 28.0), (48.0, 20.0)] {
                    gc.fill(Path(ellipseIn: CGRect(x: cx + dx - r, y: cy - r * 0.7, width: r * 2, height: r * 1.4)), with: .color(.white.opacity(0.85)))
                }
            }
        }
        if buildings {
            var rng = SeededRNG(seed: day ? 31 : 21)
            var x: CGFloat = -10
            while x < s.width {
                let w = CGFloat.random(in: 34...70, using: &rng)
                let bh = CGFloat.random(in: 0.12...0.3, using: &rng) * h
                let top = h * 0.6 - bh
                gc.fill(Path(CGRect(x: x, y: top, width: w, height: bh)), with: .color(Color(hex: day ? "#334155" : "#1E1B2E")))
                var wy = top + 10
                while wy < h * 0.58 {
                    var wx = x + 6
                    while wx < x + w - 8 {
                        if Bool.random(using: &rng) {
                            let on = day ? 0.25 : 0.55 + 0.35 * sin(t * 0.7 + Double(wx + wy))
                            gc.fill(Path(CGRect(x: wx, y: wy, width: 5, height: 7)), with: .color(Color(hex: day ? "#E0F2FE" : "#FDE68A").opacity(on)))
                        }
                        wx += 10
                    }
                    wy += 14
                }
                x += w + 2
            }
        }
        gc.fill(Path(CGRect(x: 0, y: h * 0.6, width: s.width, height: h * 0.4)), with: .color(Color(hex: day ? "#1E293B" : "#120A1E")))
    }

    static func club(_ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        let h = s.height
        gc.fill(Path(CGRect(origin: .zero, size: s)), with: .color(Color(hex: "#0A0414")))
        let cols = ["#F0ABFC", "#22D3EE", "#A3E635", "#F43F5E"]
        for i in 0..<4 {
            var g = gc
            g.translateBy(x: s.width * (0.15 + 0.23 * Double(i)), y: 0)
            g.rotate(by: .radians(0.5 * sin(t * (0.9 + Double(i) * 0.2) + Double(i))))
            var beam = Path()
            beam.move(to: .zero)
            beam.addLine(to: CGPoint(x: -60, y: h * 0.62))
            beam.addLine(to: CGPoint(x: 60, y: h * 0.62))
            beam.closeSubpath()
            g.fill(beam, with: .linearGradient(Gradient(colors: [Color(hex: cols[i]).opacity(0.7), .clear]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h * 0.62)))
        }
        // Disco ball.
        let bc = CGPoint(x: s.width / 2, y: h * 0.12)
        gc.fill(Path(ellipseIn: CGRect(x: bc.x - 30, y: bc.y - 30, width: 60, height: 60)), with: .color(Color(white: 0.75)))
        for i in 0..<6 {
            var l = Path(); l.move(to: CGPoint(x: bc.x - 30, y: bc.y - 25 + Double(i) * 10)); l.addLine(to: CGPoint(x: bc.x + 30, y: bc.y - 25 + Double(i) * 10))
            gc.stroke(l, with: .color(.black.opacity(0.25)), lineWidth: 1)
        }
        // Crowd silhouettes bouncing.
        var rng = SeededRNG(seed: 7)
        for i in 0..<14 {
            let x = Double(i) / 13 * s.width
            let bob = 6 * abs(sin(t * 4 + Double(i)))
            let r = CGFloat.random(in: 16...22, using: &rng)
            let y = h * 0.54 - bob
            gc.fill(Path(ellipseIn: CGRect(x: x - r * 0.6, y: y - r * 2.2, width: r * 1.2, height: r * 1.2)), with: .color(.black))
            gc.fill(Path(roundedRect: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 3), cornerRadius: r), with: .color(.black))
        }
    }

    static func road(_ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        let h = s.height
        sky(&gc, s, ["#0EA5E9", "#7DD3FC", "#FDE68A"], to: h * 0.42)
        // Hills.
        for (i, hex) in ["#65A30D", "#3F6212"].enumerated() {
            var hill = Path()
            hill.move(to: CGPoint(x: 0, y: h * 0.42))
            var x: CGFloat = 0
            while x <= s.width {
                hill.addLine(to: CGPoint(x: x, y: h * (0.36 + 0.03 * Double(i)) - 18 * sin(x / 70 + Double(i) * 2 + t * 0.1 * Double(i + 1))))
                x += 10
            }
            hill.addLine(to: CGPoint(x: s.width, y: h * 0.42)); hill.closeSubpath()
            gc.fill(hill, with: .color(Color(hex: hex)))
        }
        gc.fill(Path(CGRect(x: 0, y: h * 0.42, width: s.width, height: h * 0.58)), with: .color(Color(hex: "#374151")))
        // Road lines rushing.
        let phase = (t * 1.2).truncatingRemainder(dividingBy: 1)
        for i in 0..<8 {
            let z = (Double(i) + phase) / 8
            let y = h * 0.42 + h * 0.3 * z * z
            let w = 4 + 14 * z
            gc.fill(Path(CGRect(x: s.width / 2 - w / 2, y: y, width: w, height: 6 + 22 * z)), with: .color(Color(hex: "#FDE047")))
        }
        // Inside the car: dashboard and window frame.
        gc.fill(Path(CGRect(x: 0, y: h * 0.56, width: s.width, height: h * 0.44)), with: .color(Color(hex: "#0F0F14")))
        var frame = Path(); frame.addRoundedRect(in: CGRect(x: -20, y: h * 0.05, width: s.width + 40, height: h * 0.55), cornerSize: CGSize(width: 60, height: 60))
        gc.stroke(frame, with: .color(Color(hex: "#0F0F14")), lineWidth: 26)
    }

    static func cafe(_ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        let h = s.height
        gc.fill(Path(CGRect(origin: .zero, size: s)), with: .color(Color(hex: "#3B2A20")))
        // Window with soft morning light.
        let win = CGRect(x: s.width * 0.12, y: h * 0.07, width: s.width * 0.76, height: h * 0.32)
        gc.fill(Path(roundedRect: win, cornerRadius: 10), with: .linearGradient(Gradient(colors: [Color(hex: "#FEF3C7"), Color(hex: "#FDBA74")]), startPoint: CGPoint(x: 0, y: win.minY), endPoint: CGPoint(x: 0, y: win.maxY)))
        var bars = Path(); bars.move(to: CGPoint(x: win.midX, y: win.minY)); bars.addLine(to: CGPoint(x: win.midX, y: win.maxY))
        bars.move(to: CGPoint(x: win.minX, y: win.midY)); bars.addLine(to: CGPoint(x: win.maxX, y: win.midY))
        gc.stroke(bars, with: .color(Color(hex: "#3B2A20")), lineWidth: 8)
        // Table and cup with steam.
        gc.fill(Path(CGRect(x: 0, y: h * 0.47, width: s.width, height: 14)), with: .color(Color(hex: "#7C4A2D")))
        let cup = CGRect(x: s.width / 2 - 34, y: h * 0.4, width: 68, height: h * 0.07)
        gc.fill(Path(roundedRect: cup, cornerRadius: 12), with: .color(Color(hex: "#F5F5F4")))
        gc.stroke(Path(ellipseIn: CGRect(x: cup.maxX - 8, y: cup.minY + 10, width: 24, height: 24)), with: .color(Color(hex: "#F5F5F4")), lineWidth: 6)
        for i in 0..<3 {
            var steam = Path()
            let x0 = cup.minX + 18 + Double(i) * 16
            steam.move(to: CGPoint(x: x0, y: cup.minY - 6))
            for k in 1...6 {
                let y = cup.minY - 6 - Double(k) * 10
                steam.addLine(to: CGPoint(x: x0 + 5 * sin(t * 2 + Double(k) + Double(i)), y: y))
            }
            gc.stroke(steam, with: .color(.white.opacity(0.35)), lineWidth: 2.5)
        }
        // Light rays.
        for i in 0..<3 {
            var ray = Path()
            ray.move(to: CGPoint(x: win.minX + 40 + Double(i) * 90, y: win.maxY))
            ray.addLine(to: CGPoint(x: win.minX + Double(i) * 90 - 30, y: h * 0.47))
            ray.addLine(to: CGPoint(x: win.minX + Double(i) * 90 + 30, y: h * 0.47))
            ray.addLine(to: CGPoint(x: win.minX + 80 + Double(i) * 90, y: win.maxY))
            gc.fill(ray, with: .color(Color(hex: "#FEF3C7").opacity(0.07 + 0.03 * sin(t + Double(i)))))
        }
    }

    static func neon(_ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        let h = s.height
        sky(&gc, s, ["#05010F", "#1E0B3A"], to: h * 0.6)
        var rng = SeededRNG(seed: 51)
        var x: CGFloat = -8
        while x < s.width {
            let w = CGFloat.random(in: 40...80, using: &rng)
            let bh = CGFloat.random(in: 0.2...0.45, using: &rng) * h
            gc.fill(Path(CGRect(x: x, y: h * 0.6 - bh, width: w, height: bh)), with: .color(Color(hex: "#0B0618")))
            x += w + 3
        }
        let signs: [(CGFloat, CGFloat, String)] = [(0.2, 0.25, "#F0ABFC"), (0.64, 0.2, "#22D3EE"), (0.42, 0.38, "#F43F5E")]
        for (i, sign) in signs.enumerated() {
            let flicker = (sin(t * 7 + Double(i) * 3) > -0.9) ? 1.0 : 0.3
            let r = CGRect(x: s.width * sign.0, y: h * sign.1, width: 92, height: 30)
            glow(&gc, CGPoint(x: r.midX, y: r.midY), 70, Color(hex: sign.2), 0.4 * flicker)
            gc.stroke(Path(roundedRect: r, cornerRadius: 8), with: .color(Color(hex: sign.2).opacity(flicker)), lineWidth: 3)
        }
        // Wet street reflections.
        gc.fill(Path(CGRect(x: 0, y: h * 0.6, width: s.width, height: h * 0.4)), with: .color(Color(hex: "#05010F")))
        for (i, sign) in signs.enumerated() {
            gc.fill(Path(CGRect(x: s.width * sign.0 + 20, y: h * 0.62, width: 52, height: 80)),
                    with: .linearGradient(Gradient(colors: [Color(hex: sign.2).opacity(0.25 + 0.05 * sin(t * 2 + Double(i))), .clear]), startPoint: CGPoint(x: 0, y: h * 0.62), endPoint: CGPoint(x: 0, y: h * 0.62 + 80)))
        }
    }

    static func field(_ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        let h = s.height
        sky(&gc, s, ["#0F172A", "#1E3A8A", "#6366F1"], to: h * 0.5)
        stars(&gc, s, t, to: h * 0.38, count: 70)
        gc.fill(Path(CGRect(x: 0, y: h * 0.5, width: s.width, height: h * 0.5)), with: .color(Color(hex: "#14291A")))
        var rng = SeededRNG(seed: 3)
        for _ in 0..<90 {
            let x = Double.random(in: 0...1, using: &rng) * s.width
            let base = h * Double.random(in: 0.5...0.66, using: &rng)
            let len = Double.random(in: 10...26, using: &rng)
            let sway = 5 * sin(t * 1.5 + x / 30)
            var blade = Path(); blade.move(to: CGPoint(x: x, y: base)); blade.addQuadCurve(to: CGPoint(x: x + sway, y: base - len), control: CGPoint(x: x, y: base - len * 0.5))
            gc.stroke(blade, with: .color(Color(hex: "#4D7C0F").opacity(0.8)), lineWidth: 1.5)
        }
        // Fireflies.
        for i in 0..<16 {
            let k = Double(i)
            let x = s.width * (0.5 + 0.45 * sin(t * 0.3 + k * 2.1))
            let y = h * (0.52 + 0.08 * cos(t * 0.4 + k * 1.3))
            glow(&gc, CGPoint(x: x, y: y), 10, Color(hex: "#FDE68A"), 0.5 + 0.5 * sin(t * 3 + k))
        }
    }

    static func bedroom(_ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        let h = s.height
        gc.fill(Path(CGRect(origin: .zero, size: s)), with: .color(Color(hex: "#0B0A1A")))
        let win = CGRect(x: s.width * 0.55, y: h * 0.08, width: s.width * 0.34, height: h * 0.22)
        gc.fill(Path(roundedRect: win, cornerRadius: 6), with: .color(Color(hex: "#1E3A8A")))
        gc.fill(Path(ellipseIn: CGRect(x: win.midX + 8, y: win.minY + 18, width: 26, height: 26)), with: .color(Color(hex: "#F1F5F9")))
        gc.fill(Path(ellipseIn: CGRect(x: win.midX + 16, y: win.minY + 14, width: 26, height: 26)), with: .color(Color(hex: "#1E3A8A")))
        // Fairy lights along the wall.
        for i in 0..<12 {
            let x = Double(i) / 11 * s.width
            let y = h * 0.06 + 18 * sin(Double(i) * 0.9)
            glow(&gc, CGPoint(x: x, y: y), 12, Color(hex: "#FDE68A"), 0.5 + 0.3 * sin(t * 1.5 + Double(i)))
        }
        // Bed and a phone glowing.
        gc.fill(Path(roundedRect: CGRect(x: -20, y: h * 0.42, width: s.width * 0.8, height: h * 0.2), cornerRadius: 24), with: .color(Color(hex: "#1E1B4B")))
        gc.fill(Path(roundedRect: CGRect(x: 10, y: h * 0.39, width: 90, height: 40), cornerRadius: 14), with: .color(Color(hex: "#312E81")))
        glow(&gc, CGPoint(x: s.width * 0.45, y: h * 0.44), 60, Color(hex: "#A5B4FC"), 0.35 + 0.05 * sin(t * 2))
    }

    static func bonfire(_ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        let h = s.height
        sky(&gc, s, ["#0C0A2A", "#3B1D5A", "#9D174D"], to: h * 0.4)
        stars(&gc, s, t, to: h * 0.3, count: 40)
        gc.fill(Path(CGRect(x: 0, y: h * 0.33, width: s.width, height: h * 0.08)), with: .color(Color(hex: "#1E3A8A")))
        gc.fill(Path(CGRect(x: 0, y: h * 0.41, width: s.width, height: h * 0.59)), with: .color(Color(hex: "#78532A")))
        let fc = CGPoint(x: s.width / 2, y: h * 0.52)
        glow(&gc, fc, 160, Color(hex: "#F97316"), 0.4 + 0.08 * sin(t * 6))
        for i in 0..<5 {
            let k = Double(i)
            var flame = Path()
            let fh = 60 + 20 * sin(t * 5 + k * 1.7)
            let fx = fc.x + (k - 2) * 12
            flame.move(to: CGPoint(x: fx, y: fc.y - fh))
            flame.addQuadCurve(to: CGPoint(x: fx + 16, y: fc.y), control: CGPoint(x: fx + 22, y: fc.y - fh * 0.4))
            flame.addLine(to: CGPoint(x: fx - 16, y: fc.y))
            flame.addQuadCurve(to: CGPoint(x: fx, y: fc.y - fh), control: CGPoint(x: fx - 22, y: fc.y - fh * 0.4))
            gc.fill(flame, with: .color(Color(hex: i % 2 == 0 ? "#FB923C" : "#FDE047").opacity(0.85)))
        }
        // Sparks.
        for i in 0..<14 {
            let k = Double(i)
            let life = (t * 0.6 + k * 0.13).truncatingRemainder(dividingBy: 1)
            let x = fc.x + 40 * sin(k * 2.7 + life * 3)
            let y = fc.y - 60 - life * h * 0.3
            gc.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 3, height: 3)), with: .color(Color(hex: "#FDE047").opacity(1 - life)))
        }
    }
}
