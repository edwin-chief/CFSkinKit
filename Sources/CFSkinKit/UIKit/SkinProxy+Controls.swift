//
//  SkinProxy+Controls.swift
//  CFSkinKit
//
//  Switches, sliders, progress views, activity indicators, page controls and refresh controls.
//

import UIKit

public extension SkinProxy where Base: UISwitch {

    /// Binds `onTintColor`.
    @discardableResult
    func onTintColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("onTintColor"), .theme) { $0.onTintColor = color.resolved }
    }

    /// Binds `thumbTintColor`.
    @discardableResult
    func thumbTintColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("thumbTintColor"), .theme) { $0.thumbTintColor = color.resolved }
    }
}

public extension SkinProxy where Base: UISlider {

    /// Binds `minimumTrackTintColor` (the filled part).
    @discardableResult
    func minimumTrackTintColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("minimumTrackTintColor"), .theme) { $0.minimumTrackTintColor = color.resolved }
    }

    /// Binds `maximumTrackTintColor` (the remaining part).
    @discardableResult
    func maximumTrackTintColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("maximumTrackTintColor"), .theme) { $0.maximumTrackTintColor = color.resolved }
    }

    /// Binds `thumbTintColor`.
    @discardableResult
    func thumbTintColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("thumbTintColor"), .theme) { $0.thumbTintColor = color.resolved }
    }
}

public extension SkinProxy where Base: UIProgressView {

    /// Binds `progressTintColor`.
    @discardableResult
    func progressTintColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("progressTintColor"), .theme) { $0.progressTintColor = color.resolved }
    }

    /// Binds `trackTintColor`.
    @discardableResult
    func trackTintColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("trackTintColor"), .theme) { $0.trackTintColor = color.resolved }
    }
}

public extension SkinProxy where Base: UIActivityIndicatorView {

    /// Binds `color`.
    @discardableResult
    func color(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("color"), .theme) { $0.color = color.resolved }
    }
}

public extension SkinProxy where Base: UIPageControl {

    /// Binds `currentPageIndicatorTintColor`.
    @discardableResult
    func currentPageIndicatorTintColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("currentPageIndicatorTintColor"), .theme) {
            $0.currentPageIndicatorTintColor = color.resolved
        }
    }

    /// Binds `pageIndicatorTintColor`.
    @discardableResult
    func pageIndicatorTintColor(_ color: SkinColor) -> SkinProxy<Base> {
        bind(SkinBindingID("pageIndicatorTintColor"), .theme) { $0.pageIndicatorTintColor = color.resolved }
    }
}

public extension SkinProxy where Base: UIRefreshControl {

    /// Binds the title shown while refreshing, through `attributedTitle`.
    @discardableResult
    func title(_ text: SkinText, color: SkinColor? = nil, font: SkinFont? = nil) -> SkinProxy<Base> {
        bind(SkinBindingID("attributedTitle"), NSAttributedString.styledKinds(color: color, font: font)) {
            $0.attributedTitle = .styled(text, color: color, font: font)
        }
    }
}
