//
//  SkinChange.swift
//  CFSkinKit
//

import Foundation

/// The settings a change or a binding depends on.
///
/// Each descriptor type decides which kind it follows:
/// colors and images follow ``theme``, texts follow ``language``, fonts follow ``fontSize``.
public struct SkinChangeKind: OptionSet, Hashable, Sendable {
    public let rawValue: Int

    public init(rawValue: Int) {
        self.rawValue = rawValue
    }

    /// `Skin.language` changed.
    public static let language = SkinChangeKind(rawValue: 1 << 0)
    /// `Skin.theme` changed (or the system appearance changed while following the system).
    public static let theme = SkinChangeKind(rawValue: 1 << 1)
    /// `Skin.fontSize` changed.
    public static let fontSize = SkinChangeKind(rawValue: 1 << 2)
    /// All of the above.
    public static let all: SkinChangeKind = [.language, .theme, .fontSize]
}

/// A coalesced change event, emitted by ``Skin/changes``.
public struct SkinChange: Hashable, Sendable {
    /// The settings that changed.
    public let kinds: SkinChangeKind
    /// A monotonically increasing number, incremented on every event.
    public let revision: Int

    public init(kinds: SkinChangeKind, revision: Int) {
        self.kinds = kinds
        self.revision = revision
    }
}
