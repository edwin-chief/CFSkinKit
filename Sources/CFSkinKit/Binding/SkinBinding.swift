//
//  SkinBinding.swift
//  CFSkinKit
//
//  A binding: the settings it depends on and how to write the current value back to its object.
//

import Foundation

/// Identifies a binding on one object. A binding with the same identifier replaces the previous one.
struct SkinBindingID: Hashable {
    let name: String
    let qualifier: Int

    init(_ name: String, qualifier: Int = 0) {
        self.name = name
        self.qualifier = qualifier
    }
}

struct SkinBinding {
    /// The settings this binding follows. Replay is filtered by them.
    let dimensions: SkinChangeKind
    /// Writes the current value to the object. The object is passed in, never captured.
    let apply: @MainActor (AnyObject) -> Void
}
