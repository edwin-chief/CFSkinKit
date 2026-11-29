//
//  SkinStorage.swift
//  CFSkinKit
//

import Foundation

/// Persists the three settings. Provide your own implementation to use another store, or in tests.
public protocol SkinStorage: AnyObject {
    func string(forKey key: String) -> String?
    func set(_ value: String?, forKey key: String)
}

/// The default ``SkinStorage``, backed by `UserDefaults`. Keys use the `cfskin.` prefix.
public final class UserDefaultsSkinStorage: SkinStorage {
    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public func string(forKey key: String) -> String? {
        defaults.string(forKey: key)
    }

    public func set(_ value: String?, forKey key: String) {
        defaults.set(value, forKey: key)
    }
}

/// Storage keys.
enum SkinStorageKey {
    static let language = "cfskin.language"
    static let theme = "cfskin.theme"
    static let fontSize = "cfskin.fontSize"
}
