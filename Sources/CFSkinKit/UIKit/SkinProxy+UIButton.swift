//
//  SkinProxy+UIButton.swift
//  CFSkinKit
//

import UIKit

public extension SkinProxy where Base: UIButton {

    /// Binds the title for a control state. Each state is bound independently.
    ///
    /// Also works for buttons that use a `UIButton.Configuration`: UIKit writes the title into the configuration.
    @discardableResult
    func title(_ text: SkinText, for state: UIControl.State = .normal) -> SkinProxy<Base> {
        bind(SkinBindingID("title", qualifier: Int(state.rawValue)), .language) {
            $0.setTitle(text.resolved, for: state)
        }
    }

    /// Binds the title color for a control state.
    ///
    /// Buttons that use a `UIButton.Configuration` ignore this; use
    /// `skin.configuration.baseForegroundColor(_:)` instead.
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

    /// Binds the background image for a control state.
    @discardableResult
    func backgroundImage(_ image: SkinImage, for state: UIControl.State = .normal) -> SkinProxy<Base> {
        bind(SkinBindingID("backgroundImage", qualifier: Int(state.rawValue)), .theme) {
            $0.setBackgroundImage(image.resolved, for: state)
        }
    }

    /// Binds the title font.
    ///
    /// For buttons that use a `UIButton.Configuration`, the font is applied through
    /// `titleTextAttributesTransformer`, because the configuration overrides `titleLabel.font`.
    @discardableResult
    func font(_ font: SkinFont) -> SkinProxy<Base> {
        bind(SkinBindingID("font"), .fontSize) { button in
            let resolved = font.resolved
            if button.configuration != nil {
                button.configuration?.titleTextAttributesTransformer = .font(resolved)
            } else {
                button.titleLabel?.font = resolved
            }
        }
    }

    /// Bindings for the button's `UIButton.Configuration`.
    ///
    /// Assign the configuration before binding; bindings are skipped while `configuration` is `nil`.
    ///
    /// ```swift
    /// let button = UIButton(configuration: .filled())
    /// button.skin.configuration
    ///     .title(.button_continue)
    ///     .baseForegroundColor(.onAccent)
    ///     .baseBackgroundColor(.accent)
    ///     .titleFont(.body16M)
    /// ```
    var configuration: SkinButtonConfigurationProxy<Base> {
        SkinButtonConfigurationProxy(proxy: self)
    }
}

/// Bindings for `UIButton.Configuration`. Obtain it through `button.skin.configuration`.
@MainActor
public struct SkinButtonConfigurationProxy<Base: UIButton> {

    let proxy: SkinProxy<Base>

    private func update(
        _ name: String,
        _ kinds: SkinChangeKind,
        _ change: @escaping @MainActor (inout UIButton.Configuration) -> Void
    ) -> SkinButtonConfigurationProxy<Base> {
        proxy.bind(SkinBindingID("configuration.\(name)"), kinds) { button in
            guard var configuration = button.configuration else { return }
            change(&configuration)
            button.configuration = configuration
        }
        return self
    }

    /// Binds `title`.
    @discardableResult
    public func title(_ text: SkinText) -> SkinButtonConfigurationProxy<Base> {
        update("title", .language) { $0.title = text.resolved }
    }

    /// Binds `subtitle`.
    @discardableResult
    public func subtitle(_ text: SkinText) -> SkinButtonConfigurationProxy<Base> {
        update("subtitle", .language) { $0.subtitle = text.resolved }
    }

    /// Binds `baseForegroundColor` (title, subtitle and image color).
    @discardableResult
    public func baseForegroundColor(_ color: SkinColor) -> SkinButtonConfigurationProxy<Base> {
        update("baseForegroundColor", .theme) { $0.baseForegroundColor = color.resolved }
    }

    /// Binds `baseBackgroundColor`.
    @discardableResult
    public func baseBackgroundColor(_ color: SkinColor) -> SkinButtonConfigurationProxy<Base> {
        update("baseBackgroundColor", .theme) { $0.baseBackgroundColor = color.resolved }
    }

    /// Binds `image`.
    @discardableResult
    public func image(_ image: SkinImage) -> SkinButtonConfigurationProxy<Base> {
        update("image", .theme) { $0.image = image.resolved }
    }

    /// Binds the title font (through `titleTextAttributesTransformer`).
    @discardableResult
    public func titleFont(_ font: SkinFont) -> SkinButtonConfigurationProxy<Base> {
        update("titleFont", .fontSize) { $0.titleTextAttributesTransformer = .font(font.resolved) }
    }

    /// Binds the subtitle font (through `subtitleTextAttributesTransformer`).
    @discardableResult
    public func subtitleFont(_ font: SkinFont) -> SkinButtonConfigurationProxy<Base> {
        update("subtitleFont", .fontSize) { $0.subtitleTextAttributesTransformer = .font(font.resolved) }
    }
}

extension UIConfigurationTextAttributesTransformer {
    /// A transformer that sets the font.
    static func font(_ font: UIFont) -> UIConfigurationTextAttributesTransformer {
        // Merging a dictionary-based container avoids a key path to `font`, which is not
        // Sendable and is reported under strict concurrency checking.
        let fontAttributes = AttributeContainer([.font: font])
        return UIConfigurationTextAttributesTransformer { attributes in
            attributes.merging(fontAttributes)
        }
    }
}
