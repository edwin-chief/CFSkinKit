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

    /// Binds `highlightedTextColor`.
    @discardableResult
    func highlightedTextColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("highlightedTextColor"), .theme) { $0.highlightedTextColor = color.resolved }
    }

    /// Binds `shadowColor` (the label's text shadow, not the layer shadow).
    @discardableResult
    func shadowColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("shadowColor"), .theme) { $0.shadowColor = color.resolved }
    }
}
