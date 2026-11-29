//
//  Skin.swift
//  CFSkinKit
//

import Combine
import UIKit

/// The single entry point of CFSkinKit.
///
/// `Skin` exposes three settings. Assigning any of them takes effect immediately,
/// is persisted automatically, and updates every bound view without a manual reload:
///
/// ```swift
/// Skin.language = .simplifiedChinese
/// Skin.theme    = .dark
/// Skin.fontSize = .large
/// ```
///
/// Call ``configure(_:)`` once before using the library.
@MainActor
public enum Skin {

    // MARK: - Configure

    /// Configures the library. Call it once, as early as possible (for example at app launch).
    ///
    /// Persisted settings are restored, and all existing bindings are refreshed.
    /// Without a configuration the library falls back to English only and `Bundle.main`.
    public static func configure(_ configuration: SkinConfiguration) {
        SkinCenter.shared.configure(configuration)
    }

    // MARK: - Settings

    /// The current language. Assigning a new value updates all text bindings.
    public static var language: SkinLanguage {
        get { SkinCenter.shared.language }
        set { SkinCenter.shared.setLanguage(newValue) }
    }

    /// The current appearance. Assigning a new value updates all color and image bindings.
    ///
    /// Non-`system` values are applied through `overrideUserInterfaceStyle` on every window,
    /// so they affect the whole app, including views that do not use CFSkinKit.
    public static var theme: SkinTheme {
        get { SkinCenter.shared.theme }
        set { SkinCenter.shared.setTheme(newValue) }
    }

    /// The current font size step. Assigning a new value updates all font bindings.
    public static var fontSize: SkinFontSize {
        get { SkinCenter.shared.fontSize }
        set { SkinCenter.shared.setFontSize(newValue) }
    }

    /// The languages passed to ``configure(_:)``. Useful for building a language picker.
    public static var availableLanguages: [SkinLanguage] {
        SkinCenter.shared.configuration.languages
    }

    // MARK: - Observation

    /// Emits one coalesced ``SkinChange`` after the bindings have been refreshed.
    public static var changes: AnyPublisher<SkinChange, Never> {
        SkinCenter.shared.changes
    }

    /// An `ObservableObject` whose `revision` increases on every change. Used by the SwiftUI helpers.
    public static var observable: SkinObservable {
        SkinCenter.shared.observable
    }

    // MARK: - Helpers

    /// Returns the view's trait collection with the current theme applied.
    ///
    /// Use it to resolve values that do not follow trait changes automatically, such as `CGColor`.
    public static func effectiveTraitCollection(for view: UIView) -> UITraitCollection {
        guard theme != .system else { return view.traitCollection }
        return UITraitCollection(traitsFrom: [
            view.traitCollection,
            UITraitCollection(userInterfaceStyle: theme.userInterfaceStyle)
        ])
    }

    /// Returns a trait collection for the current theme, or for the screen appearance when the theme
    /// follows the system. Use it to resolve colors outside of a view.
    public static func effectiveTraitCollection() -> UITraitCollection {
        let style = theme == .system ? SkinWindowApplier.systemStyle : theme.userInterfaceStyle
        return UITraitCollection(userInterfaceStyle: style)
    }

    /// Applies pending changes synchronously.
    ///
    /// Changes made within the same run loop are normally coalesced and applied on the next one.
    /// Call this in tests, or when you need the views to be updated before the current call returns.
    public static func flushPendingChanges() {
        SkinCenter.shared.flush()
    }
}
