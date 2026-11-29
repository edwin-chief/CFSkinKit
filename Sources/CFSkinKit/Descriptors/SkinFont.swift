//
//  SkinFont.swift
//  CFSkinKit
//

import SwiftUI
import UIKit

/// A font: an optional PostScript name, a base size and a weight.
///
/// The resolved size follows ``Skin/fontSize`` unless the font is ``fixed``.
/// Constants are usually generated from a token list by the bundled SwiftGen template:
///
/// ```swift
/// label.skin.font(.body16M)
/// priceLabel.skin.font(SkinFont.price14.fixed)
/// ```
public struct SkinFont: Hashable, Sendable {

    /// The font weight.
    public enum Weight: String, Hashable, Sendable {
        case regular
        case medium
        case semibold
        case bold
        case black

        var uiFontWeight: UIFont.Weight {
            switch self {
            case .regular: return .regular
            case .medium: return .medium
            case .semibold: return .semibold
            case .bold: return .bold
            case .black: return .black
            }
        }
    }

    /// The PostScript name of a custom font, or `nil` for the system font.
    public let name: String?
    /// The size at ``SkinFontSize/regular``.
    public let size: CGFloat
    /// The weight. Used for the system font, and as the fallback when the custom font is missing.
    public let weight: Weight
    /// Whether the size follows ``Skin/fontSize``.
    public let scalesWithFontSize: Bool

    public init(name: String? = nil, size: CGFloat, weight: Weight = .regular, scalesWithFontSize: Bool = true) {
        self.name = name
        self.size = size
        self.weight = weight
        self.scalesWithFontSize = scalesWithFontSize
    }

    /// A system font.
    public static func system(_ size: CGFloat, weight: Weight = .regular) -> SkinFont {
        SkinFont(size: size, weight: weight)
    }

    /// The same font with a size that does not follow ``Skin/fontSize``.
    ///
    /// Use it for dense layouts whose column widths are fixed by design.
    public var fixed: SkinFont {
        SkinFont(name: name, size: size, weight: weight, scalesWithFontSize: false)
    }

    /// The size with the current font size step applied (never below 1 pt).
    @MainActor
    public var resolvedSize: CGFloat {
        guard scalesWithFontSize else { return size }
        return max(1, size + Skin.fontSize.offset)
    }

    /// The `UIFont`. Falls back to the system font with the same weight when the custom font is missing.
    @MainActor
    public var resolved: UIFont {
        SkinCenter.shared.font(for: self)
    }

    /// The SwiftUI font.
    @MainActor
    public var swiftUIFont: Font {
        Font(resolved)
    }
}
