import Foundation
import SwiftUI
import Testing
@testable import WristKit

@Suite("RingProgress")
struct RingProgressTests {
    @Test func emptyAndPartial() {
        let empty = RingProgress(value: 0, goal: 500)
        #expect(empty.fraction == 0)
        #expect(empty.lapIndex == 0)
        #expect(empty.lapFraction == 0)
        #expect(!empty.isComplete)

        let half = RingProgress(value: 250, goal: 500)
        #expect(half.fraction == 0.5)
        #expect(half.lapIndex == 0)
        #expect(half.lapFraction == 0.5)
        #expect(half.completedLaps == 0)
        #expect(!half.isOverflowing)
        #expect(half.headAngle == 180)
    }

    @Test func exactlyComplete() {
        let full = RingProgress(value: 500, goal: 500)
        #expect(full.isComplete)
        #expect(!full.isOverflowing)
        #expect(full.lapIndex == 0)
        #expect(full.lapFraction == 1)
        #expect(full.completedLaps == 1)
        #expect(full.headAngle == 360)
    }

    @Test func overflowLap() {
        let progress = RingProgress(value: 675, goal: 500)
        #expect(progress.isComplete)
        #expect(progress.isOverflowing)
        #expect(progress.lapIndex == 1)
        #expect(progress.completedLaps == 1)
        #expect(isClose(progress.lapFraction, 0.35))
        #expect(isClose(progress.headAngle, 126))
        #expect(progress.percentText == "135%")
    }

    @Test func twoFullLapsStayClosed() {
        let progress = RingProgress(fraction: 2)
        #expect(progress.lapIndex == 1)
        #expect(progress.lapFraction == 1)
        #expect(progress.completedLaps == 2)
    }

    @Test func invalidInputGivesNoProgress() {
        #expect(RingProgress(value: 100, goal: 0).fraction == 0)
        #expect(RingProgress(value: 100, goal: -5).fraction == 0)
        #expect(RingProgress(value: -40, goal: 100).fraction == 0)
        #expect(RingProgress(value: .nan, goal: 100).fraction == 0)
        #expect(RingProgress(value: 100, goal: .infinity).fraction == 0)
        #expect(RingProgress(fraction: .nan).fraction == 0)
        #expect(RingProgress(fraction: -.infinity).fraction == 0)
    }

    @Test func runawayValuesAreCapped() {
        #expect(RingProgress(fraction: .infinity).fraction == RingProgress.maximumFraction)
        #expect(RingProgress(value: 1e12, goal: 1).fraction == RingProgress.maximumFraction)
    }

    @Test(arguments: [(0.0, "0%"), (0.456, "46%"), (1.0, "100%"), (2.5, "250%")])
    func percentText(fraction: Double, expected: String) {
        #expect(RingProgress(fraction: fraction).percentText == expected)
    }
}

@Suite("RingLayout")
struct RingLayoutTests {
    @Test func threeRingsLeaveAHole() {
        let layout = RingLayout(side: 100, count: 3)
        #expect(isClose(layout.lineWidth, 32 / 3.24))
        #expect(isClose(layout.spacing, layout.lineWidth * 0.12))
        let thickness = 3 * layout.lineWidth + 2 * layout.spacing
        #expect(isClose(thickness, 32))
        #expect(isClose(layout.inset(forRingAt: 2), 2 * (layout.lineWidth + layout.spacing)))
        #expect(layout.inset(forRingAt: 0) == 0)
    }

    @Test func singleRingIsCapped() {
        #expect(isClose(RingLayout(side: 100, count: 1).lineWidth, 13))
    }

    @Test func overridesAndInvalidInput() {
        let custom = RingLayout(side: 100, count: 3, lineWidth: 8, spacing: 2)
        #expect(custom.lineWidth == 8)
        #expect(custom.spacing == 2)
        #expect(custom.inset(forRingAt: 1) == 10)
        #expect(RingLayout(side: 0, count: 3).lineWidth == 0)
        #expect(RingLayout(side: 100, count: 0).lineWidth == 0)
        #expect(RingLayout(side: .nan, count: 2).lineWidth == 0)
        #expect(RingLayout(side: 100, count: 2, lineWidth: -4).lineWidth == 0)
    }
}

@Suite("ActivityRing")
struct ActivityRingTests {
    @Test func presetsAndText() {
        let move = ActivityRing.move(412)
        #expect(move.id == "move")
        #expect(move.goal == 500)
        #expect(move.valueText == "412/500")
        #expect(move.summaryText == "412/500 KCAL")

        let exercise = ActivityRing.exercise(38)
        #expect(exercise.progress.isOverflowing)
        #expect(ActivityRing.stand(9).summaryText == "9/12 HRS")
    }

    @Test func summaryWithoutUnit() {
        let ring = ActivityRing(id: "steps", title: "Steps", value: 6_480.4, goal: 10_000, color: .blue)
        #expect(ring.summaryText == "6480/10000")
        #expect(ring.startColor == ring.endColor)
    }
}
