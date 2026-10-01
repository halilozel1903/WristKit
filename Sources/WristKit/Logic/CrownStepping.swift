import Foundation

/// Stepping, clamping and snapping rules for a value driven by the Digital Crown.
///
/// The value moves in whole steps from the lower bound: with `0...10` and a step of `0.5`, 3.3 snaps to 3.5.
/// When the upper bound is not on a step, the last step below it is the highest value. With `wraps`,
/// stepping past either end continues from the other one, like the minutes of a timer.
public struct CrownStepping: Hashable, Sendable {
    /// The allowed values. Infinite bounds are replaced so the range is always finite.
    public let range: ClosedRange<Double>
    /// The distance between two positions; `0` means the value is continuous.
    public let step: Double
    /// Whether stepping past one end continues from the other.
    public let wraps: Bool

    public init(range: ClosedRange<Double>, step: Double = 1, wraps: Bool = false) {
        let lower = range.lowerBound.isFinite ? range.lowerBound : 0
        let upper = range.upperBound.isFinite ? max(range.upperBound, lower) : lower
        self.range = lower...upper
        self.step = step.isFinite && step > 0 ? step : 0
        self.wraps = wraps
    }

    /// `true` when there is no step and any value in the range is allowed.
    public var isContinuous: Bool { step == 0 }

    /// The index of the highest position; `0` when continuous.
    public var lastIndex: Int {
        guard step > 0 else { return 0 }
        let positions = ((range.upperBound - range.lowerBound) / step + 1e-9).rounded(.down)
        return Int(min(positions, 1e9))
    }

    /// The number of positions; `0` when continuous.
    public var positionCount: Int { step > 0 ? lastIndex + 1 : 0 }

    /// `value` limited to the range. NaN gives the lower bound.
    public func clamp(_ value: Double) -> Double {
        guard value.isFinite else { return range.lowerBound }
        return min(max(value, range.lowerBound), range.upperBound)
    }

    /// The index of the position nearest to `value`, wrapped or clamped.
    public func index(of value: Double) -> Int {
        guard step > 0, value.isFinite else { return 0 }
        let raw = ((value - range.lowerBound) / step).rounded()
        let index = Int(min(max(raw, -1e9), 1e9))
        if wraps {
            return Self.wrap(index, count: positionCount)
        }
        return min(max(index, 0), lastIndex)
    }

    /// The value at position `index`, wrapped or clamped.
    public func value(atIndex index: Int) -> Double {
        guard step > 0 else { return range.lowerBound }
        let position = wraps ? Self.wrap(index, count: positionCount) : min(max(index, 0), lastIndex)
        return Self.cleaned(range.lowerBound + Double(position) * step)
    }

    /// The position nearest to `rawValue`. Continuous values are only clamped.
    public func snap(_ rawValue: Double) -> Double {
        guard step > 0 else { return clamp(rawValue) }
        return self.value(atIndex: index(of: rawValue))
    }

    /// The value `steps` positions away from `current`: `stepped(2, by: 1)` with a step of 0.5 is 2.5.
    public func stepped(_ current: Double, by steps: Int) -> Double {
        guard step > 0 else { return clamp(current) }
        let steps = min(max(steps, -1_000_000_000), 1_000_000_000)
        return self.value(atIndex: index(of: current) + steps)
    }

    /// Whether moving `steps` positions from `current` changes the value; `false` at a bound without wrapping.
    /// For a continuous value, whether there is room in the direction of `steps`.
    public func canStep(_ current: Double, by steps: Int) -> Bool {
        guard step > 0 else {
            if steps > 0 { return clamp(current) < range.upperBound }
            if steps < 0 { return clamp(current) > range.lowerBound }
            return false
        }
        return stepped(current, by: steps) != snap(current)
    }

    /// Where `value` is in the range, `0...1`, for progress bars.
    public func fraction(of value: Double) -> Double {
        let span = range.upperBound - range.lowerBound
        guard span > 0 else { return 0 }
        return (clamp(value) - range.lowerBound) / span
    }

    /// The decimals needed to show every position: `0` for a step of 1, `1` for 0.5, `2` for 0.25.
    public var fractionDigits: Int {
        guard step > 0 else { return 2 }
        for digits in 0...4 {
            let scale = pow(10, Double(digits))
            let isWhole = [step, range.lowerBound].allSatisfy { value in
                let scaled = value * scale
                return abs(scaled - scaled.rounded()) < 1e-6
            }
            if isWhole { return digits }
        }
        return 4
    }

    /// `value` as text with ``fractionDigits`` decimals: `"7.5"`.
    public func text(for value: Double) -> String {
        NumberText.fixed(value, digits: fractionDigits)
    }

    /// `index` wrapped into `0..<count`: `wrap(-1, count: 60)` is 59.
    public static func wrap(_ index: Int, count: Int) -> Int {
        guard count > 0 else { return 0 }
        let remainder = index % count
        return remainder < 0 ? remainder + count : remainder
    }

    /// Removes floating point noise such as 0.30000000000000004.
    static func cleaned(_ value: Double) -> Double {
        guard abs(value) < 1e6 else { return value }
        return (value * 1e9).rounded() / 1e9
    }
}
