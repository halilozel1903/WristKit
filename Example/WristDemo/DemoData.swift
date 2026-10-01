import Foundation
import WristKit

/// Made-up numbers for the demo. Fixed values keep the screenshots identical on every run.
enum DemoData {
    static let rings: [ActivityRing] = [
        .move(412, goal: 500),
        .exercise(38, goal: 30),
        .stand(9, goal: 12),
    ]

    static let run = WorkoutSnapshot(
        elapsed: 1_721.27,
        heartRate: 152,
        activeEnergy: 286,
        distance: 5_240,
        currentPacePerKilometer: 312
    )

    /// A run that started `elapsed` seconds ago, for the live page.
    static func liveRun(elapsed: TimeInterval) -> WorkoutSnapshot {
        WorkoutSnapshot(
            elapsed: elapsed,
            heartRate: 138 + 14 * sin(elapsed / 20),
            activeEnergy: elapsed * 0.17,
            distance: elapsed * 3.05,
            currentPacePerKilometer: 318 + 12 * cos(elapsed / 30)
        )
    }

    static let heartRate: Double = 152
    /// Lower bounds of heart rate zones 2 to 5.
    static let zoneThresholds: [Double] = [114, 133, 152, 171]

    static let workouts = ["Outdoor Run", "Outdoor Walk", "Outdoor Cycle", "Pool Swim", "Yoga", "HIIT", "Rowing"]
}
