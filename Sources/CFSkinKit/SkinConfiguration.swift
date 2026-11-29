//
//  SkinConfiguration.swift
//  CFSkinKit
//

import Foundation

/// The configuration passed to ``Skin/configure(_:)``.
public struct SkinConfiguration {

    /// The languages your app supports. CFSkinKit does not hard-code any language.
    public var languages: [SkinLanguage]
    /// The default language, also used as the fallback when a text is missing.
    public var defaultLanguage: SkinLanguage
    /// Aliases from system language codes to supported codes, for example `["zh-HK": "zh-Hant"]`.
    ///
    /// Used on first launch to pick the language that best matches the system preferences.
    public var languageAliases: [String: String]
    /// The bundle that contains the asset catalogs and `.lproj` folders.
    public var resourceBundle: Bundle
    /// The strings table name (without extension).
    public var stringsTable: String
    /// Where the three settings are persisted.
    public var storage: SkinStorage
    /// The preferred system language codes. Injectable for tests.
    public var preferredLanguageCodes: () -> [String]

    /// Creates a configuration.
    ///
    /// - Parameters:
    ///   - languages: The supported languages. Each `code` must match an `.lproj` folder name.
    ///   - defaultLanguage: The fallback language. Defaults to the first element of `languages`.
    ///   - languageAliases: Aliases from system language codes to supported codes.
    ///   - resourceBundle: The bundle containing the resources. Defaults to `Bundle.main`.
    ///   - stringsTable: The strings table name. Defaults to `"Localizable"`.
    ///   - storage: The persistence. Defaults to `UserDefaults.standard` with the `cfskin.` key prefix.
    ///   - preferredLanguageCodes: The system language preferences. Defaults to `Locale.preferredLanguages`.
    public init(
        languages: [SkinLanguage],
        defaultLanguage: SkinLanguage? = nil,
        languageAliases: [String: String] = [:],
        resourceBundle: Bundle = .main,
        stringsTable: String = "Localizable",
        storage: SkinStorage = UserDefaultsSkinStorage(),
        preferredLanguageCodes: @escaping () -> [String] = { Locale.preferredLanguages }
    ) {
        let fallback = SkinLanguage(code: "en", displayName: "English")
        let list = languages.isEmpty ? [fallback] : languages
        self.languages = list
        self.defaultLanguage = defaultLanguage ?? list[0]
        self.languageAliases = languageAliases
        self.resourceBundle = resourceBundle
        self.stringsTable = stringsTable
        self.storage = storage
        self.preferredLanguageCodes = preferredLanguageCodes
    }

    /// The configuration used before `Skin.configure(_:)` is called.
    static var `default`: SkinConfiguration {
        SkinConfiguration(languages: [])
    }

    func language(forCode code: String) -> SkinLanguage? {
        languages.first { $0.code.caseInsensitiveCompare(code) == .orderedSame }
    }

    /// Matches the system preferences against the supported languages.
    /// Each preferred code is retried with its trailing region/script subtags removed.
    func systemMatchedLanguage() -> SkinLanguage? {
        for preferred in preferredLanguageCodes() {
            var parts = preferred.split(separator: "-").map(String.init)
            while !parts.isEmpty {
                let candidate = parts.joined(separator: "-")
                if let alias = languageAliases[candidate], let language = language(forCode: alias) {
                    return language
                }
                if let language = language(forCode: candidate) {
                    return language
                }
                parts.removeLast()
            }
        }
        return nil
    }
}
