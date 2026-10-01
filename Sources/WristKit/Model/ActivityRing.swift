import SwiftUI

/// One ring of an ``ActivityRings`` view: a value, a goal and the gradient it is drawn with.
public struct ActivityRing: Identifiable, Hashable, Sendable {
    public var id: String
    /// A short name such as "Move".
    public var title: String
    /// Progress so far, in any unit.
    public var value: Double
    /// The goal in the same unit. Values past the goal draw extra laps.
    public var goal: Double
    /// The unit shown in summaries: `"KCAL"`.
    public var unit: String
    /// The color at the start of the ring (12 o'clock).
    public var startColor: Color
    /// The color at the end of the ring.
    public var endColor: Color
    /// An optional SF Symbol for legends.
    public var symbolName: String?

    public init(
        id: String,
        title: String,
        value: Double,
        goal: Double,
        unit: String = "",
        startColor: Color,
        endColor: Color,
        symbolName: String? = nil
    ) {
        self.id = id
        self.title = title
        self.value = value
        self.goal = goal
        self.unit = unit
        self.startColor = startColor
        self.endColor = endColor
        self.symbolName = symbolName
    }

    /// A one-color ring.
    public init(id: String, title: String, value: Double, goal: Double, unit: String = "", color: Color, symbolName: String? = nil) {
        self.init(id: id, title: title, value: value, goal: goal, unit: unit, startColor: color, endColor: color, symbolName: symbolName)
    }

    /// The sanitized progress, including laps past the goal.
    public var progress: RingProgress { RingProgress(value: value, goal: goal) }

    /// Value and goal in whole numbers: `"412/500"`.
    public var valueText: String {
        "\(NumberText.fixed(value, digits: 0))/\(NumberText.fixed(goal, digits: 0))"
    }

    /// Value, goal and unit: `"412/500 KCAL"`.
    public var summaryText: String {
        unit.isEmpty ? valueText : "\(valueText) \(unit)"
    }

    /// A red Move ring in kilocalories.
    public static func move(_ value: Double, goal: Double = 500) -> ActivityRing {
        ActivityRing(
            id: "move", title: "Move", value: value, goal: goal, unit: "KCAL",
            startColor: WristPalette.moveStart, endColor: WristPalette.moveEnd, symbolName: "flame.fill"
        )
    }

    /// A green Exercise ring in minutes.
    public static func exercise(_ value: Double, goal: Double = 30) -> ActivityRing {
        ActivityRing(
            id: "exercise", title: "Exercise", value: value, goal: goal, unit: "MIN",
            startColor: WristPalette.exerciseStart, endColor: WristPalette.exerciseEnd, symbolName: "figure.run"
        )
    }

    /// A cyan Stand ring in hours.
    public static func stand(_ value: Double, goal: Double = 12) -> ActivityRing {
        ActivityRing(
            id: "stand", title: "Stand", value: value, goal: goal, unit: "HRS",
            startColor: WristPalette.standStart, endColor: WristPalette.standEnd, symbolName: "figure.stand"
        )
    }
}
