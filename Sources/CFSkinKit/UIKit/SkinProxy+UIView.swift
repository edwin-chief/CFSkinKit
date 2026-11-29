//
//  SkinProxy+UIView.swift
//  CFSkinKit
//

import UIKit

public extension SkinProxy where Base: UIView {

    /// Binds `backgroundColor`.
    @discardableResult
    func backgroundColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("backgroundColor"), .theme) { $0.backgroundColor = color.resolved }
    }

    /// Binds `tintColor`.
    @discardableResult
    func tintColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("tintColor"), .theme) { $0.tintColor = color.resolved }
    }

    /// Bindings for the view's layer colors (`CGColor`).
    var layer: SkinLayerProxy<Base> {
        SkinLayerProxy(proxy: self)
    }
}
