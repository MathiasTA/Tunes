import CoreText
import SwiftUI
import UIKit

/// The fonts bundled for the Wrapped themes (all under the SIL Open Font License, see Resources/Fonts/OFL.txt).
/// They're registered once at launch; variable fonts get their weight set through the font's weight axis.
enum WFamily: String, CaseIterable {
    case interTight = "InterTight-Variable"
    case jetBrainsMono = "JetBrainsMono-Variable"
    case spaceGrotesk = "SpaceGrotesk-Variable"
    case spaceMono = "SpaceMono-Regular"
    case spaceMonoBold = "SpaceMono-Bold"
    case bricolage = "BricolageGrotesque-Variable"
    case dmMono = "DMMono-Regular"
    case orbitron = "Orbitron-Variable"
    case instrumentSerifItalic = "InstrumentSerif-Italic"
    case anton = "Anton-Regular"
    case pressStart = "PressStart2P-Regular"
    case vt323 = "VT323-Regular"
    case fraunces = "Fraunces-Variable"
    case caveat = "Caveat-Variable"
    case courierPrime = "CourierPrime-Regular"
    case outfit = "Outfit-Variable"
    case jakarta = "PlusJakartaSans-Variable"
    case manrope = "Manrope-Variable"
    case dmSans = "DMSans-Variable"
    case sora = "Sora-Variable"
    /// The iPhone's own rounded font (the classic Wrapped look).
    case systemRounded = "system-rounded"
    case system = "system"

    var isVariable: Bool { rawValue.hasSuffix("-Variable") }
}

/// Safe to use from any thread (the theme backgrounds draw off the main thread).
enum WrappedFonts {
    nonisolated(unsafe) private static var descriptors: [WFamily: UIFontDescriptor] = [:]
    nonisolated(unsafe) private static var registered = false
    nonisolated(unsafe) private static var cache: [String: UIFont] = [:]
    private static let lock = NSRecursiveLock()

    /// Registers the bundled fonts (cheap; safe to call more than once).
    static func register() {
        lock.lock(); defer { lock.unlock() }
        guard !registered else { return }
        registered = true
        for family in WFamily.allCases where family != .system && family != .systemRounded {
            guard let url = Bundle.main.url(forResource: family.rawValue, withExtension: "ttf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            if let list = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor], let first = list.first {
                descriptors[family] = first as UIFontDescriptor
            }
        }
    }

    static func uiFont(_ family: WFamily, size: CGFloat, weight: CGFloat = 400) -> UIFont {
        lock.lock(); defer { lock.unlock() }
        let key = "\(family.rawValue)-\(Int(size * 10))-\(Int(weight))"
        if let f = cache[key] { return f }
        register()
        let font: UIFont
        switch family {
        case .system, .systemRounded:
            let w = uiWeight(weight)
            var f = UIFont.systemFont(ofSize: size, weight: w)
            if family == .systemRounded, let d = f.fontDescriptor.withDesign(.rounded) { f = UIFont(descriptor: d, size: size) }
            font = f
        default:
            if var d = descriptors[family] {
                if family.isVariable {
                    // 'wght' axis
                    d = d.addingAttributes([UIFontDescriptor.AttributeName(rawValue: kCTFontVariationAttribute as String): [0x7767_6874: weight]])
                }
                font = UIFont(descriptor: d, size: size)
            } else {
                font = UIFont.systemFont(ofSize: size, weight: uiWeight(weight))
            }
        }
        cache[key] = font
        return font
    }

    static func font(_ family: WFamily, size: CGFloat, weight: CGFloat = 400) -> Font {
        Font(uiFont(family, size: size, weight: weight))
    }

    private static func uiWeight(_ w: CGFloat) -> UIFont.Weight {
        switch w {
        case ..<250: .ultraLight
        case ..<350: .light
        case ..<450: .regular
        case ..<550: .medium
        case ..<650: .semibold
        case ..<750: .bold
        case ..<850: .heavy
        default: .black
        }
    }
}
