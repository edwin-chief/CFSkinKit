//
//  SkinProxy+Layers.swift
//  CFSkinKit
//
//  Bindings on layers themselves, for layers you create (charts, gradients, shapes).
//  A layer has no trait collection, so colors are resolved with `Skin.theme`, or with the
//  screen appearance when the theme follows the system. For the layer of a view, prefer
//  `view.skin.layer`, which resolves colors for the view's own appearance.
//

import QuartzCore
import UIKit

public extension SkinProxy where Base: CALayer {

    /// Binds `backgroundColor`.
    @discardableResult
    func backgroundColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("layer.backgroundColor"), .theme) { $0.backgroundColor = color.cgColor }
    }

    /// Binds `borderColor`.
    @discardableResult
    func borderColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("layer.borderColor"), .theme) { $0.borderColor = color.cgColor }
    }

    /// Binds `shadowColor`.
    @discardableResult
    func shadowColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("layer.shadowColor"), .theme) { $0.shadowColor = color.cgColor }
    }
}

public extension SkinProxy where Base: CAShapeLayer {

    /// Binds `fillColor`.
    @discardableResult
    func fillColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("shape.fillColor"), .theme) { $0.fillColor = color.cgColor }
    }

    /// Binds `strokeColor`.
    @discardableResult
    func strokeColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("shape.strokeColor"), .theme) { $0.strokeColor = color.cgColor }
    }
}

public extension SkinProxy where Base: CAGradientLayer {

    /// Binds `colors`, in order.
    @discardableResult
    func colors(_ colors: [SkinColor]) -> SkinProxy<Base> {
        bind(SkinBindingID("gradient.colors"), .theme) { layer in
            layer.colors = colors.map(\.cgColor)
        }
    }
}
