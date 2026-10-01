import CoreGraphics
import Foundation

/// Maps values onto the arc of a gauge.
///
/// Angles are in degrees, measured clockwise from 3 o'clock like SwiftUI's `Angle`. The default arc starts at
/// 135° (bottom left), sweeps 270° over the top and ends at 45° (bottom right), leaving a gap at the bottom.
public struct GaugeScale: Hashable, Sendable {
    /// The values at the start and the end of the arc.
    public let range: ClosedRange<Double>
    /// Where the arc starts, in degrees clockwise from 3 o'clock.
    public let startAngle: Double
    /// How far the arc goes, in degrees, `0...360`.
    public let sweep: Double

    /// A scale over `range`. A range with infinite bounds is replaced by `0...1`.
    public init(range: ClosedRange<Double>, startAngle: Double = 135, sweep: Double = 270) {
        if range.lowerBound.isFinite, range.upperBound.isFinite {
            self.range = range
        } else {
            self.range = 0...1
        }
        self.startAngle = startAngle.isFinite ? startAngle : 135
        self.sweep = sweep.isFinite ? min(max(sweep, 0), 360) : 270
    }

    /// A heart rate scale from 40 to 200 BPM.
    public static var heartRate: GaugeScale { GaugeScale(range: 40...200) }

    /// How far along the arc `value` is, `0...1`. Values outside the range are clamped; NaN gives `0`.
    public func fraction(for value: Double) -> Double {
        let span = range.upperBound - range.lowerBound
        guard value.isFinite, span > 0 else { return 0 }
        return min(max((value - range.lowerBound) / span, 0), 1)
    }

    /// The value at `fraction` of the arc. The fraction is clamped to `0...1`.
    public func value(atFraction fraction: Double) -> Double {
        let fraction = fraction.isFinite ? min(max(fraction, 0), 1) : 0
        return range.lowerBound + (range.upperBound - range.lowerBound) * fraction
    }

    /// The angle of `value` on the arc, in degrees clockwise from 3 o'clock.
    public func angle(for value: Double) -> Double {
        startAngle + sweep * fraction(for: value)
    }

    /// Where `value` sits on a circle of `radius`, relative to its center (y grows downwards, as in SwiftUI).
    public func offset(for value: Double, radius: Double) -> CGPoint {
        let radians = angle(for: value) * .pi / 180
        return CGPoint(x: cos(radians) * radius, y: sin(radians) * radius)
    }

    /// `count` evenly spaced values from the start to the end of the range, both included.
    public func ticks(count: Int) -> [Double] {
        guard count > 0 else { return [] }
        guard count > 1 else { return [range.lowerBound] }
        return (0..<count).map { value(atFraction: Double($0) / Double(count - 1)) }
    }

    /// The zone `value` falls in, given the ascending lower bounds of zones 2, 3, … : the number of thresholds
    /// at or below `value`. With heart rate thresholds `[114, 133, 152, 171]`, 140 BPM is zone index `2`.
    public static func zoneIndex(for value: Double, thresholds: [Double]) -> Int {
        guard value.isFinite else { return 0 }
        return thresholds.filter { $0 <= value }.count
    }
}
