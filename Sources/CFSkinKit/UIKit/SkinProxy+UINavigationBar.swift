//
//  SkinProxy+UINavigationBar.swift
//  CFSkinKit
//

import UIKit

/// Navigation bar bindings, applied through `UINavigationBarAppearance`.
///
/// Each binding updates `standardAppearance`, and also `scrollEdgeAppearance`, `compactAppearance`
/// and `compactScrollEdgeAppearance` when they are set. Configure the appearances (for example
/// `configureWithOpaqueBackground()`) before binding.
public extension SkinProxy where Base: UINavigationBar {

    /// Binds the bar background color.
    @discardableResult
    func barBackgroundColor(_ color: SkinColor) -> SkinProxy<Base> {
        updateAppearances("barBackgroundColor", .theme) { $0.backgroundColor = color.resolved }
    }

    /// Binds the color of the hairline below the bar.
    @discardableResult
    func barShadowColor(_ color: SkinColor) -> SkinProxy<Base> {
        updateAppearances("barShadowColor", .theme) { $0.shadowColor = color.resolved }
    }

    /// Binds the title color.
    @discardableResult
    func titleColor(_ color: SkinColor) -> SkinProxy<Base> {
        updateAppearances("titleColor", .theme) { $0.titleTextAttributes[.foregroundColor] = color.resolved }
    }

    /// Binds the title font.
    @discardableResult
    func titleFont(_ font: SkinFont) -> SkinProxy<Base> {
        updateAppearances("titleFont", .fontSize) { $0.titleTextAttributes[.font] = font.resolved }
    }

    /// Binds the large title color.
    @discardableResult
    func largeTitleColor(_ color: SkinColor) -> SkinProxy<Base> {
        updateAppearances("largeTitleColor", .theme) { $0.largeTitleTextAttributes[.foregroundColor] = color.resolved }
    }

    /// Binds the large title font.
    @discardableResult
    func largeTitleFont(_ font: SkinFont) -> SkinProxy<Base> {
        updateAppearances("largeTitleFont", .fontSize) { $0.largeTitleTextAttributes[.font] = font.resolved }
    }

    private func updateAppearances(
        _ name: String,
        _ kinds: SkinChangeKind,
        _ change: @escaping @MainActor (UINavigationBarAppearance) -> Void
    ) -> SkinProxy<Base> {
        bind(SkinBindingID("navigationBar.\(name)"), kinds) { bar in
            // Appearances are copied and reassigned so that the bar picks up the change.
            let standard = bar.standardAppearance.copy()
            change(standard)
            bar.standardAppearance = standard
            if let appearance = bar.scrollEdgeAppearance?.copy() {
                change(appearance)
                bar.scrollEdgeAppearance = appearance
            }
            if let appearance = bar.compactAppearance?.copy() {
                change(appearance)
                bar.compactAppearance = appearance
            }
            if let appearance = bar.compactScrollEdgeAppearance?.copy() {
                change(appearance)
                bar.compactScrollEdgeAppearance = appearance
            }
        }
    }
}
