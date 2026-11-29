//
//  SkinProxy+UIButton.swift
//  CFSkinKit
//

import UIKit

public extension SkinProxy where Base: UIButton {

    /// Binds the title for a control state. Each state is bound independently.
    @discardableResult
    func title(_ text: SkinText, for state: UIControl.State = .normal) -> SkinProxy<Base> {
        bind(SkinBindingID("title", qualifier: Int(state.rawValue)), .language) {
            $0.setTitle(text.resolved, for: state)
        }
    }

    /// Binds the title color for a control state.
    @discardableResult
    func titleColor(_ color: SkinColor, for state: UIControl.State = .normal) -> SkinProxy<Base> {
        bind(SkinBindingID("titleColor", qualifier: Int(state.rawValue)), .theme) {
            $0.setTitleColor(color.resolved, for: state)
        }
    }

    /// Binds the image for a control state.
    @discardableResult
    func image(_ image: SkinImage, for state: UIControl.State = .normal) -> SkinProxy<Base> {
        bind(SkinBindingID("image", qualifier: Int(state.rawValue)), .theme) {
            $0.setImage(image.resolved, for: state)
        }
    }

    /// Binds the title label font.
    @discardableResult
    func font(_ font: SkinFont) -> SkinProxy<Base> {
        bind(SkinBindingID("font"), .fontSize) { $0.titleLabel?.font = font.resolved }
    }
}
