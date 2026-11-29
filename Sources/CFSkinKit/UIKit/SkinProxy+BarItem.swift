//
//  SkinProxy+BarItem.swift
//  CFSkinKit
//
//  Navigation items and bar items, which are not views.
//

import UIKit

public extension SkinProxy where Base: UINavigationItem {

    /// Binds `title`.
    @discardableResult
    func title(_ text: SkinText) -> SkinProxy<Base> {
        bind(SkinBindingID("title"), .language) { $0.title = text.resolved }
    }
}

public extension SkinProxy where Base: UIBarItem {

    /// Binds `title` of a `UITabBarItem` or `UIBarButtonItem`.
    @discardableResult
    func title(_ text: SkinText) -> SkinProxy<Base> {
        bind(SkinBindingID("title"), .language) { $0.title = text.resolved }
    }

    /// Binds `image`.
    @discardableResult
    func image(_ image: SkinImage) -> SkinProxy<Base> {
        bind(SkinBindingID("image"), .theme) { $0.image = image.resolved }
    }
}

public extension SkinProxy where Base: UITabBarItem {

    /// Binds `selectedImage`.
    @discardableResult
    func selectedImage(_ image: SkinImage) -> SkinProxy<Base> {
        bind(SkinBindingID("selectedImage"), .theme) { $0.selectedImage = image.resolved }
    }

    /// Binds `badgeColor`.
    @discardableResult
    func badgeColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("badgeColor"), .theme) { $0.badgeColor = color.resolved }
    }
}

public extension SkinProxy where Base: UIBarButtonItem {

    /// Binds `tintColor`.
    @discardableResult
    func tintColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("tintColor"), .theme) { $0.tintColor = color.resolved }
    }
}
