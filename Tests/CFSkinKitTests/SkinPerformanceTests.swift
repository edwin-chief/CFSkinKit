//
//  SkinPerformanceTests.swift
//  CFSkinKitTests
//
//  Replay duration with 3 bindings per view (text, color, font).
//  - 1000 views (far more than a real screen holds): asserted below 16 ms (one frame).
//  - 5000 views: recorded only. Most of the font replay time is spent in UIKit's `UILabel.font`
//    setter itself (about 5 µs each; resolution is cached), so it grows linearly with the view count.
//

import QuartzCore
import UIKit
import XCTest
@testable import CFSkinKit

@MainActor
final class SkinPerformanceTests: XCTestCase {

    private static let assertedViewCount = 1000
    private static let stressViewCount = 5000

    override func setUp() async throws {
        TestSupport.configure()
    }

    func testReplayOf1000ViewsStaysWithinOneFrame() {
        let (languageMs, fontMs, themeMs) = replayTimings(viewCount: Self.assertedViewCount)
        XCTAssertLessThan(languageMs, 16, "language replay fits in one frame")
        XCTAssertLessThan(fontMs, 16, "font size replay fits in one frame")
        XCTAssertLessThan(themeMs, 16, "theme replay fits in one frame")
    }

    /// Records the duration for 5000 views to watch the trend.
    func testReplayOf5000ViewsIsRecorded() {
        let (languageMs, fontMs, themeMs) = replayTimings(viewCount: Self.stressViewCount)
        print("[SkinPerf] \(Self.stressViewCount)  views replay: language \(languageMs) ms, font size \(fontMs) ms, theme \(themeMs) ms")
    }

    private func replayTimings(viewCount: Int) -> (language: Double, font: Double, theme: Double) {
        TestSupport.configure()
        let labels = (0..<viewCount).map { _ -> UILabel in
            let label = UILabel()
            label.skin
                .text(SkinText("hello"))
                .textColor(SkinColor(name: "testColor"))
                .font(.system(14))
            return label
        }

        let languageMs = measureMilliseconds {
            Skin.language = TestLanguage.zhHans
            Skin.flushPendingChanges()
        }
        let fontMs = measureMilliseconds {
            Skin.fontSize = .large
            Skin.flushPendingChanges()
        }
        let themeMs = measureMilliseconds {
            Skin.theme = .dark
            Skin.flushPendingChanges()
        }
        Skin.theme = .system
        Skin.flushPendingChanges()

        XCTAssertEqual(labels.first?.text, "你好")
        Skin.fontSize = .regular
        Skin.flushPendingChanges()
        return (languageMs, fontMs, themeMs)
    }

    private func measureMilliseconds(_ block: () -> Void) -> Double {
        let start = CACurrentMediaTime()
        block()
        return (CACurrentMediaTime() - start) * 1000
    }
}
