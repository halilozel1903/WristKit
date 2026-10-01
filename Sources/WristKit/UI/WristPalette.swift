import SwiftUI

/// The colors WristKit uses by default, tuned for the black background of Apple Watch.
public enum WristPalette {
    public static var moveStart: Color { Color(red: 0.88, green: 0.0, blue: 0.08) }
    public static var moveEnd: Color { Color(red: 1.0, green: 0.2, blue: 0.53) }
    public static var exerciseStart: Color { Color(red: 0.45, green: 0.93, blue: 0.0) }
    public static var exerciseEnd: Color { Color(red: 0.73, green: 1.0, blue: 0.27) }
    public static var standStart: Color { Color(red: 0.0, green: 0.75, blue: 0.9) }
    public static var standEnd: Color { Color(red: 0.2, green: 1.0, blue: 0.94) }

    /// The yellow of the elapsed time in a workout.
    public static var workoutTime: Color { Color(red: 1.0, green: 0.84, blue: 0.04) }
    /// The red of heart rate.
    public static var heartRate: Color { Color(red: 1.0, green: 0.22, blue: 0.37) }
    /// The magenta of active energy.
    public static var energy: Color { Color(red: 0.98, green: 0.25, blue: 0.62) }

    /// Blue to red, for heart rate zones and other gauges from low to high.
    public static var heartRateZones: [Color] {
        [
            Color(red: 0.25, green: 0.6, blue: 1.0),
            Color(red: 0.3, green: 0.85, blue: 0.4),
            Color(red: 1.0, green: 0.84, blue: 0.04),
            Color(red: 1.0, green: 0.55, blue: 0.1),
            Color(red: 1.0, green: 0.22, blue: 0.3),
        ]
    }
}
