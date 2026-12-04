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
    // General
    case topo, classic, aurora, editorial, shapes, waves, dots, stripes
    // Stylized
    case vinyl, riso, drive, lava, poster, arcade, collage

    var id: String { rawValue }

    var title: String {
        switch self {
        case .topo: "Topo"
        case .classic: "Classic"
        case .aurora: "Aurora"
        case .editorial: "Editorial"
        case .shapes: "Shapes"
        case .waves: "Waves"
        case .dots: "Dots"
        case .stripes: "Stripes"
        case .vinyl: "Vinyl"
        case .riso: "Riso print"
        case .drive: "Night Drive"
        case .lava: "Lava glass"
        case .poster: "Poster"
        case .arcade: "Arcade"
        case .collage: "Collage"
        }
    }

    var blurb: String {
        switch self {
        case .topo: "Contour lines that move with the beat"
        case .classic: "Soft floating color"
        case .aurora: "Ribbons of light"
        case .editorial: "Clean, magazine-style"
        case .shapes: "Bold, playful shapes"
        case .waves: "Rolling waves"
        case .dots: "Dots rippling on the beat"
        case .stripes: "Sliding color bands"
        case .vinyl: "A spinning record"
        case .riso: "Two-color printed zine"
        case .drive: "Neon synthwave road"
        case .lava: "Liquid behind frosted glass"
        case .poster: "Swiss poster, huge numbers"
        case .arcade: "8-bit pixels and scanlines"
        case .collage: "Torn paper, tape and stickers"
        }
    }

    var isGeneral: Bool {
        switch self {
        case .topo, .classic, .aurora, .editorial, .shapes, .waves, .dots, .stripes: true
        default: false
        }
    }

    /// Light backgrounds (dark text) in their usual variations.
    var isLight: Bool {
        switch self {
        case .editorial, .shapes, .riso, .poster, .collage: true
        default: false
        }
    }

    /// Where slide text starts, so it sits below the artwork in themes that draw something big at the top.
    var contentTop: CGFloat {
        switch self {
        case .shapes: 280
        case .collage: 270
        case .stripes: 250
        case .vinyl: 290
        case .lava: 112
        default: 70
        }
    }

    /// Room kept free at the bottom (Arcade's equalizer, Poster's ticker).
    var contentBottom: CGFloat {
        switch self {
        case .arcade: 170
        case .poster: 76
        case .drive: 236
        case .waves: 200
        default: 40
        }
    }

    var type: WType {
        switch self {
        case .topo: WType(display: .interTight, displayWeight: 900, kicker: .interTight, body: .interTight)
        case .classic: WType(display: .systemRounded, displayWeight: 900, tracking: 0, kicker: .system, kickerWeight: 800, body: .system, bodyWeight: 600)
        case .aurora: WType(display: .outfit, displayWeight: 800, kicker: .outfit, kickerWeight: 600, body: .outfit, bodyWeight: 400)
        case .editorial: WType(display: .fraunces, displayWeight: 400, displayScale: 1.08, tracking: -1, kicker: .interTight, kickerWeight: 600, kickerSize: 12, body: .interTight, bodyWeight: 400)
        case .shapes: WType(display: .jakarta, displayWeight: 800, kicker: .jakarta, body: .jakarta)
        case .waves: WType(display: .manrope, displayWeight: 800, kicker: .manrope, body: .manrope)
        case .dots: WType(display: .dmSans, displayWeight: 800, kicker: .dmSans, body: .dmSans, bodyWeight: 400)
        case .stripes: WType(display: .sora, displayWeight: 800, kicker: .sora, kickerWeight: 600, body: .sora, bodyWeight: 400)
        case .vinyl: WType(display: .spaceGrotesk, displayWeight: 700, tracking: -1.5, kicker: .spaceMonoBold, kickerSize: 12, body: .spaceGrotesk, bodyWeight: 400)
        case .riso: WType(display: .bricolage, displayWeight: 800, displayScale: 1.06, tracking: -1.5, kicker: .dmMono, kickerWeight: 400, kickerSize: 12, body: .dmMono, bodyWeight: 400, bodyScale: 0.92)
        case .drive: WType(display: .orbitron, displayWeight: 900, displayScale: 0.78, uppercase: true, tracking: 1, kicker: .orbitron, kickerWeight: 500, kickerSize: 11, body: .sora, bodyWeight: 400)
        case .lava: WType(display: .instrumentSerifItalic, displayWeight: 400, displayScale: 1.15, tracking: 0, kicker: .manrope, kickerWeight: 600, kickerSize: 12, body: .manrope, bodyWeight: 500)
        case .poster: WType(display: .anton, displayWeight: 400, displayScale: 1.1, uppercase: true, tracking: 0, kicker: .spaceMono, kickerWeight: 400, kickerSize: 11, body: .spaceMono, bodyWeight: 400, bodyScale: 0.88)
        case .arcade: WType(display: .pressStart, displayWeight: 400, displayScale: 0.5, uppercase: true, tracking: 0, kicker: .pressStart, kickerWeight: 400, kickerSize: 9, body: .vt323, bodyWeight: 400, bodyScale: 1.35)
        case .collage: WType(display: .fraunces, displayWeight: 800, tracking: -0.8, kicker: .courierPrime, kickerWeight: 400, kickerSize: 12, body: .courierPrime, bodyWeight: 400, bodyScale: 0.95, note: .caveat)
        }
    }

    var variations: [WPalette] {
        switch self {
        case .topo: [
            WPalette("#120E1F", "#FDBA74", "#F97316", ink: "#FFF7ED"),
            WPalette("#0B3B2E", "#A7F3D0", "#34D399", ink: "#ECFDF5"),
            WPalette("#2A0A1A", "#F9A8D4", "#EC4899", ink: "#FDF2F8"),
            WPalette("#1E1B4B", "#C4B5FD", "#8B5CF6", ink: "#F5F3FF"),
            WPalette("#1C1917", "#FDE047", "#EAB308", ink: "#FEFCE8"),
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
            WPalette("#060B1A", "#22D3EE", "#A3E635", "#818CF8", ink: "#FFFFFF"),
            WPalette("#0D0620", "#A78BFA", "#F472B6", "#60A5FA", ink: "#FFFFFF"),
            WPalette("#140A06", "#FB923C", "#FDE047", "#F472B6", ink: "#FFFFFF"),
            WPalette("#04110A", "#A3E635", "#34D399", "#22D3EE", ink: "#FFFFFF"),
            WPalette("#12060A", "#F43F5E", "#FB923C", "#FACC15", ink: "#FFFFFF")]
        case .editorial: [
            WPalette("#FAFAF7", "#2563EB", ink: "#111111"),
            WPalette("#111111", "#FAFAFA", ink: "#FAFAFA"),
            WPalette("#F4F1E8", "#15803D", ink: "#14210F"),
            WPalette("#FAF7F2", "#EA580C", ink: "#1C1917"),
            WPalette("#FFF5F5", "#BE185D", ink: "#1F0A12")]
        case .shapes: [
            WPalette("#F5F1E8", "#2563EB", "#F59E0B", "#EF4444", "#10B981", ink: "#111827"),
            WPalette("#FDF6F0", "#A5B4FC", "#FDBA74", "#F9A8D4", "#86EFAC", ink: "#1F2937"),
            WPalette("#EFE7DA", "#B45309", "#65A30D", "#92400E", "#0F766E", ink: "#1C1917"),
            WPalette("#FFF7FB", "#EC4899", "#8B5CF6", "#22D3EE", "#FACC15", ink: "#3B0764"),
            WPalette("#F4F4F5", "#18181B", "#71717A", "#A1A1AA", "#3F3F46", ink: "#09090B")]
        case .waves: [
            WPalette("#0C4A6E", "#0EA5E9", "#38BDF8", "#7DD3FC", ink: "#F0F9FF"),
            WPalette("#064E3B", "#10B981", "#34D399", "#6EE7B7", ink: "#ECFDF5"),
            WPalette("#431407", "#EA580C", "#FB923C", "#FDBA74", ink: "#FFF7ED"),
            WPalette("#14532D", "#16A34A", "#4ADE80", "#BBF7D0", ink: "#F0FDF4"),
            WPalette("#0F172A", "#334155", "#475569", "#94A3B8", ink: "#F8FAFC")]
        case .dots: [
            WPalette("#0A0A0A", "#A3E635", ink: "#FAFAFA"),
            WPalette("#020617", "#7DD3FC", ink: "#F8FAFC"),
            WPalette("#0C0A09", "#FBBF24", ink: "#FAFAF9"),
            WPalette("#0A0A0A", "#FAFAFA", ink: "#FAFAFA"),
            WPalette("#0B0618", "#C084FC", ink: "#FAF5FF")]
        case .stripes: [
            WPalette("#111111", "#F97316", ink: "#FFFFFF", extra: ["#F97316", "#FACC15", "#22C55E", "#3B82F6", "#A855F7"]),
            WPalette("#1C0A05", "#FB923C", ink: "#FFF7ED", extra: ["#7C2D12", "#EA580C", "#FB923C", "#FDBA74"]),
            WPalette("#06141F", "#38BDF8", ink: "#F0F9FF", extra: ["#0C4A6E", "#0284C7", "#38BDF8", "#BAE6FD"]),
            WPalette("#0A0A0A", "#D4D4D8", ink: "#FAFAFA", extra: ["#27272A", "#52525B", "#A1A1AA", "#E4E4E7"]),
            WPalette("#0B0B14", "#F0ABFC", ink: "#FFFFFF", extra: ["#F0ABFC", "#22D3EE", "#A3E635", "#FDE047"])]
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
            WPalette("#05010F", "#E879F9", "#1E0B3A", "#7E22CE", ink: "#FDF4FF"),
            WPalette("#02060F", "#22D3EE", "#082F49", "#0E7490", ink: "#ECFEFF"),
            WPalette("#020A05", "#A3E635", "#052E16", "#166534", ink: "#F7FEE7"),
            WPalette("#0F0207", "#FB7185", "#3F0A1E", "#BE123C", ink: "#FFF1F2"),
            WPalette("#02040F", "#BAE6FD", "#0F172A", "#1E3A8A", ink: "#F0F9FF")]
        case .lava: [
            WPalette("#A78BFA", "#A78BFA", "#38BDF8", "#F472B6", "#34D399", ink: "#FFFFFF"),
            WPalette("#FB923C", "#FB923C", "#F472B6", "#FDE047", "#F97316", ink: "#FFFFFF"),
            WPalette("#22D3EE", "#22D3EE", "#34D399", "#818CF8", "#2DD4BF", ink: "#FFFFFF"),
            WPalette("#C084FC", "#C084FC", "#F0ABFC", "#A5B4FC", "#F9A8D4", ink: "#FFFFFF"),
            WPalette("#FB7185", "#FB7185", "#F43F5E", "#FDBA74", "#E11D48", ink: "#FFFFFF"),
            WPalette("#14B8A6", "#84CC16", "#22C55E", "#14B8A6", "#0EA5E9", ink: "#FFFFFF")]
        case .poster: [
            WPalette("#F5F5F0", "#2563EB", ink: "#111111"),
            WPalette("#111111", "#FACC15", ink: "#FAFAFA"),
            WPalette("#E11D48", "#FFF1F2", ink: "#111111"),
            WPalette("#F1EDE2", "#15803D", ink: "#111111"),
            WPalette("#FFFFFF", "#EA580C", ink: "#111111")]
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

    /// The colors a mood slide uses in this theme.
    func palette(for mood: WMood) -> WPalette {
        if self == .classic || self == .lava {
            switch mood {
            case .romantic: return WPalette("#E11D48", "#FB7185", "#9F1239", "#F43F5E", "#FDA4AF", ink: "#FFFFFF", extra: ["#FB7185", "#F43F5E", "#FDA4AF", "#E11D48"])
            case .violet: return WPalette("#4C1D95", "#8B5CF6", "#C084FC", "#6366F1", "#A78BFA", ink: "#FFFFFF", extra: ["#8B5CF6", "#C084FC", "#6366F1", "#A78BFA"])
            case .gold: return WPalette("#CA8A04", "#FACC15", "#F59E0B", "#FDE047", "#EAB308", ink: "#422006", extra: ["#FACC15", "#F59E0B", "#FDE047", "#EAB308"])
            case .night: return WPalette("#0B1230", "#1E3A8A", "#38BDF8", "#312E81", "#0EA5E9", ink: "#F0F9FF", extra: ["#1E3A8A", "#38BDF8", "#312E81", "#0EA5E9"])
            }
        }
        if isLight {
            switch mood {
            case .romantic: return WPalette("#FFF1F2", "#E11D48", "#FB7185", "#9F1239", "#FDA4AF", ink: "#4C0519", extra: ["#E11D48", "#FB7185", "#9F1239", "#FDA4AF"])
            case .violet: return WPalette("#F5F3FF", "#7C3AED", "#C4B5FD", "#4C1D95", "#A78BFA", ink: "#2E1065", extra: ["#7C3AED", "#C4B5FD", "#4C1D95", "#A78BFA"])
            case .gold: return WPalette("#FEFCE8", "#CA8A04", "#FACC15", "#A16207", "#FDE047", ink: "#422006", extra: ["#CA8A04", "#FACC15", "#A16207", "#FDE047"])
            case .night: return WPalette("#E0F2FE", "#1E3A8A", "#0EA5E9", "#312E81", "#38BDF8", ink: "#0B1230", extra: ["#1E3A8A", "#0EA5E9", "#312E81", "#38BDF8"])
            }
        }
        switch mood {
        case .romantic: return WPalette(self == .vinyl ? "#0A0A0A" : "#2A0612", "#E11D48", "#FB7185", "#FDA4AF", "#BE123C", ink: "#FFF1F2", extra: ["#BE123C", "#E11D48", "#FB7185", "#FDA4AF"])
        case .violet: return WPalette(self == .vinyl ? "#0A0A0A" : "#1E1B4B", "#8B5CF6", "#C4B5FD", "#6D28D9", "#A78BFA", ink: "#F5F3FF", extra: ["#4C1D95", "#8B5CF6", "#C4B5FD", "#A78BFA"])
        case .gold: return WPalette(self == .vinyl ? "#0A0A0A" : "#422006", "#FACC15", "#FDE68A", "#CA8A04", "#EAB308", ink: "#FEFCE8", extra: ["#A16207", "#EAB308", "#FACC15", "#FDE68A"])
        case .night: return WPalette("#070B19", "#38BDF8", "#1E3A8A", "#7DD3FC", "#0EA5E9", ink: "#F0F9FF", extra: ["#1E3A8A", "#0EA5E9", "#38BDF8", "#7DD3FC"])
        }
    }
}

