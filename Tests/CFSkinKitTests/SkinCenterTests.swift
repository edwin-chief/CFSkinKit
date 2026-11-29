//
//  SkinCenterTests.swift
//  CFSkinKitTests
//
//  Settings: persistence, system language matching, coalescing, revision.
//

import Combine
import XCTest
@testable import CFSkinKit

@MainActor
final class SkinCenterTests: XCTestCase {

    private var cancellables = Set<AnyCancellable>()

    override func setUp() async throws {
        TestSupport.configure()
    }

    override func tearDown() async throws {
        cancellables.removeAll()
    }

    // MARK: - Persistence

    func testSettingsArePersistedAndRestored() {
        let storage = TestSupport.configure()
        Skin.language = TestLanguage.zhHans
        Skin.theme = .dark
        Skin.fontSize = .large
        Skin.flushPendingChanges()

        XCTAssertEqual(storage.values["cfskin.language"], "zh-Hans")
        XCTAssertEqual(storage.values["cfskin.theme"], "dark")
        XCTAssertEqual(storage.values["cfskin.fontSize"], "large")

        // Simulates a relaunch: configure again with the same storage
        TestSupport.configure(storage: storage)
        XCTAssertEqual(Skin.language, TestLanguage.zhHans)
        XCTAssertEqual(Skin.theme, .dark)
        XCTAssertEqual(Skin.fontSize, .large)

        Skin.theme = .system
        Skin.flushPendingChanges()
    }

    // MARK: - System Language Matching

    func testSystemLanguageMatchingFallsBackByPrefix() {
        TestSupport.configure(preferred: ["zh-Hant-HK"])
        XCTAssertEqual(Skin.language, TestLanguage.zhHant)
    }

    func testSystemLanguageMatchingUsesAlias() {
        TestSupport.configure(preferred: ["zh-HK"])
        XCTAssertEqual(Skin.language, TestLanguage.zhHant)
    }

    func testSystemLanguageMatchingFallsBackToDefault() {
        TestSupport.configure(preferred: ["fr-FR"])
        XCTAssertEqual(Skin.language, TestLanguage.en)
    }

    // MARK: - Coalescing

    func testChangesWithinSameRunLoopAreCoalesced() {
        var received: [SkinChange] = []
        Skin.changes.sink { received.append($0) }.store(in: &cancellables)

        Skin.language = TestLanguage.zhHans
        Skin.fontSize = .small
        Skin.fontSize = .large
        XCTAssertTrue(received.isEmpty, "nothing is emitted before the flush")

        Skin.flushPendingChanges()
        XCTAssertEqual(received.count, 1)
        XCTAssertEqual(received.first?.kinds, [.language, .fontSize])
    }

    func testRevisionIncreasesMonotonically() {
        var revisions: [Int] = []
        Skin.changes.sink { revisions.append($0.revision) }.store(in: &cancellables)

        Skin.language = TestLanguage.zhHans
        Skin.flushPendingChanges()
        Skin.language = TestLanguage.en
        Skin.flushPendingChanges()

        XCTAssertEqual(revisions.count, 2)
        XCTAssertLessThan(revisions[0], revisions[1])
    }

    func testAssigningSameValueDoesNotTriggerChange() {
        var count = 0
        Skin.changes.sink { _ in count += 1 }.store(in: &cancellables)

        Skin.language = Skin.language
        Skin.theme = Skin.theme
        Skin.fontSize = Skin.fontSize
        Skin.flushPendingChanges()

        XCTAssertEqual(count, 0)
    }

    func testObservableRevisionFollowsChanges() {
        let before = Skin.observable.revision
        Skin.fontSize = .large
        Skin.flushPendingChanges()
        XCTAssertGreaterThan(Skin.observable.revision, before)
    }
}
