//
//  SkinProxy+UISegmentedControl.swift
//  CFSkinKit
//

import UIKit

public extension SkinProxy where Base: UISegmentedControl {

    /// Binds the title of a segment. The segment must already exist.
    @discardableResult
    func title(_ text: SkinText, forSegmentAt index: Int) -> SkinProxy<Base> {
        bind(SkinBindingID("segmentTitle", qualifier: index), .language) { control in
            guard index < control.numberOfSegments else { return }
            control.setTitle(text.resolved, forSegmentAt: index)
        }
    }

    /// Binds the image of a segment. The segment must already exist.
    @discardableResult
    func image(_ image: SkinImage, forSegmentAt index: Int) -> SkinProxy<Base> {
        bind(SkinBindingID("segmentImage", qualifier: index), .theme) { control in
            guard index < control.numberOfSegments else { return }
            control.setImage(image.resolved, forSegmentAt: index)
        }
    }

    /// Binds `selectedSegmentTintColor`.
    @discardableResult
    func selectedSegmentTintColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("selectedSegmentTintColor"), .theme) { $0.selectedSegmentTintColor = color.resolved }
    }

    /// Binds the title color for a control state (for example `.normal` or `.selected`).
    @discardableResult
    func titleColor(_ color: SkinColor, for state: UIControl.State = .normal) -> SkinProxy<Base> {
        bind(SkinBindingID("segmentTitleColor", qualifier: Int(state.rawValue)), .theme) {
            $0.mergeTitleTextAttributes([.foregroundColor: color.resolved], for: state)
        }
    }

    /// Binds the title font for a control state.
    @discardableResult
    func titleFont(_ font: SkinFont, for state: UIControl.State = .normal) -> SkinProxy<Base> {
        bind(SkinBindingID("segmentTitleFont", qualifier: Int(state.rawValue)), .fontSize) {
            $0.mergeTitleTextAttributes([.font: font.resolved], for: state)
        }
    }
}

private extension UISegmentedControl {
    /// Color and font are bound separately, so each binding only replaces its own attribute.
    func mergeTitleTextAttributes(_ attributes: [NSAttributedString.Key: Any], for state: UIControl.State) {
        var merged = titleTextAttributes(for: state) ?? [:]
        merged.merge(attributes) { _, new in new }
        setTitleTextAttributes(merged, for: state)
    }
}
