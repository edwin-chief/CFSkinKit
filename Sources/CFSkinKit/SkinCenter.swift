//
//  SkinCenter.swift
//  CFSkinKit
//
//  Internal state: holds the three settings, coalesces changes, drives binding replay
//  and caches resolved values. Only `Skin` is exposed to users.
//

import Combine
import Foundation
import UIKit

/// An `ObservableObject` that publishes a new ``revision`` after every change.
///
/// SwiftUI views observe it to re-evaluate their body when a setting changes.
@MainActor
public final class SkinObservable: ObservableObject {
    /// Increases monotonically after every coalesced change.
    @Published public internal(set) var revision: Int = 0
}

@MainActor
final class SkinCenter {

    // MARK: - Properties

    static let shared = SkinCenter()

    private(set) var configuration: SkinConfiguration = .default
    private(set) var language: SkinLanguage
    private(set) var theme: SkinTheme = .system
    private(set) var fontSize: SkinFontSize = .regular
    private(set) var revision: Int = 0

    let registry = SkinBindingRegistry()
    let observable = SkinObservable()

    private var languageBundle: SkinLanguageBundle
    /// Resolution caches, so that replaying thousands of bindings resolves each descriptor once.
    private var colorCache: [SkinColor: UIColor] = [:]
    private var fontCache: [SkinFont: UIFont] = [:]
    private var pendingKinds: SkinChangeKind = []
    private var isFlushScheduled = false
    private var hasAppliedWindowOverride = false
    private var lastSystemStyle: UIUserInterfaceStyle = .unspecified
    private let subject = PassthroughSubject<SkinChange, Never>()

    var changes: AnyPublisher<SkinChange, Never> {
        subject.eraseToAnyPublisher()
    }

    // MARK: - Init

    private init() {
        let config = SkinConfiguration.default
        language = config.defaultLanguage
        languageBundle = SkinLanguageBundle(
            resourceBundle: config.resourceBundle,
            table: config.stringsTable,
            fallbackLanguage: config.defaultLanguage
        )
        observeSystemNotifications()
    }

    // MARK: - Configure

    func configure(_ configuration: SkinConfiguration) {
        self.configuration = configuration
        languageBundle = SkinLanguageBundle(
            resourceBundle: configuration.resourceBundle,
            table: configuration.stringsTable,
            fallbackLanguage: configuration.defaultLanguage
        )

        let storage = configuration.storage
        language = storage.string(forKey: SkinStorageKey.language).flatMap(configuration.language(forCode:))
            ?? configuration.systemMatchedLanguage()
            ?? configuration.defaultLanguage
        theme = storage.string(forKey: SkinStorageKey.theme).flatMap(SkinTheme.init(rawValue:)) ?? .system
        fontSize = storage.string(forKey: SkinStorageKey.fontSize).flatMap(SkinFontSize.init(rawValue:)) ?? .regular

        colorCache.removeAll()
        fontCache.removeAll()
        applyThemeToWindows()
        markChanged(.all)
    }

    // MARK: - Setters

    func setLanguage(_ newValue: SkinLanguage) {
        guard newValue != language else { return }
        language = newValue
        configuration.storage.set(newValue.code, forKey: SkinStorageKey.language)
        markChanged(.language)
    }

    func setTheme(_ newValue: SkinTheme) {
        guard newValue != theme else { return }
        theme = newValue
        configuration.storage.set(newValue.rawValue, forKey: SkinStorageKey.theme)
        // The window appearance must change before replay, otherwise CGColors resolve with the old style.
        applyThemeToWindows()
        markChanged(.theme)
    }

    func setFontSize(_ newValue: SkinFontSize) {
        guard newValue != fontSize else { return }
        fontSize = newValue
        fontCache.removeAll()
        configuration.storage.set(newValue.rawValue, forKey: SkinStorageKey.fontSize)
        markChanged(.fontSize)
    }

    // MARK: - Resolve

    func string(for text: SkinText, language: SkinLanguage? = nil) -> String {
        languageBundle.string(for: text, language: language ?? self.language)
    }

    /// Cached color lookup. Dynamic colors follow the appearance themselves, so a theme change
    /// does not invalidate the cache.
    func color(for descriptor: SkinColor) -> UIColor {
        if let cached = colorCache[descriptor] { return cached }
        let resolved = UIColor(named: descriptor.name, in: configuration.resourceBundle, compatibleWith: nil)
            ?? Self.missingColor
        colorCache[descriptor] = resolved
        return resolved
    }

    /// Cached font lookup, invalidated when the font size step changes.
    func font(for descriptor: SkinFont) -> UIFont {
        if let cached = fontCache[descriptor] { return cached }
        let size = descriptor.resolvedSize
        let resolved: UIFont
        if let name = descriptor.name, let font = UIFont(name: name, size: size) {
            resolved = font
        } else {
            // Falls back to the system font with the same weight when a custom font is missing.
            resolved = UIFont.systemFont(ofSize: size, weight: descriptor.weight.uiFontWeight)
        }
        fontCache[descriptor] = resolved
        return resolved
    }

    /// Missing colors are magenta in debug builds so that they are easy to spot.
    private static var missingColor: UIColor {
        #if DEBUG
        return .magenta
        #else
        return .clear
        #endif
    }

    // MARK: - Change Dispatch

    /// Marks a change. Changes within the same run loop are coalesced into a single replay.
    func markChanged(_ kinds: SkinChangeKind) {
        pendingKinds.formUnion(kinds)
        guard !isFlushScheduled else { return }
        isFlushScheduled = true
        DispatchQueue.main.async { [weak self] in
            self?.flush()
        }
    }

    /// Replays pending changes immediately.
    func flush() {
        isFlushScheduled = false
        guard !pendingKinds.isEmpty else { return }
        let kinds = pendingKinds
        pendingKinds = []
        revision += 1
        registry.replay(kinds)
        observable.revision = revision
        subject.send(SkinChange(kinds: kinds, revision: revision))
    }

    // MARK: - Theme

    private func applyThemeToWindows() {
        if theme == .system {
            // Only restore windows that this library has overridden, so other code that sets
            // `overrideUserInterfaceStyle` is left untouched.
            guard hasAppliedWindowOverride else { return }
            SkinWindowApplier.apply(.unspecified)
            hasAppliedWindowOverride = false
        } else {
            SkinWindowApplier.apply(theme.userInterfaceStyle)
            hasAppliedWindowOverride = true
        }
    }

    // MARK: - System Notifications

    private func observeSystemNotifications() {
        let center = NotificationCenter.default
        // Newly visible windows also need the appearance override.
        center.addObserver(forName: UIWindow.didBecomeVisibleNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, self.theme != .system else { return }
                SkinWindowApplier.apply(self.theme.userInterfaceStyle)
            }
        }
        // When following the system, the appearance may change while the app is in the background.
        // Refresh values that do not follow trait changes (such as CGColor) when the app becomes active.
        center.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                let style = SkinWindowApplier.systemStyle
                defer { self.lastSystemStyle = style }
                guard self.theme == .system,
                      self.lastSystemStyle != .unspecified,
                      style != self.lastSystemStyle else { return }
                self.markChanged(.theme)
            }
        }
    }
}