// MARK: - Environment

struct WrappedLook: Equatable {
    var style: WrappedStyle = .classic
    var palette: WPalette = WrappedStyle.classic.variations[0]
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

/// Draws a theme's moving background. `beat` is a 0...1 pulse on each beat of the song playing, `tempo` its speed (1 = 120 bpm).
struct WrappedStyleBackground: View {
    let look: WrappedLook
    var place: ListeningPlace? = nil
    var still = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let moving = !still && !reduceMotion && AppModel.shared.prefs.data.animations
        let fps: Double = ProcessInfo.processInfo.isLowPowerModeEnabled ? 30 : 60
        TimelineView(.animation(minimumInterval: 1 / fps, paused: !moving)) { ctx in
            let t = moving ? ctx.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 10_000) : 12
            let audio = AppModel.shared.wrappedAudio
            let beat = moving ? audio.beatPulse() : 0
            let tempo = audio.tempo
            Canvas(rendersAsynchronously: true) { gc, size in
                if let place {
                    PlacePainter.paint(place, &gc, size, t)
                } else {
                    WPainter.paint(look.style, look.palette, &gc, size, t, beat, tempo)
                }
            }
        }
        .modifier(BlurFor(style: place == nil ? look.style : nil))
        .background(place == nil ? look.palette.bg : Color(hex: "#070B19"))
    }
}

