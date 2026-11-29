//
//  SkinSwiftUI.swift
//  CFSkinKit
//
//  SwiftUI does not re-evaluate a view whose value did not change, so every helper here
//  observes `Skin.observable` itself. No setup is needed at the root of the hierarchy.
//

import SwiftUI

// MARK: - Text

/// A text that follows ``Skin/language``.
///
/// ```swift
/// SkinLabel(.welcome_title)
///     .skinFont(.title20B)
///     .skinForeground(.textPrimary)
/// ```
public struct SkinLabel: View {

    private let text: SkinText
    @ObservedObject private var state: SkinObservable

    @MainActor
    public init(_ text: SkinText) {
        self.text = text
        self.state = Skin.observable
    }

    public var body: some View {
        Text(verbatim: text.resolved)
    }
}

// MARK: - Image

/// An image that follows ``Skin/theme``.
public struct SkinImageView: View {

    private let image: SkinImage
    @ObservedObject private var state: SkinObservable

    @MainActor
    public init(_ image: SkinImage) {
        self.image = image
        self.state = Skin.observable
    }

    public var body: some View {
        if let uiImage = image.resolved {
            Image(uiImage: uiImage)
        }
    }
}

// MARK: - Modifiers

private struct SkinForegroundModifier: ViewModifier {
    let color: SkinColor
    @ObservedObject var state: SkinObservable

    func body(content: Content) -> some View {
        content.foregroundColor(color.swiftUIColor)
    }
}

private struct SkinBackgroundModifier: ViewModifier {
    let color: SkinColor
    @ObservedObject var state: SkinObservable

    func body(content: Content) -> some View {
        content.background(color.swiftUIColor)
    }
}

private struct SkinFontModifier: ViewModifier {
    let font: SkinFont
    @ObservedObject var state: SkinObservable

    func body(content: Content) -> some View {
        content.font(font.swiftUIFont)
    }
}

public extension View {

    /// Sets the foreground color, following ``Skin/theme``.
    @MainActor
    func skinForeground(_ color: SkinColor) -> some View {
        modifier(SkinForegroundModifier(color: color, state: Skin.observable))
    }

    /// Sets the background color, following ``Skin/theme``.
    @MainActor
    func skinBackground(_ color: SkinColor) -> some View {
        modifier(SkinBackgroundModifier(color: color, state: Skin.observable))
    }

    /// Sets the font, following ``Skin/fontSize``.
    @MainActor
    func skinFont(_ font: SkinFont) -> some View {
        modifier(SkinFontModifier(font: font, state: Skin.observable))
    }
}
