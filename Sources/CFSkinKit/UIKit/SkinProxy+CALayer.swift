//
//  SkinProxy+CALayer.swift
//  CFSkinKit
//

import UIKit

/// Bindings for layer colors. Obtain it through `view.skin.layer`.
///
/// `CGColor` does not follow trait changes, so these bindings resolve the color again
/// for the view's appearance every time the theme changes.
@MainActor
public struct SkinLayerProxy<Base: UIView> {

    let proxy: SkinProxy<Base>

    /// Binds `layer.borderColor`.
    @discardableResult
    public func borderColor(_ color: SkinColor) -> SkinLayerProxy<Base> {
        proxy.bind(SkinBindingID("layer.borderColor"), .theme) {
            $0.layer.borderColor = color.cgColor(for: $0)
        }
        return self
    }

    /// Binds `layer.backgroundColor`.
    @discardableResult
    public func backgroundColor(_ color: SkinColor) -> SkinLayerProxy<Base> {
        proxy.bind(SkinBindingID("layer.backgroundColor"), .theme) {
            $0.layer.backgroundColor = color.cgColor(for: $0)
        }
        return self
    }

    /// Binds `layer.shadowColor`.
    @discardableResult
    public func shadowColor(_ color: SkinColor) -> SkinLayerProxy<Base> {
        proxy.bind(SkinBindingID("layer.shadowColor"), .theme) {
            $0.layer.shadowColor = color.cgColor(for: $0)
        }
        return self
    }
}
