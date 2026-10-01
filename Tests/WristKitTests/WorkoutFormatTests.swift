import Foundation
import Testing
@testable import WristKit

@Suite("WorkoutFormat")
struct WorkoutFormatTests {
    @Test(arguments: [
        (0.0, "00:00"), (42.0, "00:42"), (75.0, "01:15"), (599.99, "09:59"), (3_725.0, "1:02:05"),
        (36_000.0, "10:00:00"), (-5.0, "00:00"), (Double.nan, "00:00"),
    ])
    func elapsedTime(seconds: Double, expected: String) {
        #expect(WorkoutFormat.elapsedTime(seconds) == expected)
    }

    @Test func elapsedTimeWithHundredths() {
        #expect(WorkoutFormat.elapsedTime(75.45, showsHundredths: true) == "01:15.45")
        #expect(WorkoutFormat.elapsedTime(1_721.279, showsHundredths: true) == "28:41.27")
        #expect(WorkoutFormat.elapsedTime(3_600.5, showsHundredths: true) == "1:00:00.50")
        #expect(WorkoutFormat.elapsedTime(0, showsHundredths: true) == "00:00.00")
    }

    @Test(arguments: [
        (312.0 as Double?, "5'12\""), (59.6 as Double?, "1'00\""), (605.0 as Double?, "10'05\""),
        (nil as Double?, "--'--\""), (0.0 as Double?, "--'--\""), (Double.infinity as Double?, "--'--\""),
        (4_000.0 as Double?, "--'--\""),
    ])
    func pace(seconds: Double?, expected: String) {
        #expect(WorkoutFormat.pace(seconds) == expected)
    }

    @Test func averagePace() {
        #expect(WorkoutFormat.averagePace(elapsed: 1_500, distance: 5_000, unit: .kilometers) == 300)
        let perMile = WorkoutFormat.averagePace(elapsed: 1_500, distance: 5_000, unit: .miles)
        #expect(perMile.map { isClose($0, 482.8032) } == true)
        #expect(WorkoutFormat.averagePace(elapsed: 30, distance: 5, unit: .kilometers) == nil)
        #expect(WorkoutFormat.averagePace(elapsed: 0, distance: 5_000, unit: .kilometers) == nil)
        #expect(WorkoutFormat.averagePace(elapsed: 100, distance: nil, unit: .kilometers) == nil)
    }

    @Test func paceConversion() {
        #expect(WorkoutFormat.pace(secondsPerKilometer: 300, in: .kilometers) == 300)
        let perMile = WorkoutFormat.pace(secondsPerKilometer: 300, in: .miles)
        #expect(perMile.map { isClose($0, 482.8032) } == true)
        #expect(WorkoutFormat.pace(secondsPerKilometer: -1, in: .miles) == nil)
    }

    @Test func distance() {
        #expect(WorkoutFormat.distance(5_236, unit: .kilometers) == "5.24")
        #expect(WorkoutFormat.distance(450, unit: .kilometers) == "0.45")
        #expect(WorkoutFormat.distance(0, unit: .kilometers) == "0.00")
        #expect(WorkoutFormat.distance(1_609.344, unit: .miles) == "1.00")
        #expect(WorkoutFormat.distance(42_195, unit: .kilometers, fractionDigits: 1) == "42.2")
        #expect(WorkoutFormat.distance(nil, unit: .kilometers) == "--")
        #expect(WorkoutFormat.distance(-3, unit: .kilometers) == "--")
    }

    @Test func heartRateAndEnergy() {
        #expect(WorkoutFormat.heartRate(151.6) == "152")
        #expect(WorkoutFormat.heartRate(nil) == "--")
        #expect(WorkoutFormat.heartRate(0) == "--")
        #expect(WorkoutFormat.heartRate(.nan) == "--")
        #expect(WorkoutFormat.energy(286.4) == "286")
        #expect(WorkoutFormat.energy(0) == "0")
        #expect(WorkoutFormat.energy(-1) == "--")
    }

    @Test func units() {
        #expect(DistanceUnit.kilometers.symbol == "KM")
        #expect(DistanceUnit.miles.paceSuffix == "/MI")
        #expect(DistanceUnit.miles.meters == 1_609.344)
    }
}

@Suite("WorkoutMetric")
struct WorkoutMetricTests {
    let snapshot = WorkoutSnapshot(
        elapsed: 1_721.27,
        heartRate: 152,
        activeEnergy: 286,
        distance: 5_240,
        currentPacePerKilometer: 312
    )

    @Test func valueTexts() {
        #expect(WorkoutMetric.elapsedTime.valueText(for: snapshot, unit: .kilometers) == "28:41")
        #expect(WorkoutMetric.elapsedTime.valueText(for: snapshot, unit: .kilometers, showsHundredths: true) == "28:41.27")
        #expect(WorkoutMetric.heartRate.valueText(for: snapshot, unit: .kilometers) == "152")
        #expect(WorkoutMetric.activeEnergy.valueText(for: snapshot, unit: .kilometers) == "286")
        #expect(WorkoutMetric.distance.valueText(for: snapshot, unit: .kilometers) == "5.24")
        #expect(WorkoutMetric.distance.valueText(for: snapshot, unit: .miles) == "3.26")
        // 1721.27 s over 5.24 km is 328.5 s per km.
        #expect(WorkoutMetric.averagePace.valueText(for: snapshot, unit: .kilometers) == "5'28\"")
        #expect(WorkoutMetric.currentPace.valueText(for: snapshot, unit: .kilometers) == "5'12\"")
        #expect(WorkoutMetric.currentPace.valueText(for: snapshot, unit: .miles) == "8'22\"")
    }

    @Test func emptySnapshotShowsPlaceholders() {
        let empty = WorkoutSnapshot()
        #expect(WorkoutMetric.elapsedTime.valueText(for: empty, unit: .kilometers) == "00:00")
        #expect(WorkoutMetric.heartRate.valueText(for: empty, unit: .kilometers) == "--")
        #expect(WorkoutMetric.averagePace.valueText(for: empty, unit: .kilometers) == "--'--\"")
    }

    @Test func suffixes() {
        #expect(WorkoutMetric.elapsedTime.suffix(unit: .kilometers) == nil)
        #expect(WorkoutMetric.heartRate.suffix(unit: .kilometers) == "BPM")
        #expect(WorkoutMetric.distance.suffix(unit: .miles) == "MI")
        #expect(WorkoutMetric.averagePace.suffix(unit: .kilometers) == "/KM AVG")
        #expect(WorkoutMetric.currentPace.suffix(unit: .miles) == "/MI")
    }
}

@Suite("NumberText")
struct NumberTextTests {
    @Test func fixed() {
        #expect(NumberText.fixed(5.236, digits: 2) == "5.24")
        #expect(NumberText.fixed(2.5, digits: 0) == "3")
        #expect(NumberText.fixed(-1.5, digits: 1) == "-1.5")
        #expect(NumberText.fixed(-0.04, digits: 1) == "0.0")
        #expect(NumberText.fixed(3.05, digits: 2) == "3.05")
        #expect(NumberText.fixed(.nan, digits: 2) == "0")
    }

    @Test func twoDigits() {
        #expect(NumberText.twoDigits(7) == "07")
        #expect(NumberText.twoDigits(42) == "42")
    }
}
