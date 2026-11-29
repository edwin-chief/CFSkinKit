//
//  SkinLanguageBundle.swift
//  CFSkinKit
//
//  Loads and caches one bundle per `.lproj`, looks up and formats texts.
//  It does not rely on the system localization of `Bundle.main`, so the language
//  can be switched at runtime.
//

import Foundation

@MainActor
final class SkinLanguageBundle {

    // MARK: - Properties

    private let resourceBundle: Bundle
    private let table: String
    private let fallbackLanguage: SkinLanguage
    private var bundles: [String: Bundle] = [:]
    private let cache: NSCache<NSString, NSString> = {
        let cache = NSCache<NSString, NSString>()
        cache.countLimit = 5000
        return cache
    }()

    /// Sentinel used to detect a missing key.
    private static let missingSentinel = "\u{1}cfskin.missing\u{1}"

    // MARK: - Init

    init(resourceBundle: Bundle, table: String, fallbackLanguage: SkinLanguage) {
        self.resourceBundle = resourceBundle
        self.table = table
        self.fallbackLanguage = fallbackLanguage
    }

    // MARK: - Lookup

    /// Returns the unformatted text. Order: requested language → fallback language → the key itself.
    func rawString(forKey key: String, language: SkinLanguage) -> String {
        let cacheKey = "\(language.code)|\(key)" as NSString
        if let cached = cache.object(forKey: cacheKey) {
            return cached as String
        }
        let value = lookup(key, in: language) ?? lookup(key, in: fallbackLanguage) ?? key
        cache.setObject(value as NSString, forKey: cacheKey)
        return value
    }

    /// Returns the text formatted with its arguments.
    func string(for text: SkinText, language: SkinLanguage) -> String {
        let format = rawString(forKey: text.key, language: language)
        guard !text.arguments.isEmpty else { return format }
        return Self.safeFormat(format, arguments: text.arguments.map(\.cVarArg))
    }

    // MARK: - Private Methods

    private func lookup(_ key: String, in language: SkinLanguage) -> String? {
        guard let bundle = bundle(for: language) else { return nil }
        let value = bundle.localizedString(forKey: key, value: Self.missingSentinel, table: table)
        return value == Self.missingSentinel ? nil : value
    }

    private func bundle(for language: SkinLanguage) -> Bundle? {
        if let cached = bundles[language.code] {
            return cached
        }
        guard let path = resourceBundle.path(forResource: language.code, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            return nil
        }
        bundles[language.code] = bundle
        return bundle
    }

    /// Returns the format unchanged when it contains a C string specifier (`%s`),
    /// because formatting a Swift string with `%s` crashes.
    static func safeFormat(_ format: String, arguments: [CVarArg]) -> String {
        if format.range(of: "%\\d*\\$?s", options: .regularExpression) != nil {
            return format
        }
        return String(format: format, arguments: arguments)
    }
}
