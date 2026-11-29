//
//  SkinProxy+UISearchBar.swift
//  CFSkinKit
//

import UIKit

public extension SkinProxy where Base: UISearchBar {

    /// Binds `placeholder`.
    @discardableResult
    func placeholder(_ text: SkinText) -> SkinProxy<Base> {
        bind(SkinBindingID("placeholder"), .language) { $0.placeholder = text.resolved }
    }

    /// Binds a placeholder with its own color, and optionally font, on the search text field.
    ///
    /// Replaces a binding made with `placeholder(_:)`.
    @discardableResult
    func placeholder(_ text: SkinText, color: SkinColor, font: SkinFont? = nil) -> SkinProxy<Base> {
        bind(SkinBindingID("placeholder"), NSAttributedString.styledKinds(color: color, font: font)) {
            $0.searchTextField.attributedPlaceholder = .styled(text, color: color, font: font)
        }
    }

    /// Binds the text color of the search text field.
    @discardableResult
    func textColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("textColor"), .theme) { $0.searchTextField.textColor = color.resolved }
    }

    /// Binds the font of the search text field.
    @discardableResult
    func font(_ font: SkinFont) -> SkinProxy<Base> {
        bind(SkinBindingID("font"), .fontSize) { $0.searchTextField.font = font.resolved }
    }

    /// Binds the background color of the search text field.
    @discardableResult
    func searchFieldBackgroundColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("searchFieldBackgroundColor"), .theme) {
            $0.searchTextField.backgroundColor = color.resolved
        }
    }

    /// Binds `barTintColor`.
    @discardableResult
    func barTintColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("barTintColor"), .theme) { $0.barTintColor = color.resolved }
    }
}
