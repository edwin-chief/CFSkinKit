//
//  SkinDescriptorTests.swift
//  CFSkinKitTests
//
//  Descriptor resolution: texts (fallback, formatting), fonts (size steps, weight), colors (light/dark).
//

import UIKit
import XCTest
@testable import CFSkinKit

@MainActor
final class SkinDescriptorTests: XCTestCase {

    override func setUp() async throws {
        TestSupport.configure()
    }

    // MARK: - Text

    func testTextResolvesInCurrentLanguage() {
        let text = SkinText("hello")
        XCTAssertEqual(text.resolved, "Hello")
        Skin.language = TestLanguage.zhHans
        XCTAssertEqual(text.resolved, "你好")
    }

    func testTextFallsBackToDefaultLanguageThenKey() {
        Skin.language = TestLanguage.zhHans
        XCTAssertEqual(SkinText("only_en").resolved, "Only English", "falls back to the default language")
        XCTAssertEqual(SkinText("not_exist_key").resolved, "not_exist_key", "falls back to the key")
    }

    func testTextFormatsArguments() {
        let text = SkinText("greeting_fmt", arguments: [.string("Tom"), .int(3)])
        XCTAssertEqual(text.resolved, "Hi Tom, you have 3 items")
        Skin.language = TestLanguage.zhHans
        XCTAssertEqual(text.resolved, "你好 Tom,共 3 项")
    }

    func testTextWithCStyleSpecifierReturnsRawFormat() {
        let text = SkinText("c_style", arguments: [.string("x")])
        XCTAssertEqual(text.resolved, "bad %s", "formats containing %s are returned unchanged to avoid a crash")
    }

    func testTextResolvedInSpecificLanguage() {
        XCTAssertEqual(SkinText("hello").resolved(in: TestLanguage.zhHans), "你好")
        XCTAssertEqual(Skin.language, TestLanguage.en, "resolving in another language must not change the current language")
    }

    // MARK: - Font

    func testFontSizeOffsetFollowsFontSizeSetting() {
        let font = SkinFont.system(16)
        XCTAssertEqual(font.resolved.pointSize, 16)
        Skin.fontSize = .small
        XCTAssertEqual(font.resolved.pointSize, 14)
        Skin.fontSize = .large
        XCTAssertEqual(font.resolved.pointSize, 18)
    }

    func testFontSizeNeverBelowOne() {
        Skin.fontSize = .small
        XCTAssertEqual(SkinFont.system(1).resolvedSize, 1)
    }

    func testFixedFontIgnoresFontSizeSetting() {
        let font = SkinFont.system(14).fixed
        Skin.fontSize = .large
        XCTAssertEqual(font.resolved.pointSize, 14, "fixed fonts ignore the font size step")
        Skin.fontSize = .small
        XCTAssertEqual(font.resolved.pointSize, 14)
    }

    func testFontWeightIsApplied() {
        let regular = SkinFont.system(16, weight: .regular).resolved
        let bold = SkinFont.system(16, weight: .bold).resolved
        XCTAssertNotEqual(regular.fontName, bold.fontName, "different weights resolve to different fonts")
    }

    func testBlackWeightIsSupported() {
        let black = SkinFont.system(16, weight: .black).resolved
        let regular = SkinFont.system(16).resolved
        XCTAssertNotEqual(black.fontName, regular.fontName)
    }

    func testMissingCustomFontFallsBackToSystemFontWithSameSize() {
        let font = SkinFont(name: "NotExist-Font", size: 15, weight: .medium)
        XCTAssertEqual(font.resolved.pointSize, 15)
    }

    // MARK: - Color

    func testColorResolvesLightAndDark() {
        let color = SkinColor(name: "testColor")
        let light = color.resolved.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
        let dark = color.resolved.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))
        XCTAssertEqual(light.rgba.red, 1, accuracy: 0.01)
        XCTAssertEqual(dark.rgba.red, 0, accuracy: 0.01)
    }

    func testCGColorFollowsThemeOverride() {
        let color = SkinColor(name: "testColor")
        let view = UIView()
        Skin.theme = .dark
        XCTAssertEqual(UIColor(cgColor: color.cgColor(for: view)).rgba.red, 0, accuracy: 0.01)
        Skin.theme = .light
        XCTAssertEqual(UIColor(cgColor: color.cgColor(for: view)).rgba.red, 1, accuracy: 0.01)
        Skin.theme = .system
    }
}

private extension UIColor {
    var rgba: (red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: &a)
        return (r, g, b, a)
    }
}
