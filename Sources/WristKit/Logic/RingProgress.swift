import Foundation

/// The progress of one activity ring, including laps past the goal.
///
/// A ring that passes its goal keeps going: 135 % draws one full lap with a second lap at 35 % on top,
/// the way the Activity app does. All values are sanitized, so NaN, infinity, negative values and a zero goal
/// never reach the drawing code.
public struct RingProgress: Hashable, Sendable {
    /// Progress is capped at this many laps so a runaway value cannot spin a ring forever.
    public static let maximumFraction: Double = 100

    /// Total progress: `0.5` is half a lap, `1.35` is one lap and 35 % of the next. Always `0...maximumFraction`.
    public let fraction: Double

    /// Progress from a fraction of the goal. Negative values and NaN become `0`, `+infinity` becomes the maximum.
    public init(fraction: Double) {
        if fraction.isFinite {
            self.fraction = min(max(fraction, 0), Self.maximumFraction)
        } else if fraction == .infinity {
            self.fraction = Self.maximumFraction
        } else {
            self.fraction = 0
        }
    }

    /// Progress of `value` towards `goal`. A goal that is zero, negative or not finite gives no progress.
    public init(value: Double, goal: Double) {
        guard value.isFinite, goal.isFinite, goal > 0 else {
            self.init(fraction: 0)
            return
        }
        self.init(fraction: value / goal)
    }

    /// The lap being drawn on top, counting from `0`. Exactly 100 % is still lap `0`; 100.1 % is lap `1`.
    public var lapIndex: Int {
        guard fraction > 0 else { return 0 }
        return Int(fraction.rounded(.up)) - 1
    }

    /// The number of full laps: `1` for both 100 % and 135 %.
    public var completedLaps: Int {
        Int(fraction.rounded(.down))
    }

    /// How far the top lap goes, `0...1`. A full lap (100 %, 200 %) is `1`, not `0`, so the ring stays closed.
    public var lapFraction: Double {
        guard fraction > 0 else { return 0 }
        return fraction - Double(lapIndex)
    }

    /// `true` from 100 % on.
    public var isComplete: Bool { fraction >= 1 }

    /// `true` past 100 %: a second lap is drawn over the first.
    public var isOverflowing: Bool { fraction > 1 }

    /// Where the end of the ring is, in degrees clockwise from 12 o'clock, `0...360`.
    public var headAngle: Double { lapFraction * 360 }

    /// Progress as a whole percentage: `135`.
    public var percent: Int { Int((fraction * 100).rounded()) }

    /// Progress as text: `"135%"`.
    public var percentText: String { "\(percent)%" }
}

/// Line widths and spacing for concentric rings that fit in a square.
public struct RingLayout: Hashable, Sendable {
    /// Rings together take up at most this share of the side, leaving a hole in the middle.
    public static let thicknessRatio: Double = 0.32
    /// A single ring is never thicker than this share of the side.
    public static let maximumLineWidthRatio: Double = 0.13
    /// The gap between two rings as a share of the line width.
    public static let spacingRatio: Double = 0.12

    /// The width of each ring's stroke.
    public let lineWidth: Double
    /// The gap between two neighbouring rings.
    public let spacing: Double

    /// A layout for `count` rings in a square of `side` points. Pass `lineWidth` or `spacing` to override the
    /// automatic values.
    public init(side: Double, count: Int, lineWidth: Double? = nil, spacing: Double? = nil) {
        let automatic: Double
        if side.isFinite, side > 0, count > 0 {
            let rings = Double(count)
            let byThickness = side * Self.thicknessRatio / (rings + (rings - 1) * Self.spacingRatio)
            automatic = min(side * Self.maximumLineWidthRatio, byThickness)
        } else {
            automatic = 0
        }
        let width = Self.sanitized(lineWidth) ?? automatic
        self.lineWidth = width
        self.spacing = Self.sanitized(spacing) ?? width * Self.spacingRatio
    }

    /// How far the ring at `index` (0 is the outermost) is inset from the edge.
    public func inset(forRingAt index: Int) -> Double {
        Double(max(index, 0)) * (lineWidth + spacing)
    }

    private static func sanitized(_ value: Double?) -> Double? {
        guard let value, value.isFinite else { return nil }
        return max(value, 0)
    }
}
