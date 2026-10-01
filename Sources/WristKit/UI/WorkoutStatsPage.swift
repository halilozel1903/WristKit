import SwiftUI

/// A page of big workout numerals in the style of the Workout app: elapsed time in yellow, then heart rate,
/// energy, distance and pace, each with a small unit label.
///
/// The page is driven by a ``WorkoutSnapshot``, so it works with HealthKit, a timer or canned data alike:
///
/// ```swift
/// TimelineView(.periodic(from: start, by: 1)) { context in
///     WorkoutStatsPage(session.snapshot(at: context.date), title: "Outdoor Run", symbolName: "figure.run")
/// }
/// ```
public struct WorkoutStatsPage: View {
    private let snapshot: WorkoutSnapshot
    private let metrics: [WorkoutMetric]
    private let unit: DistanceUnit
    private let title: String?
    private let symbolName: String?
    private let tint: Color
    private let showsHundredths: Bool

    /// - Parameters:
    ///   - snapshot: The numbers to show.
    ///   - metrics: The lines, from top to bottom.
    ///   - unit: Kilometers or miles for distance and pace.
    ///   - title: The workout name in the header, such as "Outdoor Run".
    ///   - symbolName: An SF Symbol for the workout in the header.
    ///   - tint: The color of the header.
    ///   - showsHundredths: Whether the elapsed time shows hundredths of a second.
    public init(
        _ snapshot: WorkoutSnapshot,
        metrics: [WorkoutMetric] = [.elapsedTime, .heartRate, .activeEnergy, .distance, .averagePace],
        unit: DistanceUnit = .kilometers,
        title: String? = nil,
        symbolName: String? = nil,
        tint: Color = WristPalette.exerciseStart,
        showsHundredths: Bool = true
    ) {
        self.snapshot = snapshot
        self.metrics = metrics
        self.unit = unit
        self.title = title
        self.symbolName = symbolName
        self.tint = tint
        self.showsHundredths = showsHundredths
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if title != nil || symbolName != nil {
                HStack(spacing: 6) {
                    if let symbolName {
                        Image(systemName: symbolName)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(tint)
                            .frame(width: 26, height: 26)
                            .background(Circle().fill(tint.opacity(0.22)))
                    }
                    if let title {
                        Text(title)
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundStyle(tint)
                            .lineLimit(1)
                    }
                }
                .padding(.bottom, 2)
            }
            ForEach(metrics, id: \.self) { metric in
                WorkoutStatRow(metric: metric, snapshot: snapshot, unit: unit, showsHundredths: showsHundredths)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// One line of numerals: the elapsed time is larger and yellow, heart rate gets a red heart.
public struct WorkoutStatRow: View {
    private let metric: WorkoutMetric
    private let snapshot: WorkoutSnapshot
    private let unit: DistanceUnit
    private let showsHundredths: Bool

    public init(metric: WorkoutMetric, snapshot: WorkoutSnapshot, unit: DistanceUnit = .kilometers, showsHundredths: Bool = true) {
        self.metric = metric
        self.snapshot = snapshot
        self.unit = unit
        self.showsHundredths = showsHundredths
    }

    public var body: some View {
        let isTime = metric == .elapsedTime
        let valueText = metric.valueText(for: snapshot, unit: unit, showsHundredths: showsHundredths)
        HStack(alignment: .firstTextBaseline, spacing: 3) {
            Text(valueText)
                .font(.system(size: isTime ? 36 : 30, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(isTime ? WristPalette.workoutTime : Color.primary)
            if let suffix = metric.suffix(unit: unit) {
                Text(suffix)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(suffixColor)
            }
            if metric == .heartRate {
                Image(systemName: "heart.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(WristPalette.heartRate)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(metric.title)
        .accessibilityValue([valueText, metric.suffix(unit: unit)].compactMap { $0 }.joined(separator: " "))
    }

    private var suffixColor: Color {
        switch metric {
        case .heartRate: WristPalette.heartRate
        case .activeEnergy: WristPalette.energy
        default: Color.secondary
        }
    }
}
