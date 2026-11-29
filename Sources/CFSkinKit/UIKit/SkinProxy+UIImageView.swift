//
//  SkinProxy+UIImageView.swift
//  CFSkinKit
//

import UIKit

public extension SkinProxy where Base: UIImageView {

    /// Binds `image`.
    @discardableResult
    func image(_ image: SkinImage) -> SkinProxy<Base> {
        bind(SkinBindingID("image"), .theme) { $0.image = image.resolved }
    }

    /// Binds `highlightedImage`.
    @discardableResult
    func highlightedImage(_ image: SkinImage) -> SkinProxy<Base> {
        bind(SkinBindingID("highlightedImage"), .theme) { $0.highlightedImage = image.resolved }
    }
}
