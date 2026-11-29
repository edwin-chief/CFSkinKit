//
//  SkinProxy+UITextView.swift
//  CFSkinKit
//

import UIKit

public extension SkinProxy where Base: UITextView {

    /// Binds `textColor`.
    @discardableResult
    func textColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("textColor"), .theme) { $0.textColor = color.resolved }
    }

    /// Binds `font`.
    @discardableResult
    func font(_ font: SkinFont) -> SkinProxy<Base> {
        bind(SkinBindingID("font"), .fontSize) { $0.font = font.resolved }
    }
}
