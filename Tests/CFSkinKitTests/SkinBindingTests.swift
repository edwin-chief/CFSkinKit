//
//  SkinBindingTests.swift
//  CFSkinKitTests
//
//  Bindings: initial apply, replay, replacement, filtering by kind, release with the object.
//

import UIKit
import XCTest
@testable import CFSkinKit

@MainActor
final class SkinBindingTests: XCTestCase {

    override func setUp() async throws {
        TestSupport.configure()
    }

    // MARK: - Apply and Replay

    func testBindingAppliesImmediately() {
        let label = UILabel()
        label.skin.text(SkinText("hello"))
        XCTAssertEqual(label.text, "Hello")
    }

    func testLanguageChangeReplaysBindings() {
        let label = UILabel()
        let button = UIButton()
        let field = UITextField()
        label.skin.text(SkinText("hello"))
        button.skin.title(SkinText("hello"), for: .normal)
        field.skin.placeholder(SkinText("hello"))

        Skin.language = TestLanguage.zhHans
        Skin.flushPendingChanges()

        XCTAssertEqual(label.text, "你好")
        XCTAssertEqual(button.title(for: .normal), "你好")
        XCTAssertEqual(field.placeholder, "你好")
    }

    func testFontSizeChangeReplaysFontBindings() {
        let label = UILabel()
        label.skin.font(.system(16))
        XCTAssertEqual(label.font.pointSize, 16)

        Skin.fontSize = .large
        Skin.flushPendingChanges()
        XCTAssertEqual(label.font.pointSize, 18)
    }

    func testButtonStatesAreBoundIndependently() {
        let button = UIButton()
        button.skin
            .title(SkinText("hello"), for: .normal)
            .title(SkinText("only_en"), for: .disabled)

        Skin.language = TestLanguage.zhHans
        Skin.flushPendingChanges()

        XCTAssertEqual(button.title(for: .normal), "你好")
        XCTAssertEqual(button.title(for: .disabled), "Only English")
    }

    func testNavigationItemTitleFollowsLanguage() {
        let item = UINavigationItem()
        item.skin.title(SkinText("hello"))
        Skin.language = TestLanguage.zhHans
        Skin.flushPendingChanges()
        XCTAssertEqual(item.title, "你好")
    }

    // MARK: - Replacement

    func testSameIdentifierOverridesPreviousBinding() {
        let label = UILabel()
        label.skin.text(SkinText("hello"))
        label.skin.text(SkinText("only_en"))
        XCTAssertEqual(SkinBindingStore.store(for: label).bindingCount, 1)

        Skin.language = TestLanguage.zhHans
        Skin.flushPendingChanges()
        XCTAssertEqual(label.text, "Only English", "the later binding wins")
    }

    func testOnChangeFromSameCallSiteDoesNotAccumulate() {
        let view = UIView()
        for _ in 0..<5 {
            view.skin.onChange { _ in }
        }
        XCTAssertEqual(SkinBindingStore.store(for: view).bindingCount, 1)
    }

    // MARK: - Filtering by Kind

    func testReplayOnlyRunsBindingsOfChangedDimension() {
        let view = UIView()
        var languageCalls = 0
        var themeCalls = 0
        view.skin.onChange(.language) { _ in languageCalls += 1 }
        view.skin.onChange(.theme) { _ in themeCalls += 1 }
        XCTAssertEqual(languageCalls, 1)
        XCTAssertEqual(themeCalls, 1)

        Skin.language = TestLanguage.zhHans
        Skin.flushPendingChanges()

        XCTAssertEqual(languageCalls, 2)
        XCTAssertEqual(themeCalls, 1, "a language change must not replay theme bindings")
    }

    // MARK: - Layer Colors

    func testLayerColorBindingFollowsTheme() {
        let view = UIView()
        view.skin.layer.borderColor(SkinColor(name: "testColor"))

        Skin.theme = .dark
        Skin.flushPendingChanges()
        XCTAssertEqual(UIColor(cgColor: view.layer.borderColor!).red, 0, accuracy: 0.01)

        Skin.theme = .light
        Skin.flushPendingChanges()
        XCTAssertEqual(UIColor(cgColor: view.layer.borderColor!).red, 1, accuracy: 0.01)

        Skin.theme = .system
        Skin.flushPendingChanges()
    }

    // MARK: - Lifecycle

    func testBindingsAreReleasedWithView() {
        let baseline = SkinCenter.shared.registry.liveStoreCount
        autoreleasepool {
            var views: [UILabel]? = (0..<100).map { _ in
                let label = UILabel()
                label.skin.text(SkinText("hello"))
                return label
            }
            XCTAssertEqual(SkinCenter.shared.registry.liveStoreCount, baseline + 100)
            views = nil
            _ = views
        }
        XCTAssertEqual(SkinCenter.shared.registry.liveStoreCount, baseline, "stores are released with their views")
    }

    func testDeallocatedViewIsNotRetainedByBinding() {
        weak var weakLabel: UILabel?
        autoreleasepool {
            let label = UILabel()
            label.skin.text(SkinText("hello")).textColor(SkinColor(name: "testColor"))
            weakLabel = label
        }
        XCTAssertNil(weakLabel, "bindings must not retain the view")
        Skin.language = TestLanguage.zhHans
        Skin.flushPendingChanges()
    }
}

private extension UIColor {
    var red: CGFloat {
        var r: CGFloat = 0
        getRed(&r, green: nil, blue: nil, alpha: nil)
        return r
    }
}
