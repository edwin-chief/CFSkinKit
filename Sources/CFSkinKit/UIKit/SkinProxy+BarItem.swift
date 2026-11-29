//
//  SkinProxy+BarItem.swift
//  CFSkinKit
//
//  Titles of navigation items and bar items, which are not views.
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
}
