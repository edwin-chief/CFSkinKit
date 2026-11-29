//
//  SkinBindingStore.swift
//  CFSkinKit
//
//  The bindings of one object, attached as an associated object and released with it.
//

import ObjectiveC
import UIKit

@MainActor
final class SkinBindingStore: NSObject {

    // MARK: - Properties

    /// The associated object key. Only its address is used; main-actor isolation keeps it Swift 6 safe.
    private static var associationKey: UInt8 = 0

    /// The owning object, held weakly to avoid a retain cycle.
    private(set) weak var owner: AnyObject?
    private var bindings: [SkinBindingID: SkinBinding] = [:]

    // MARK: - Init

    init(owner: AnyObject) {
        self.owner = owner
        super.init()
    }

    // MARK: - Lookup

    /// Returns the store of `object`, creating and registering it if needed.
    static func store(for object: AnyObject) -> SkinBindingStore {
        if let existing = objc_getAssociatedObject(object, &Self.associationKey) as? SkinBindingStore {
            return existing
        }
        let store = SkinBindingStore(owner: object)
        objc_setAssociatedObject(object, &Self.associationKey, store, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        SkinCenter.shared.registry.register(store)
        return store
    }

    // MARK: - Bindings

    var bindingCount: Int { bindings.count }

    /// Sets (or replaces) a binding and applies it immediately.
    func set(_ id: SkinBindingID, _ binding: SkinBinding) {
        bindings[id] = binding
        if let owner {
            binding.apply(owner)
        }
    }

    /// Replays the bindings that depend on `kinds`.
    func replay(_ kinds: SkinChangeKind) {
        guard let owner else { return }
        for binding in bindings.values where !binding.dimensions.isDisjoint(with: kinds) {
            binding.apply(owner)
        }
    }
}
