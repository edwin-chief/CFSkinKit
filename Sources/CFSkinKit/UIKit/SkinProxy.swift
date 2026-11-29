//
//  SkinProxy.swift
//  CFSkinKit
//

import UIKit

/// Types that expose the ``SkinCompatible/skin`` namespace. Every `NSObject` conforms.
public protocol SkinCompatible: NSObject {}

extension NSObject: SkinCompatible {}

public extension SkinCompatible {
    /// The binding namespace.
    ///
    /// Every method applies its value immediately and again whenever the setting it follows changes:
    ///
    /// ```swift
    /// label.skin
    ///     .text(.welcome_title)
    ///     .textColor(.textPrimary)
    ///     .font(.body16)
    /// ```
    @MainActor
    var skin: SkinProxy<Self> {
        SkinProxy(base: self)
    }
}

/// The binding namespace of an object. Obtain it through `object.skin`.
///
/// - Bindings are released together with the object; there is nothing to unbind.
/// - Binding the same property again replaces the previous binding.
@MainActor
public struct SkinProxy<Base: NSObject> {

    /// The bound object.
    public let base: Base

    init(base: Base) {
        self.base = base
    }

    /// Sets (or replaces) a binding and applies it immediately.
    @discardableResult
    func bind(
        _ id: SkinBindingID,
        _ dimensions: SkinChangeKind,
        _ apply: @escaping @MainActor (Base) -> Void
    ) -> SkinProxy<Base> {
        let binding = SkinBinding(dimensions: dimensions) { object in
            guard let target = object as? Base else { return }
            apply(target)
        }
        SkinBindingStore.store(for: base).set(id, binding)
        return self
    }

    /// Runs `handler` now and whenever one of `kinds` changes.
    ///
    /// Use it for anything the built-in methods do not cover, such as `attributedText` or charts.
    ///
    /// ```swift
    /// label.skin.onChange([.language, .theme]) { label in
    ///     label.attributedText = makeAttributedTitle()
    /// }
    /// ```
    ///
    /// - The call site (file, line and column) identifies the binding, so calling the same line
    ///   repeatedly (for example in `configure(with:)`) replaces it instead of adding up.
    /// - `handler` receives the object. Do not capture the object or `self` strongly inside it.
    @discardableResult
    public func onChange(
        _ kinds: SkinChangeKind = .all,
        file: StaticString = #fileID,
        line: UInt = #line,
        column: UInt = #column,
        _ handler: @escaping @MainActor (Base) -> Void
    ) -> SkinProxy<Base> {
        bind(SkinBindingID("onChange|\(file)|\(line)|\(column)"), kinds, handler)
    }
}
