//
//  SkinComponentTests.swift
//  CFSkinKitTests
//
//  Bindings of the individual UIKit components: each one applies immediately
//  and follows the setting it depends on.
//

import UIKit
import XCTest
@testable import CFSkinKit

@MainActor
final class SkinComponentTests: XCTestCase {

    private let color = SkinColor(name: "testColor")   // white in light, black in dark
    private let hello = SkinText("hello")              // "Hello" / "你好"

    override func setUp() async throws {
        TestSupport.configure()
    }

    override func tearDown() async throws {
        Skin.theme = .system
        Skin.fontSize = .regular
        Skin.flushPendingChanges()
    }

    // MARK: - Helpers

    private func switchToChinese() {
        Skin.language = TestLanguage.zhHans
        Skin.flushPendingChanges()
    }

    private func switchToDark() {
        Skin.theme = .dark
        Skin.flushPendingChanges()
    }

    private func switchToLarge() {
        Skin.fontSize = .large
        Skin.flushPendingChanges()
    }

    /// The red component of a color resolved in dark mode (0 for `testColor`).
    private func darkRed(_ color: UIColor?) -> CGFloat {
        red(color?.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark)))
    }

    private func red(_ color: UIColor?) -> CGFloat {
        var value: CGFloat = -1
        color?.getRed(&value, green: nil, blue: nil, alpha: nil)
        return value
    }

    private func red(_ color: CGColor?) -> CGFloat {
        red(color.map { UIColor(cgColor: $0) })
    }

    // MARK: - UIButton.Configuration

    func testConfigurationBindings() {
        let button = UIButton(configuration: .filled())
        button.skin.configuration
            .title(hello)
            .subtitle(hello)
            .baseForegroundColor(color)
            .baseBackgroundColor(color)
            .titleFont(.system(16))
        XCTAssertEqual(button.configuration?.title, "Hello")
        XCTAssertEqual(darkRed(button.configuration?.baseForegroundColor), 0)

        switchToChinese()
        XCTAssertEqual(button.configuration?.title, "你好")
        XCTAssertEqual(button.configuration?.subtitle, "你好")

        switchToLarge()
        let attributes = AttributeContainer()
        let font = button.configuration?.titleTextAttributesTransformer?(attributes).uiKit.font
        XCTAssertEqual(font?.pointSize, 18)
    }

    func testConfigurationBindingsAreSkippedWithoutConfiguration() {
        let button = UIButton(type: .system)
        button.skin.configuration.title(hello)
        XCTAssertNil(button.configuration, "a configuration must not be created implicitly")
    }

    func testButtonFontUsesTransformerForConfigurationButtons() {
        let button = UIButton(configuration: .plain())
        button.skin.font(.system(14))
        let font = button.configuration?.titleTextAttributesTransformer?(AttributeContainer()).uiKit.font
        XCTAssertEqual(font?.pointSize, 14)
    }

    func testButtonBackgroundImage() {
        let button = UIButton(type: .custom)
        button.skin.backgroundImage(SkinImage(name: "missing"), for: .highlighted)
        XCTAssertEqual(SkinBindingStore.store(for: button).bindingCount, 1)
    }

    // MARK: - Bars

    func testNavigationBarAppearanceBindings() {
        let bar = UINavigationBar()
        let scrollEdge = UINavigationBarAppearance()
        bar.scrollEdgeAppearance = scrollEdge
        bar.skin
            .barBackgroundColor(color)
            .titleColor(color)
            .titleFont(.system(17))
            .largeTitleFont(.system(30))

        XCTAssertEqual(darkRed(bar.standardAppearance.backgroundColor), 0)
        XCTAssertEqual(darkRed(bar.scrollEdgeAppearance?.backgroundColor), 0, "scroll edge appearance is updated")
        XCTAssertNil(bar.compactAppearance, "unset appearances stay unset")

        switchToLarge()
        XCTAssertEqual((bar.standardAppearance.titleTextAttributes[.font] as? UIFont)?.pointSize, 19)
        XCTAssertEqual((bar.standardAppearance.largeTitleTextAttributes[.font] as? UIFont)?.pointSize, 32)
        XCTAssertNotNil(bar.standardAppearance.titleTextAttributes[.foregroundColor], "color and font coexist")
    }

    func testTabBarAppearanceBindings() {
        let bar = UITabBar()
        bar.skin
            .barBackgroundColor(color)
            .itemTitleColor(color, for: .selected)
            .itemTitleFont(.system(10), for: .normal)
            .itemIconColor(color, for: .normal)
            .unselectedItemTintColor(color)

        let appearance = bar.standardAppearance
        XCTAssertEqual(darkRed(appearance.backgroundColor), 0)
        for layout in [appearance.stackedLayoutAppearance, appearance.inlineLayoutAppearance,
                       appearance.compactInlineLayoutAppearance] {
            XCTAssertNotNil(layout.selected.titleTextAttributes[.foregroundColor])
            XCTAssertNotNil(layout.normal.iconColor)
        }
        XCTAssertNil(appearance.stackedLayoutAppearance.normal.titleTextAttributes[.foregroundColor],
                     "states are bound independently")
        XCTAssertNotNil(bar.unselectedItemTintColor)

        switchToLarge()
        let font = bar.standardAppearance.stackedLayoutAppearance.normal.titleTextAttributes[.font] as? UIFont
        XCTAssertEqual(font?.pointSize, 12)
    }

    func testBarItems() {
        let tabItem = UITabBarItem()
        tabItem.skin.title(hello).badgeColor(color)
        let barButton = UIBarButtonItem()
        barButton.skin.title(hello).tintColor(color)

        switchToChinese()
        XCTAssertEqual(tabItem.title, "你好")
        XCTAssertEqual(barButton.title, "你好")
        XCTAssertEqual(darkRed(tabItem.badgeColor), 0)
        XCTAssertEqual(darkRed(barButton.tintColor), 0)
    }

    // MARK: - Lists

    func testTableAndCollectionViews() {
        let table = UITableView()
        table.skin.separatorColor(color).sectionIndexColor(color).backgroundViewColor(color)
        XCTAssertEqual(darkRed(table.separatorColor), 0)
        XCTAssertEqual(darkRed(table.backgroundView?.backgroundColor), 0)

        let collection = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        collection.skin.backgroundViewColor(color)
        XCTAssertNotNil(collection.backgroundView)
    }

    // MARK: - UISegmentedControl

    func testSegmentedControl() {
        let control = UISegmentedControl(items: ["a", "b"])
        control.skin
            .title(hello, forSegmentAt: 0)
            .title(hello, forSegmentAt: 5)   // out of range: ignored
            .selectedSegmentTintColor(color)
            .titleColor(color, for: .selected)
            .titleFont(.system(13), for: .selected)

        XCTAssertEqual(control.titleForSegment(at: 0), "Hello")
        XCTAssertEqual(control.titleForSegment(at: 1), "b")
        switchToChinese()
        XCTAssertEqual(control.titleForSegment(at: 0), "你好")

        switchToLarge()
        let attributes = control.titleTextAttributes(for: .selected)
        XCTAssertEqual((attributes?[.font] as? UIFont)?.pointSize, 15)
        XCTAssertNotNil(attributes?[.foregroundColor], "color survives a font update")
    }

    // MARK: - Text input

    func testTextFieldStyledPlaceholder() {
        let field = UITextField()
        field.skin.placeholder(hello, color: color, font: .system(15))
        XCTAssertEqual(field.attributedPlaceholder?.string, "Hello")

        switchToChinese()
        switchToLarge()
        XCTAssertEqual(field.attributedPlaceholder?.string, "你好")
        let font = field.attributedPlaceholder?.attribute(.font, at: 0, effectiveRange: nil) as? UIFont
        XCTAssertEqual(font?.pointSize, 17)
    }

    func testStyledPlaceholderReplacesPlainPlaceholder() {
        let field = UITextField()
        field.skin.placeholder(hello)
        field.skin.placeholder(hello, color: color)
        XCTAssertEqual(SkinBindingStore.store(for: field).bindingCount, 1)
    }

    func testSearchBar() {
        let searchBar = UISearchBar()
        searchBar.skin
            .placeholder(hello, color: color)
            .textColor(color)
            .font(.system(14))
            .searchFieldBackgroundColor(color)
            .barTintColor(color)

        switchToChinese()
        XCTAssertEqual(searchBar.searchTextField.attributedPlaceholder?.string, "你好")
        XCTAssertEqual(darkRed(searchBar.searchTextField.textColor), 0)
        XCTAssertEqual(darkRed(searchBar.barTintColor), 0)
        switchToLarge()
        XCTAssertEqual(searchBar.searchTextField.font?.pointSize, 16)
    }

    // MARK: - Controls

    func testControls() {
        let toggle = UISwitch()
        toggle.skin.onTintColor(color).thumbTintColor(color)
        let slider = UISlider()
        slider.skin.minimumTrackTintColor(color).maximumTrackTintColor(color).thumbTintColor(color)
        let progress = UIProgressView()
        progress.skin.progressTintColor(color).trackTintColor(color)
        let spinner = UIActivityIndicatorView()
        spinner.skin.color(color)
        let pages = UIPageControl()
        pages.skin.currentPageIndicatorTintColor(color).pageIndicatorTintColor(color)

        XCTAssertEqual(darkRed(toggle.onTintColor), 0)
        XCTAssertEqual(darkRed(toggle.thumbTintColor), 0)
        XCTAssertEqual(darkRed(slider.minimumTrackTintColor), 0)
        XCTAssertEqual(darkRed(slider.maximumTrackTintColor), 0)
        XCTAssertEqual(darkRed(slider.thumbTintColor), 0)
        XCTAssertEqual(darkRed(progress.progressTintColor), 0)
        XCTAssertEqual(darkRed(progress.trackTintColor), 0)
        XCTAssertEqual(darkRed(spinner.color), 0)
        XCTAssertEqual(darkRed(pages.currentPageIndicatorTintColor), 0)
        XCTAssertEqual(darkRed(pages.pageIndicatorTintColor), 0)
    }

    func testRefreshControlTitle() {
        let refresh = UIRefreshControl()
        refresh.skin.title(hello, color: color)
        XCTAssertEqual(refresh.attributedTitle?.string, "Hello")
        switchToChinese()
        XCTAssertEqual(refresh.attributedTitle?.string, "你好")
    }

    // MARK: - Label and image view

    func testLabelExtras() {
        let label = UILabel()
        label.skin.highlightedTextColor(color).shadowColor(color)
        XCTAssertEqual(darkRed(label.highlightedTextColor), 0)
        XCTAssertEqual(darkRed(label.shadowColor), 0)
    }

    func testImageViewHighlightedImage() {
        let imageView = UIImageView()
        imageView.skin.highlightedImage(SkinImage(name: "missing"))
        XCTAssertNil(imageView.highlightedImage)
        XCTAssertEqual(SkinBindingStore.store(for: imageView).bindingCount, 1)
    }

    // MARK: - Layers

    func testStandaloneLayersFollowTheme() {
        let shape = CAShapeLayer()
        shape.skin.fillColor(color).strokeColor(color)
        let gradient = CAGradientLayer()
        gradient.skin.colors([color, color])
        let plain = CALayer()
        plain.skin.backgroundColor(color).borderColor(color).shadowColor(color)

        Skin.theme = .light
        Skin.flushPendingChanges()
        XCTAssertEqual(red(shape.fillColor), 1)
        XCTAssertEqual(red(plain.borderColor), 1)

        switchToDark()
        XCTAssertEqual(red(shape.fillColor), 0)
        XCTAssertEqual(red(shape.strokeColor), 0)
        XCTAssertEqual(red(plain.backgroundColor), 0)
        XCTAssertEqual(red(plain.shadowColor), 0)
        XCTAssertEqual((gradient.colors as? [CGColor])?.map { red($0) }, [0, 0])
    }

    func testLayerBindingsAreReleasedWithTheLayer() {
        weak var weakLayer: CAShapeLayer?
        autoreleasepool {
            // Changing a layer property opens an implicit CATransaction that retains the layer
            // until it commits; commit explicitly so that only CFSkinKit could keep it alive.
            CATransaction.begin()
            let layer = CAShapeLayer()
            layer.skin.fillColor(color)
            weakLayer = layer
            CATransaction.commit()
        }
        CATransaction.flush()
        XCTAssertNil(weakLayer)
    }
}
