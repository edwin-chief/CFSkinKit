//
//  SkinProxy+ScrollViews.swift
//  CFSkinKit
//

import UIKit

public extension SkinProxy where Base: UITableView {

    /// Binds `separatorColor`.
    @discardableResult
    func separatorColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("separatorColor"), .theme) { $0.separatorColor = color.resolved }
    }

    /// Binds `sectionIndexColor`.
    @discardableResult
    func sectionIndexColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("sectionIndexColor"), .theme) { $0.sectionIndexColor = color.resolved }
    }

    /// Sets `backgroundView` to a plain view of the given color.
    ///
    /// Grouped and inset grouped table views draw their background through `backgroundView`,
    /// so `backgroundColor` alone is not always visible.
    @discardableResult
    func backgroundViewColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("backgroundViewColor"), .theme) { $0.backgroundView = .filled(with: color.resolved) }
    }
}

public extension SkinProxy where Base: UICollectionView {

    /// Sets `backgroundView` to a plain view of the given color.
    @discardableResult
    func backgroundViewColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("backgroundViewColor"), .theme) { $0.backgroundView = .filled(with: color.resolved) }
    }
}

private extension UIView {
    static func filled(with color: UIColor) -> UIView {
        let view = UIView()
        view.backgroundColor = color
        return view
    }
}
