//
//  SkinProxy+UILabel.swift
//  CFSkinKit
//

import UIKit

public extension SkinProxy where Base: UILabel {

    /// Binds `text`.
    @discardableResult
    func text(_ text: SkinText) -> SkinProxy<Base> {
        bind(SkinBindingID("text"), .language) { $0.text = text.resolved }
    }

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