private struct BlurFor: ViewModifier {
    let style: WrappedStyle?
    func body(content: Content) -> some View {
        switch style {
        case .classic: content.blur(radius: 60)
        case .lava: content.blur(radius: 34)
        default: content
        }
    }
}

/// The drawing for each theme. Everything is drawn in one canvas so it stays smooth.
enum WPainter {
    static func paint(_ style: WrappedStyle, _ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, _ beat: Double, _ tempo: Double) {
        gc.fill(Path(CGRect(origin: .zero, size: s)), with: .color(p.bg))
        switch style {
        case .topo: topo(p, &gc, s, t, beat)
        case .classic: classic(p, &gc, s, t)
        case .aurora: aurora(p, &gc, s, t, beat)
        case .editorial: editorial(p, &gc, s, t)
        case .shapes: shapes(p, &gc, s, t, beat)
        case .waves: waves(p, &gc, s, t, tempo, beat)
        case .dots: dots(p, &gc, s, t, beat)
        case .stripes: stripes(p, &gc, s, t, tempo)
        case .vinyl: vinyl(p, &gc, s, t, tempo)
        case .riso: riso(p, &gc, s, t)
        case .drive: drive(p, &gc, s, t, tempo, beat)
        case .lava: lava(p, &gc, s, t)
        case .poster: poster(p, &gc, s, t)
        case .arcade: arcade(p, &gc, s, t, beat)
        case .collage: collage(p, &gc, s, t)
        }
    }

