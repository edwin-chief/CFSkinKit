//
//  SkinTheme.swift
//  CFSkinKit
//

import UIKit

/// The app appearance.
public enum SkinTheme: String, CaseIterable, Sendable {
    /// Follows the system appearance.
    case system
    /// Always light.
    case light
    /// Always dark.
    case dark

    /// The matching `UIUserInterfaceStyle`. `.system` maps to `.unspecified`.
    public var userInterfaceStyle: UIUserInterfaceStyle {
        switch self {
        case .system: return .unspecified
        case .light: return .light
        case .dark: return .dark
        }
    }
}
