import CoreGraphics
import Foundation
import Testing
@testable import WristKit

@Suite("GaugeScale")
struct GaugeScaleTests {
    let scale = GaugeScale(range: 40...200)

    @Test func fractionIsClamped() {
        #expect(scale.fraction(for: 40) == 0)
        #expect(scale.fraction(for: 120) == 0.5)
        #expect(scale.fraction(for: 200) == 1)
        #expect(scale.fraction(for: 10) == 0)
        #expect(scale.fraction(for: 260) == 1)
        #expect(scale.fraction(for: .nan) == 0)
    }

    @Test func valueAtFraction() {
        #expect(scale.value(atFraction: 0.25) == 80)
        #expect(scale.value(atFraction: 2) == 200)
        #expect(scale.value(atFraction: -1) == 40)
        #expect(scale.value(atFraction: .nan) == 40)
    }

    @Test func angles() {
        #expect(scale.angle(for: 40) == 135)
        #expect(scale.angle(for: 120) == 270)
        #expect(scale.angle(for: 200) == 405)
    }

    @Test func offsetOnTheCircle() {
        // 270° is straight up in SwiftUI's coordinates (y grows downwards).
        let top = scale.offset(for: 120, radius: 10)
        #expect(isClose(Double(top.x), 0))
        #expect(isClose(Double(top.y), -10))
        let start = scale.offset(for: 40, radius: 10)
        #expect(isClose(Double(start.x), -10 * 0.5.squareRoot()))
        #expect(isClose(Double(start.y), 10 * 0.5.squareRoot()))
    }

    @Test func ticks() {
        #expect(scale.ticks(count: 5) == [40, 80, 120, 160, 200])
        #expect(scale.ticks(count: 1) == [40])
        #expect(scale.ticks(count: 0).isEmpty)
    }

    @Test func degenerateInput() {
        let flat = GaugeScale(range: 5...5)
        #expect(flat.fraction(for: 5) == 0)
        #expect(flat.angle(for: 100) == 135)
        let infinite = GaugeScale(range: 0...Double.infinity)
        #expect(infinite.range == 0...1)
        let wide = GaugeScale(range: 0...1, sweep: 720)
        #expect(wide.sweep == 360)
    }

    @Test(arguments: [(90.0, 0), (114.0, 1), (140.0, 2), (152.0, 3), (171.0, 4), (190.0, 4)])
    func heartRateZones(bpm: Double, zone: Int) {
        #expect(GaugeScale.zoneIndex(for: bpm, thresholds: [114, 133, 152, 171]) == zone)
    }

    @Test func zoneOfNaN() {
        #expect(GaugeScale.zoneIndex(for: .nan, thresholds: [1, 2]) == 0)
    }
}
