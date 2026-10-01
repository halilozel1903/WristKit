import Foundation

/// Scenes used by CI to capture the README screenshots.
/// Launch with `-screenshot <scene>`; normal launches are unaffected.
enum ScreenshotScene: String {
    /// Move, Exercise (past its goal, on its second lap) and Stand rings with their totals.
    case rings
    /// The numerals of an outdoor run, frozen at a fixed time.
    case workout
    /// A heart rate gauge in zone 4 with two circular complications below.
    case gauge
    /// A distance goal set with the Digital Crown.
    case picker

    static var current: ScreenshotScene? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "-screenshot"), arguments.indices.contains(index + 1) else {
            return nil
        }
        return ScreenshotScene(rawValue: arguments[index + 1])
    }
}