    /// Fades artwork into the background above the text.
    static func scrim(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, from y0: CGFloat, to y1: CGFloat) {
        gc.fill(Path(CGRect(x: 0, y: y0, width: s.width, height: s.height - y0)),
                with: .linearGradient(Gradient(colors: [p.bg.opacity(0), p.bg]), startPoint: CGPoint(x: 0, y: y0), endPoint: CGPoint(x: 0, y: y1)))
    }

    // Contour lines around two drifting centers, swelling a little on the beat.
    static func topo(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, _ beat: Double) {
        let centers: [(CGPoint, Double)] = [
            (CGPoint(x: s.width * (0.78 + 0.04 * sin(t * 0.07)), y: s.height * (0.28 + 0.03 * cos(t * 0.05))), 0),
            (CGPoint(x: s.width * (0.12 + 0.05 * cos(t * 0.06)), y: s.height * (0.86 + 0.03 * sin(t * 0.08))), 2.1)
        ]
        for (ci, (c, seed)) in centers.enumerated() {
            let rings = ci == 0 ? 16 : 11
            for i in 0..<rings {
                let r = (36 + Double(i) * 26) * (1 + 0.02 * beat)
                var path = Path()
                let n = 72
                for k in 0...n {
                    let a = Double(k) / Double(n) * 2 * .pi
                    let rr = r * (1 + 0.12 * sin(3 * a + seed + Double(i) * 0.18 + t * 0.15) + 0.06 * sin(5 * a - seed - Double(i) * 0.11 - t * 0.1))
                    let pt = CGPoint(x: c.x + rr * cos(a), y: c.y + rr * sin(a))
                    if k == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
                }
                path.closeSubpath()
                let fade = 1 - Double(i) / Double(rings) * 0.85
                gc.stroke(path, with: .color((i % 4 == 0 ? p.a : p.b).opacity(0.5 * fade + 0.15 * beat * fade)), lineWidth: i % 4 == 0 ? 1.6 : 1.1)
            }
        }
    }

