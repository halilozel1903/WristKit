import Foundation

/// The unit distances and paces are shown in.
public enum DistanceUnit: String, CaseIterable, Hashable, Sendable {
    case kilometers
    case miles

    /// Meters in one unit.
    public var meters: Double {
        switch self {
        case .kilometers: 1_000
        case .miles: 1_609.344
        }
    }

    /// The short label after a distance: `"KM"`.
    public var symbol: String {
        switch self {
        case .kilometers: "KM"
        case .miles: "MI"
        }
    }

    /// The short label after a pace: `"/KM"`.
    public var paceSuffix: String { "/" + symbol }
}

/// Formatting for workout numerals, in the style of the Workout app.
///
/// The text is built by hand rather than with a formatter so it is the same on every device and in tests.
/// Missing or invalid values show a placeholder instead of a misleading zero.
public enum WorkoutFormat {
    /// Shown for a missing heart rate, energy or distance.
    public static let placeholder = "--"
    /// Shown for a pace that cannot be computed or is too slow to be meaningful.
    public static let pacePlaceholder = "--'--\""
    /// Paces of an hour or more per unit show the placeholder: the wearer is standing still.
    public static let maximumPace: TimeInterval = 3_600
    /// Below this distance, in meters, the average pace is too noisy to show.
    public static let minimumPaceDistance: Double = 10

    /// Elapsed time: `"05:21"`, `"1:02:05"`, or `"05:21.47"` with hundredths. Hundredths are cut, not rounded,
    /// like a stopwatch. Negative and invalid values give `"00:00"`.
    public static func elapsedTime(_ seconds: TimeInterval, showsHundredths: Bool = false) -> String {
        let seconds = seconds.isFinite ? min(max(seconds, 0), 359_999.99) : 0
        let totalHundredths = Int((seconds * 100 + 1e-6).rounded(.down))
        let totalSeconds = totalHundredths / 100
        let hours = totalSeconds / 3_600
        let minutes = (totalSeconds % 3_600) / 60
        let rest = totalSeconds % 60
        var text = hours > 0
            ? "\(hours):\(NumberText.twoDigits(minutes)):\(NumberText.twoDigits(rest))"
            : "\(NumberText.twoDigits(minutes)):\(NumberText.twoDigits(rest))"
        if showsHundredths {
            text += "." + NumberText.twoDigits(totalHundredths % 100)
        }
        return text
    }

    /// A pace in minutes and seconds per unit: `312` gives `"5'12\""`. Missing, zero, invalid or very slow paces
    /// give ``pacePlaceholder``.
    public static func pace(_ secondsPerUnit: TimeInterval?) -> String {
        guard let secondsPerUnit, secondsPerUnit.isFinite, secondsPerUnit > 0, secondsPerUnit < maximumPace else {
            return pacePlaceholder
        }
        let total = Int(secondsPerUnit.rounded())
        return "\(total / 60)'\(NumberText.twoDigits(total % 60))\""
    }

    /// The average pace, in seconds per `unit`, of `distance` meters covered in `elapsed` seconds.
    /// `nil` below ``minimumPaceDistance`` or for invalid values.
    public static func averagePace(elapsed: TimeInterval, distance: Double?, unit: DistanceUnit) -> TimeInterval? {
        guard let distance, distance.isFinite, distance >= minimumPaceDistance, elapsed.isFinite, elapsed > 0 else {
            return nil
        }
        return elapsed / (distance / unit.meters)
    }

    /// A pace in seconds per kilometer converted to seconds per `unit`.
    public static func pace(secondsPerKilometer: TimeInterval?, in unit: DistanceUnit) -> TimeInterval? {
        guard let secondsPerKilometer, secondsPerKilometer.isFinite, secondsPerKilometer > 0 else { return nil }
        return secondsPerKilometer * unit.meters / 1_000
    }

    /// A distance in `unit` with `fractionDigits` decimals: `5_236` meters gives `"5.24"`.
    /// Missing, negative or invalid distances give ``placeholder``.
    public static func distance(_ meters: Double?, unit: DistanceUnit, fractionDigits: Int = 2) -> String {
        guard let meters, meters.isFinite, meters >= 0 else { return placeholder }
        return NumberText.fixed(meters / unit.meters, digits: fractionDigits)
    }

    /// Heart rate in whole beats per minute: `"152"`. Missing or impossible values give ``placeholder``.
    public static func heartRate(_ beatsPerMinute: Double?) -> String {
        guard let beatsPerMinute, beatsPerMinute.isFinite, beatsPerMinute > 0, beatsPerMinute < 400 else {
            return placeholder
        }
        return "\(Int(beatsPerMinute.rounded()))"
    }

    /// Energy in whole kilocalories: `"286"`. Missing or negative values give ``placeholder``.
    public static func energy(_ kilocalories: Double?) -> String {
        guard let kilocalories, kilocalories.isFinite, kilocalories >= 0, kilocalories < 1e7 else {
            return placeholder
        }
        return "\(Int(kilocalories.rounded()))"
    }
}
