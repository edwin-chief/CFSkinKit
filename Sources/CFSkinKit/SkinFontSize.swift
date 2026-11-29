//
//  SkinFontSize.swift
//  CFSkinKit
//

import CoreGraphics

/// The font size step applied to every ``SkinFont`` that scales.
public enum SkinFontSize: String, CaseIterable, Sendable {
    /// Base size minus 2 pt.
    case small
    /// Base size.
    case regular
    /// Base size plus 2 pt.
    case large

    /// The offset added to the base size, in points.
    public var offset: CGFloat {
        switch self {
        case .small: return -2
        case .regular: return 0
        case .large: return 2
        }
    }
}
