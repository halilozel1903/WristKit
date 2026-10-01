import Foundation

/// The live numbers of a workout at one moment. Feed a new snapshot to ``WorkoutStatsPage`` whenever
/// your `HKLiveWorkoutBuilder` delegate or timer fires.
public struct WorkoutSnapshot: Hashable, Sendable {
    /// Time since the workout started, in seconds, excluding pauses.
    public var elapsed: TimeInterval
    /// The latest heart rate in beats per minute.
    public var heartRate: Double?
    /// Active energy burned so far, in kilocalories.
    public var activeEnergy: Double?
    /// Distance covered so far, in meters.
    public var distance: Double?
    /// The current (rolling) pace in seconds per kilometer.
    public var currentPacePerKilometer: TimeInterval?

    public init(
        elapsed: TimeInterval = 0,
        heartRate: Double? = nil,
        activeEnergy: Double? = nil,
        distance: Double? = nil,
        currentPacePerKilometer: TimeInterval? = nil
    ) {
        self.elapsed = elapsed
        self.heartRate = heartRate
        self.activeEnergy = activeEnergy
        self.distance = distance
        self.currentPacePerKilometer = currentPacePerKilometer
    }

    /// The average pace so far in seconds per `unit`, or `nil` before the first few meters.
    public func averagePace(in unit: DistanceUnit) -> TimeInterval? {
        WorkoutFormat.averagePace(elapsed: elapsed, distance: distance, unit: unit)
    }

    /// The current pace in seconds per `unit`.
    public func currentPace(in unit: DistanceUnit) -> TimeInterval? {
        WorkoutFormat.pace(secondsPerKilometer: currentPacePerKilometer, in: unit)
    }
}

/// One line of a ``WorkoutStatsPage``.
public enum WorkoutMetric: String, CaseIterable, Hashable, Sendable {
    case elapsedTime
    case heartRate
    case activeEnergy
    case distance
    case averagePace
    case currentPace

    /// The numeral for this metric: `"28:41.27"`, `"152"`, `"5'12\""`.
    public func valueText(for snapshot: WorkoutSnapshot, unit: DistanceUnit, showsHundredths: Bool = false) -> String {
        switch self {
        case .elapsedTime: WorkoutFormat.elapsedTime(snapshot.elapsed, showsHundredths: showsHundredths)
        case .heartRate: WorkoutFormat.heartRate(snapshot.heartRate)
        case .activeEnergy: WorkoutFormat.energy(snapshot.activeEnergy)
        case .distance: WorkoutFormat.distance(snapshot.distance, unit: unit)
        case .averagePace: WorkoutFormat.pace(snapshot.averagePace(in: unit))
        case .currentPace: WorkoutFormat.pace(snapshot.currentPace(in: unit))
        }
    }

    /// The small label after the numeral: `"BPM"`, `"KCAL"`, `"KM"`, `"/KM AVG"`. `nil` for elapsed time.
    public func suffix(unit: DistanceUnit) -> String? {
        switch self {
        case .elapsedTime: nil
        case .heartRate: "BPM"
        case .activeEnergy: "KCAL"
        case .distance: unit.symbol
        case .averagePace: unit.paceSuffix + " AVG"
        case .currentPace: unit.paceSuffix
        }
    }

    /// A spoken name for VoiceOver.
    public var title: String {
        switch self {
        case .elapsedTime: "Elapsed time"
        case .heartRate: "Heart rate"
        case .activeEnergy: "Active energy"
        case .distance: "Distance"
        case .averagePace: "Average pace"
        case .currentPace: "Current pace"
        }
    }
}
