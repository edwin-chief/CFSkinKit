//
//  SkinProxy+UITextField.swift
//  CFSkinKit
//

import UIKit

public extension SkinProxy where Base: UITextField {

    /// Binds `placeholder`.
    @discardableResult
    func placeholder(_ text: SkinText) -> SkinProxy<Base> {
        bind(SkinBindingID("placeholder"), .language) { $0.placeholder = text.resolved }
    }

    /// Binds a placeholder with its own color, and optionally font, through `attributedPlaceholder`.
    ///
    /// Replaces a binding made with `placeholder(_:)`.
    @discardableResult
    func placeholder(_ text: SkinText, color: SkinColor, font: SkinFont? = nil) -> SkinProxy<Base> {
        bind(SkinBindingID("placeholder"), NSAttributedString.styledKinds(color: color, font: font)) {
            $0.attributedPlaceholder = .styled(text, color: color, font: font)
        }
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

extension NSAttributedString {
    /// A string built from a text, a color and an optional font.
    @MainActor
    static func styled(_ text: SkinText, color: SkinColor?, font: SkinFont?) -> NSAttributedString {
        var attributes: [NSAttributedString.Key: Any] = [:]
        if let color { attributes[.foregroundColor] = color.resolved }
        if let font { attributes[.font] = font.resolved }
        return NSAttributedString(string: text.resolved, attributes: attributes)
    }

    /// The change kinds a styled string depends on.
    static func styledKinds(color: SkinColor?, font: SkinFont?) -> SkinChangeKind {
        var kinds: SkinChangeKind = .language
        if color != nil { kinds.insert(.theme) }
        if font != nil { kinds.insert(.fontSize) }
        return kinds
    }
}
