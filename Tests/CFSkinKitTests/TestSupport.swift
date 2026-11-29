//
//  TestSupport.swift
//  CFSkinKitTests
//

import Foundation
@testable import CFSkinKit

final class InMemorySkinStorage: SkinStorage {
    var values: [String: String] = [:]

    func string(forKey key: String) -> String? { values[key] }

    func set(_ value: String?, forKey key: String) { values[key] = value }
}

enum TestLanguage {
    static let en = SkinLanguage(code: "en", displayName: "English")
    static let zhHans = SkinLanguage(code: "zh-Hans", displayName: "简体中文")
    static let zhHant = SkinLanguage(code: "zh-Hant", displayName: "繁體中文")
}

@MainActor
enum TestSupport {
    /// Configures Skin with the fixture resources and an in-memory storage, and returns the storage.
    @discardableResult
    static func configure(
        storage: InMemorySkinStorage = InMemorySkinStorage(),
        preferred: [String] = ["en"]
    ) -> InMemorySkinStorage {
        Skin.configure(SkinConfiguration(
            languages: [TestLanguage.en, TestLanguage.zhHans, TestLanguage.zhHant],
            defaultLanguage: TestLanguage.en,
            languageAliases: ["zh-HK": "zh-Hant"],
            resourceBundle: Bundle.module,
            storage: storage,
            preferredLanguageCodes: { preferred }
        ))
        Skin.flushPendingChanges()
        return storage
    }
}
