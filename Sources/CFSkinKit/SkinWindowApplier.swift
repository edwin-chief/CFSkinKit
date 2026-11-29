//
//  SkinWindowApplier.swift
//  CFSkinKit
//
//  Applies the appearance to every window.
//

import UIKit

@MainActor
enum SkinWindowApplier {

    /// All windows of all connected scenes.
    static var allWindows: [UIWindow] {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
    }

    static func apply(_ style: UIUserInterfaceStyle) {
        for window in allWindows where window.overrideUserInterfaceStyle != style {
            window.overrideUserInterfaceStyle = style
        }
    }

    /// The system appearance, unaffected by window overrides (read from the screen).
    static var systemStyle: UIUserInterfaceStyle {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        return scene?.screen.traitCollection.userInterfaceStyle ?? .unspecified
    }
}
