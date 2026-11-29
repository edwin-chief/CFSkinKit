//
//  SkinProxy+UITabBar.swift
//  CFSkinKit
//

import UIKit

/// Tab bar bindings, applied through `UITabBarAppearance`.
///
/// Each binding updates `standardAppearance`, and also `scrollEdgeAppearance` when it is set.
/// Item bindings update the stacked, inline and compact inline layouts.
public extension SkinProxy where Base: UITabBar {

    /// Binds the bar background color.
    @discardableResult
    func barBackgroundColor(_ color: SkinColor) -> SkinProxy<Base> {
        updateAppearances("barBackgroundColor", .theme) { $0.backgroundColor = color.resolved }
    }

    /// Binds the color of the hairline above the bar.
    @discardableResult
    func barShadowColor(_ color: SkinColor) -> SkinProxy<Base> {
        updateAppearances("barShadowColor", .theme) { $0.shadowColor = color.resolved }
    }

    /// Binds the item title color for a state (`.normal`, `.selected`, `.disabled` or `.focused`).
    @discardableResult
    func itemTitleColor(_ color: SkinColor, for state: UIControl.State = .normal) -> SkinProxy<Base> {
        updateItems("itemTitleColor", state, .theme) { $0.titleTextAttributes[.foregroundColor] = color.resolved }
    }

    /// Binds the item title font for a state.
    @discardableResult
    func itemTitleFont(_ font: SkinFont, for state: UIControl.State = .normal) -> SkinProxy<Base> {
        updateItems("itemTitleFont", state, .fontSize) { $0.titleTextAttributes[.font] = font.resolved }
    }

    /// Binds the item icon color for a state.
    @discardableResult
    func itemIconColor(_ color: SkinColor, for state: UIControl.State = .normal) -> SkinProxy<Base> {
        updateItems("itemIconColor", state, .theme) { $0.iconColor = color.resolved }
    }

    /// Binds `unselectedItemTintColor`. (`tintColor` is available on every view.)
    @discardableResult
    func unselectedItemTintColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("unselectedItemTintColor"), .theme) { $0.unselectedItemTintColor = color.resolved }
    }

    private func updateAppearances(
        _ name: String,
        _ kinds: SkinChangeKind,
        qualifier: Int = 0,
        _ change: @escaping @MainActor (UITabBarAppearance) -> Void
    ) -> SkinProxy<Base> {
        bind(SkinBindingID("tabBar.\(name)", qualifier: qualifier), kinds) { bar in
            let standard = bar.standardAppearance.copy()
            change(standard)
            bar.standardAppearance = standard
            if let appearance = bar.scrollEdgeAppearance?.copy() {
                change(appearance)
                bar.scrollEdgeAppearance = appearance
            }
        }
    }

    private func updateItems(
        _ name: String,
        _ state: UIControl.State,
        _ kinds: SkinChangeKind,
        _ change: @escaping @MainActor (UITabBarItemStateAppearance) -> Void
    ) -> SkinProxy<Base> {
        updateAppearances(name, kinds, qualifier: Int(state.rawValue)) { appearance in
            for layout in [appearance.stackedLayoutAppearance, appearance.inlineLayoutAppearance,
                           appearance.compactInlineLayoutAppearance] {
                change(layout.itemState(for: state))
            }
        }
    }
}

private extension UITabBarItemAppearance {
    func itemState(for state: UIControl.State) -> UITabBarItemStateAppearance {
        switch state {
        case .selected: return selected
        case .disabled: return disabled
        case .focused: return focused
        default: return normal
        }
    }
}