    // The original Wrapped look: big soft blobs (blurred by the view).
    static func classic(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        let colors = [p.a, p.b, p.c, p.a, p.b]
        for i in 0..<5 {
            let k = Double(i)
            let x = s.width * (0.5 + 0.42 * sin(t * 0.21 + k * 1.7))
            let y = s.height * (0.5 + 0.4 * cos(t * 0.17 + k * 2.3))
            let r = s.width * (0.45 + 0.15 * sin(t * 0.3 + k))
            gc.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(colors[i].opacity(0.75)))
        }
    }

    // Tall ribbons of light swaying across the top.
    static func aurora(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, _ beat: Double) {
        var g = gc
        g.addFilter(.blur(radius: 26))
        let cols = [p.a, p.b, p.c, p.a, p.b]
        for i in 0..<5 {
            let k = Double(i)
            let x = s.width * (-0.1 + k * 0.27) + 30 * sin(t * 0.35 + k * 1.3)
            let w = s.width * 0.34
            let top = -s.height * 0.1
            let h = s.height * (0.62 + 0.06 * sin(t * 0.4 + k) + 0.03 * beat)
            var path = Path()
            let sway = 60 * sin(t * 0.25 + k * 0.9)
            path.move(to: CGPoint(x: x, y: top))
            path.addCurve(to: CGPoint(x: x + sway, y: top + h), control1: CGPoint(x: x + 70, y: top + h * 0.3), control2: CGPoint(x: x - 50 + sway, y: top + h * 0.7))
            path.addLine(to: CGPoint(x: x + sway + w * 0.5, y: top + h))
            path.addCurve(to: CGPoint(x: x + w, y: top), control1: CGPoint(x: x + w * 0.5 - 40 + sway, y: top + h * 0.7), control2: CGPoint(x: x + w + 60, y: top + h * 0.3))
            path.closeSubpath()
            g.fill(path, with: .linearGradient(Gradient(colors: [.clear, cols[i].opacity(0.75), .clear]),
                                               startPoint: CGPoint(x: 0, y: top), endPoint: CGPoint(x: 0, y: top + h)))
        }
        gc.fill(Path(CGRect(x: 0, y: s.height * 0.45, width: s.width, height: s.height * 0.55)),
                with: .linearGradient(Gradient(colors: [p.bg.opacity(0), p.bg]), startPoint: CGPoint(x: 0, y: s.height * 0.45), endPoint: CGPoint(x: 0, y: s.height * 0.75)))
    }

    // Paper, three thin rules and one slow accent dot.
    static func editorial(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        for (i, y) in [0.115, 0.95].enumerated() {
            var line = Path()
            line.move(to: CGPoint(x: 28, y: s.height * y))
            line.addLine(to: CGPoint(x: s.width - 28, y: s.height * y))
            gc.stroke(line, with: .color(p.ink.opacity(i == 0 ? 0.35 : 0.18)), lineWidth: 1)
        }
        let r = 9 + 2 * sin(t * 1.2)
        gc.fill(Path(ellipseIn: CGRect(x: s.width - 40 - r, y: s.height * 0.115 + 24 - r, width: r * 2, height: r * 2)), with: .color(p.a))
    }

    // Bold flat shapes bobbing and turning, kept in the top part of the screen.
    static func shapes(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, _ beat: Double) {
        let u = s.width / 390
        let cy = 175 * u + 8 * sin(t * 0.8)
        gc.fill(Path(ellipseIn: CGRect(x: -55 * u, y: cy - 115 * u, width: 230 * u, height: 230 * u)), with: .color(p.a))
        var q = Path()
        let qx = s.width - 165 * u + 12 * sin(t * 0.6), qy = 86 * u
        q.move(to: CGPoint(x: qx + 165 * u, y: qy))
        q.addLine(to: CGPoint(x: qx + 165 * u, y: qy + 165 * u))
        q.addArc(center: CGPoint(x: qx + 165 * u, y: qy), radius: 165 * u, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        q.addLine(to: CGPoint(x: qx, y: qy))
        q.closeSubpath()
        gc.fill(q, with: .color(p.b))
        var sq = gc
        sq.translateBy(x: 222 * u, y: 238 * u)
        sq.rotate(by: .radians(t * 0.45))
        sq.fill(Path(CGRect(x: -44 * u, y: -44 * u, width: 88 * u, height: 88 * u)), with: .color(p.c))
        var tri = Path()
        let tx = 128 * u, ty = 258 * u - 14 * beat
        tri.move(to: CGPoint(x: tx, y: ty - 40 * u))
        tri.addLine(to: CGPoint(x: tx + 42 * u, y: ty + 32 * u))
        tri.addLine(to: CGPoint(x: tx - 42 * u, y: ty + 32 * u))
        tri.closeSubpath()
        gc.fill(tri, with: .color(p.d))
        scrim(p, &gc, s, from: 285 * u, to: 320 * u)
    }

    // Three layers of waves rolling along the bottom, faster on faster songs.
    static func waves(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, _ tempo: Double, _ beat: Double) {
        let cols = [p.a, p.b, p.c]
        for i in 0..<3 {
            let k = Double(i)
            let base = s.height * (0.7 + k * 0.08)
            let amp = (16 + k * 8) * (1 + 0.25 * beat)
            let speed = (0.5 + k * 0.25) * tempo * (i % 2 == 0 ? 1 : -1)
            var path = Path()
            path.move(to: CGPoint(x: 0, y: s.height))
            var x = 0.0
            while x <= s.width + 10 {
                let along: Double = Double(x) / Double(s.width)
                let phase: Double = along * 3 * Double.pi + t * speed + k
                let y: Double = Double(base) + amp * sin(phase)
                path.addLine(to: CGPoint(x: x, y: y))
                x += 8
            }
            path.addLine(to: CGPoint(x: s.width, y: s.height))
            path.closeSubpath()
            gc.fill(path, with: .color(cols[i].opacity(0.45 + k * 0.12)))
        }
    }

    // A grid of dots rippling out from the middle on each beat.
    static func dots(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, _ beat: Double) {
        let gap: CGFloat = 32
        let cols = Int(s.width / gap) + 1, rows = Int(s.height * 0.62 / gap) + 1
        let center = CGPoint(x: s.width / 2, y: s.height * 0.3)
        for r in 0..<rows {
            for c in 0..<cols {
                let x = CGFloat(c) * gap + gap / 2, y = CGFloat(r) * gap + 80
                let d = hypot(x - center.x, y - center.y) / gap
                let wave = 0.5 + 0.5 * sin(t * 2.6 - d * 0.7)
                let size = 3 + 6 * wave * (0.6 + 0.6 * beat)
                let fade = max(0, 1 - y / (s.height * 0.68))
                gc.fill(Path(ellipseIn: CGRect(x: x - size / 2, y: y - size / 2, width: size, height: size)),
                        with: .color(p.a.opacity((0.25 + 0.75 * wave) * fade)))
            }
        }
    }

    // Diagonal color bands sliding, cut off by a clean angled edge.
    static func stripes(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, _ tempo: Double) {
        let bands = p.extra.isEmpty ? [p.a, p.b, p.c] : p.extra
        var g = gc
        g.clip(to: Path { path in
            path.move(to: .zero)
            path.addLine(to: CGPoint(x: s.width, y: 0))
            path.addLine(to: CGPoint(x: s.width, y: s.height * 0.2))
            path.addLine(to: CGPoint(x: 0, y: s.height * 0.3))
            path.closeSubpath()
        })
        g.translateBy(x: s.width / 2, y: s.height * 0.15)
        g.rotate(by: .degrees(-24))
        let w: CGFloat = 44
        let shift = CGFloat((t * 40 * tempo).truncatingRemainder(dividingBy: Double(w) * Double(bands.count)))
        let total = Int((s.width * 2) / w) + bands.count * 2
        for i in -total..<total {
            let x = CGFloat(i) * w + shift
            g.fill(Path(CGRect(x: x, y: -s.height, width: w + 0.5, height: s.height * 2)), with: .color(bands[((i % bands.count) + bands.count) % bands.count]))
        }
    }

    // A giant record spinning, label in the slide color, a light sheen sweeping over the grooves.
    static func vinyl(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, _ tempo: Double) {
        let r = s.width * 0.6
        let c = CGPoint(x: s.width * 0.82, y: s.height * 0.13)
        gc.fill(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)), with: .color(Color(white: 0.07)))
        var gr = r - 10
        while gr > r * 0.38 {
            gc.stroke(Path(ellipseIn: CGRect(x: c.x - gr, y: c.y - gr, width: gr * 2, height: gr * 2)), with: .color(.white.opacity(0.045)), lineWidth: 1)
            gr -= 3.2
        }
        let angle = t * 1.4 * max(0.6, tempo)
        var sheen = gc
        sheen.translateBy(x: c.x, y: c.y)
        sheen.rotate(by: .radians(angle))
        for k in 0..<2 {
            var wedge = Path()
            wedge.move(to: .zero)
            wedge.addArc(center: .zero, radius: r, startAngle: .radians(Double(k) * .pi), endAngle: .radians(Double(k) * .pi + 0.5), clockwise: false)
            wedge.closeSubpath()
            sheen.fill(wedge, with: .color(.white.opacity(0.06)))
        }
        let lr = r * 0.36
        gc.fill(Path(ellipseIn: CGRect(x: c.x - lr, y: c.y - lr, width: lr * 2, height: lr * 2)), with: .color(p.a))
        // Text around the label.
        var ring = gc
        ring.translateBy(x: c.x, y: c.y)
        ring.rotate(by: .radians(angle))
        let label = Array("TUNES WRAPPED · SIDE A · TUNES WRAPPED · SIDE B · ")
        var glyphs: [Character: GraphicsContext.ResolvedText] = [:]
        for ch in Set(label) {
            glyphs[ch] = ring.resolve(Text(String(ch)).font(WrappedFonts.font(.spaceMonoBold, size: 11)).foregroundStyle(Color.black.opacity(0.75)))
        }
        for (i, ch) in label.enumerated() {
            guard let glyph = glyphs[ch] else { continue }
            var g = ring
            g.rotate(by: .radians(Double(i) / Double(label.count) * 2 * .pi))
            g.draw(glyph, at: CGPoint(x: 0, y: -lr * 0.72))
        }
        gc.fill(Path(ellipseIn: CGRect(x: c.x - 6, y: c.y - 6, width: 12, height: 12)), with: .color(Color(white: 0.04)))
        scrim(p, &gc, s, from: s.height * 0.3, to: s.height * 0.38)
    }

    // Two halftone circles overprinted, and paper grain.
    static func riso(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        func halftone(_ center: CGPoint, _ radius: CGFloat, _ color: Color) {
            var g = gc
            g.blendMode = .multiply
            g.clip(to: Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)))
            let step: CGFloat = 8
            var dots = Path()
            var y = center.y - radius
            while y < center.y + radius {
                var x = center.x - radius
                while x < center.x + radius {
                    dots.addEllipse(in: CGRect(x: x - 2.4, y: y - 2.4, width: 4.8, height: 4.8))
                    x += step
                }
                y += step
            }
            g.fill(dots, with: .color(color))
        }
        halftone(CGPoint(x: s.width * 0.28 + 12 * sin(t * 0.6), y: s.height * 0.32 + 8 * cos(t * 0.5)), s.width * 0.42, p.a)
        halftone(CGPoint(x: s.width * 0.72 + 10 * cos(t * 0.5), y: s.height * 0.44 + 10 * sin(t * 0.7)), s.width * 0.38, p.b)
        // Grain: fixed specks, so it doesn't shimmer.
        var rng = SeededRNG(seed: 9)
        var grain = Path()
        for _ in 0..<900 {
            let x = Double.random(in: 0...1, using: &rng) * s.width
            let y = Double.random(in: 0...1, using: &rng) * s.height
            grain.addRect(CGRect(x: x, y: y, width: 1.2, height: 1.2))
        }
        gc.fill(grain, with: .color(Color.black.opacity(0.08)))
    }

    // Synthwave: sky, striped sun, and a neon grid road rushing toward you at the song's tempo.
    static func drive(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, _ tempo: Double, _ beat: Double) {
        let horizon = s.height * 0.74
        gc.fill(Path(CGRect(x: 0, y: 0, width: s.width, height: horizon)),
                with: .linearGradient(Gradient(colors: [p.b, p.c]), startPoint: .zero, endPoint: CGPoint(x: 0, y: horizon)))
        // Sun with gaps.
        let sr = s.width * 0.24 * (1 + 0.02 * beat)
        let sc = CGPoint(x: s.width / 2, y: horizon - sr * 0.15)
        var sun = gc
        sun.clip(to: Path(CGRect(x: 0, y: 0, width: s.width, height: horizon)))
        var gaps = Path(CGRect(x: 0, y: 0, width: s.width, height: horizon))
        for i in 0..<6 {
            let gy = sc.y - sr * 0.05 + Double(i) * sr * 0.16
            gaps.addRect(CGRect(x: 0, y: gy, width: s.width, height: 3 + Double(i) * 2))
        }
        sun.clip(to: gaps, style: FillStyle(eoFill: true))
        sun.fill(Path(ellipseIn: CGRect(x: sc.x - sr, y: sc.y - sr, width: sr * 2, height: sr * 2)),
                 with: .linearGradient(Gradient(colors: [Color(hex: "#FDE047"), p.a]), startPoint: CGPoint(x: 0, y: sc.y - sr), endPoint: CGPoint(x: 0, y: sc.y + sr)))
        // Ground.
        gc.fill(Path(CGRect(x: 0, y: horizon, width: s.width, height: s.height - horizon)), with: .color(p.bg))
        let glow = p.a.opacity(0.85)
        let phase = (t * 0.9 * max(0.6, tempo)).truncatingRemainder(dividingBy: 1)
        for i in 0..<14 {
            let z = (Double(i) + 1 - phase) / 14
            let y = horizon + (s.height - horizon) * pow(z, 2.2)
            var l = Path(); l.move(to: CGPoint(x: 0, y: y)); l.addLine(to: CGPoint(x: s.width, y: y))
            gc.stroke(l, with: .color(glow.opacity(0.25 + 0.75 * z)), lineWidth: 1 + z * 1.5)
        }
        for i in -10...10 {
            var l = Path()
            l.move(to: CGPoint(x: s.width / 2 + Double(i) * 8, y: horizon))
            l.addLine(to: CGPoint(x: s.width / 2 + Double(i) * s.width * 0.22, y: s.height))
            gc.stroke(l, with: .color(glow.opacity(0.6)), lineWidth: 1.2)
        }
        var h = Path(); h.move(to: CGPoint(x: 0, y: horizon)); h.addLine(to: CGPoint(x: s.width, y: horizon))
        gc.stroke(h, with: .color(p.a), lineWidth: 2)
    }

    // Morphing blobs (blurred by the view, the frosted card sits on top).
    static func lava(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        let cols = [p.a, p.b, p.c, p.d]
        for i in 0..<4 {
            let k = Double(i)
            let c = CGPoint(x: s.width * (0.25 + 0.5 * Double(i % 2)) + 50 * sin(t * 0.3 + k), y: s.height * (0.15 + 0.25 * k) + 40 * cos(t * 0.25 + k * 1.7))
            let r = s.width * 0.42
            var path = Path()
            for j in 0...48 {
                let a = Double(j) / 48 * 2 * .pi
                let rr = r * (1 + 0.18 * sin(3 * a + t * 0.6 + k) + 0.1 * sin(2 * a - t * 0.4 + k * 2))
                let pt = CGPoint(x: c.x + rr * cos(a), y: c.y + rr * sin(a))
                if j == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
            }
            path.closeSubpath()
            gc.fill(path, with: .color(cols[i]))
        }
    }

    // A strict grid and a ticker along the bottom.
    static func poster(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        var x: CGFloat = 0
        while x < s.width {
            var l = Path(); l.move(to: CGPoint(x: x, y: 0)); l.addLine(to: CGPoint(x: x, y: s.height))
            gc.stroke(l, with: .color(p.ink.opacity(0.1)), lineWidth: 1)
            x += s.width / 6
        }
        let barY = s.height - 58
        gc.fill(Path(CGRect(x: 0, y: barY, width: s.width, height: 44)), with: .color(p.ink))
        let text = Text("TUNES WRAPPED — PLAY IT LOUD — TUNES WRAPPED — PLAY IT LOUD — TUNES WRAPPED — PLAY IT LOUD — ")
            .font(WrappedFonts.font(.anton, size: 24)).foregroundStyle(p.bg)
        let resolved = gc.resolve(text)
        let w = resolved.measure(in: CGSize(width: 10_000, height: 60)).width / 2
        let off = CGFloat((t * 40).truncatingRemainder(dividingBy: Double(max(w, 1))))
        gc.draw(resolved, at: CGPoint(x: -off, y: barY + 22), anchor: .leading)
        gc.draw(resolved, at: CGPoint(x: -off + w * 2, y: barY + 22), anchor: .leading)
        gc.fill(Path(CGRect(x: s.width - 120, y: 96, width: 92, height: 8)), with: .color(p.a))
    }

    // Pixel equalizer, scanlines and a vignette.
    static func arcade(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double, _ beat: Double) {
        let bars = 18
        let bw = (s.width - 48) / CGFloat(bars)
        for i in 0..<bars {
            let k = Double(i)
            let level = 0.25 + 0.55 * abs(sin(t * (1.6 + k.truncatingRemainder(dividingBy: 4) * 0.4) + k * 0.7)) + 0.25 * beat
            let blocks = Int(min(1, level) * 14)
            for b in 0..<blocks {
                let y = s.height - 54 - CGFloat(b) * 8
                let color = b > 11 ? p.c : (b > 8 ? p.b : p.a)
                gc.fill(Path(CGRect(x: 24 + CGFloat(i) * bw, y: y, width: bw - 4, height: 6)), with: .color(color))
            }
        }
        var lines = Path()
        var y: CGFloat = 0
        while y < s.height {
            lines.addRect(CGRect(x: 0, y: y, width: s.width, height: 2))
            y += 4
        }
        gc.fill(lines, with: .color(.black.opacity(0.28)))
        gc.fill(Path(CGRect(origin: .zero, size: s)), with: .radialGradient(Gradient(colors: [.clear, .black.opacity(0.65)]),
                                                                           center: CGPoint(x: s.width / 2, y: s.height / 2), startRadius: s.width * 0.45, endRadius: s.height * 0.75))
    }

    // Torn paper shapes, tape and a sticker, swaying gently.
    static func collage(_ p: WPalette, _ gc: inout GraphicsContext, _ s: CGSize, _ t: Double) {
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
        a.translateBy(x: s.width * 0.24, y: s.height * 0.2)
        a.rotate(by: .degrees(-6 + 2 * sin(t * 0.8)))
        a.fill(torn(CGRect(x: -140, y: -110, width: 260, height: 210), seed: 1), with: .color(p.a))
        var b = gc
        b.translateBy(x: s.width * 0.7, y: s.height * 0.25)
        b.rotate(by: .degrees(5 + 2 * sin(t * 0.7 + 1)))
        b.fill(torn(CGRect(x: -115, y: -90, width: 220, height: 175), seed: 2), with: .color(p.b))
        var tape = gc
        tape.translateBy(x: s.width * 0.42, y: s.height * 0.1)
        tape.rotate(by: .degrees(-12))
        tape.fill(Path(CGRect(x: -55, y: -15, width: 110, height: 30)), with: .color(Color(hex: "#FFFAEB").opacity(0.72)))
        let sticker = CGPoint(x: s.width - 70, y: s.height * 0.14)
        let pulse = 1 + 0.05 * sin(t * 2.4)
        let r = 50 * pulse
        gc.fill(Path(ellipseIn: CGRect(x: sticker.x - r, y: sticker.y - r, width: r * 2, height: r * 2)), with: .color(p.ink))
        var st = gc
        st.translateBy(x: sticker.x, y: sticker.y)
        st.rotate(by: .degrees(12))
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
