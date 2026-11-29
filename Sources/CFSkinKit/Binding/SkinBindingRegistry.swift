//
//  SkinBindingRegistry.swift
//  CFSkinKit
//
//  Weak table of every store, replayed on each change.
//

import Foundation

@MainActor
final class SkinBindingRegistry {

    private let stores = NSHashTable<SkinBindingStore>.weakObjects()

    func register(_ store: SkinBindingStore) {
        stores.add(store)
    }

    /// The number of live stores (for debugging and tests).
    var liveStoreCount: Int {
        stores.allObjects.count
    }

    /// Replays the bindings that depend on `kinds`. Iterates a snapshot, so bindings may be added meanwhile.
    func replay(_ kinds: SkinChangeKind) {
        for store in stores.allObjects {
            store.replay(kinds)
        }
    }
}
