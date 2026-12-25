<p align="center">
  <img src="docs/banner.svg" alt="WristKit: SwiftUI components for Apple Watch" width="100%">
</p>

<p align="center">
  <a href="https://github.com/halilozel1903/WristKit/actions/workflows/ci.yml"><img src="https://github.com/halilozel1903/WristKit/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/Swift-6.2%2B-F05138?logo=swift&logoColor=white" alt="Swift 6.2 or newer">
  <img src="https://img.shields.io/badge/watchOS-11%2B-000000?logo=apple" alt="watchOS 11+">
  <img src="https://img.shields.io/badge/iOS%20%C2%B7%20macOS-18%2B%20%C2%B7%2015%2B-000000?logo=apple" alt="iOS 18+ and macOS 15+">
  <img src="https://img.shields.io/badge/SPM-compatible-brightgreen" alt="Swift Package Manager">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT License"></a>
</p>

**WristKit** is a set of SwiftUI components for Apple Watch: **activity-style rings** that keep going past the goal with an overflow lap, round **gauges**, **Digital Crown** steppers and pickers with haptics, **workout stat pages** with big numerals, and small **complication-ready views** for the WidgetKit accessory families. The math behind them (ring laps, gauge mapping, crown stepping and workout formatting) is plain Swift with no UI types, so it is fully unit tested.

```swift
ActivityRings([.move(412), .exercise(38), .stand(9)])
    .frame(width: 120, height: 120)
```

## Screenshots

Captured from the example app on an Apple Watch simulator by CI. All numbers are made up.

| Activity rings | Workout | Gauge | Crown stepper |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/rings.png" alt="Move, Exercise and Stand rings; the Exercise ring is past its goal and draws a second lap with a shadow under its end, above the totals 412/500 KCAL, 38/30 MIN and 9/12 HRS" width="200"> | <img src="docs/screenshots/workout.png" alt="Outdoor Run stats: elapsed time 28:41.27 in yellow, 152 BPM with a red heart, 5.24 KM and an average pace of 5'28 per kilometer" width="200"> | <img src="docs/screenshots/gauge.png" alt="A heart rate gauge from 40 to 200 with a blue to red gradient and a marker at 152 BPM, labelled Zone 4, above three circular complications" width="200"> | <img src="docs/screenshots/picker.png" alt="A Distance Goal stepper showing 7.5 KM with minus and plus buttons and a green progress bar" width="200"> |

## Features

- **`ActivityRings`**: concentric rings with angular gradients. Past 100 % a ring draws a second lap over the first, with a shadow under its rounded end, exactly like the Activity app. Line widths fit any size automatically; `ActivityRingView` draws a single ring.
- **`WristGauge`**: a 270° gauge with a gradient arc, a marker at the value, a big numeral, a unit, an SF Symbol and the bounds in the gap. The angle and sweep are configurable.
- **`CrownStepper`**: a large numeral you change with the Digital Crown in whole steps, with a haptic click at every detent, minus / plus buttons and a progress bar. Supports decimals, wrapping and continuous values.
- **`CrownPicker`**: a compact wheel of options turned with the Digital Crown; the selection sits in a tinted capsule with its neighbours fading above and below. Can wrap around.
- **`WorkoutStatsPage`**: the Workout app look: yellow elapsed time with hundredths, heart rate, active energy, distance, average and current pace, in kilometers or miles, driven by a plain `WorkoutSnapshot`.
- **Complication-ready views**: `CircularRingsComplication`, `CircularGaugeComplication`, `RectangularStatComplication`, `RectangularRingsComplication` and `CornerComplication`, sized for `.accessoryCircular`, `.accessoryRectangular` and `.accessoryCorner`, with accentable parts for the tinted watch faces. Use them in a widget or anywhere in your app; no widget extension is required.
- **Accessible**: rings, gauges and stats read as one element with a value; steppers and pickers support VoiceOver's adjustable action.
- **Tested logic**: `RingProgress`, `RingLayout`, `GaugeScale`, `CrownStepping` and `WorkoutFormat`, with Swift Testing. Locale-independent numerals, and NaN, infinity, negative values and zero goals are handled everywhere.
- **Swift 6 strict concurrency**, zero dependencies. Built for watchOS 11; also compiles on iOS 18 and macOS 15 (the Digital Crown parts are watchOS only, the buttons work everywhere), so previews and `swift test` run on a Mac.

## Installation

### Swift Package Manager

In Xcode choose **File › Add Package Dependencies…** and enter:

```
https://github.com/halilozel1903/WristKit
```

Or add it to `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/halilozel1903/WristKit", from: "1.1.0")
]
```

## Usage

### Activity rings

```swift
import SwiftUI
import WristKit

struct ActivityView: View {
    let move: Double, exercise: Double, stand: Double

    var body: some View {
        ActivityRings([
            .move(move, goal: 500),          // red, KCAL
            .exercise(exercise, goal: 30),   // green, MIN
            .stand(stand, goal: 12),         // cyan, HRS
        ])
        .frame(width: 120, height: 120)
    }
}
```

Any ring works, with one color or a gradient:

```swift
let steps = ActivityRing(id: "steps", title: "Steps", value: 6_480, goal: 10_000, unit: "STEPS", color: .orange)
let water = ActivityRing(id: "water", title: "Water", value: 1.2, goal: 2, startColor: .blue, endColor: .cyan)

ActivityRings([steps, water], lineWidth: 14, spacing: 3)
steps.summaryText   // "6480/10000 STEPS"
```

The progress math is available on its own:

```swift
let progress = RingProgress(value: 675, goal: 500)
progress.fraction       // 1.35
progress.lapIndex       // 1: drawing the second lap
progress.lapFraction    // 0.35
progress.headAngle      // 126°: where the end of the ring is
progress.percentText    // "135%"
```

### Gauge

```swift
WristGauge(value: heartRate, in: 40...200, unit: "BPM", symbolName: "heart.fill")
    .frame(height: 110)

WristGauge(
    value: 0.72,
    in: 0...1,
    valueText: "72%",
    colors: [.green, .yellow, .red],
    showsBounds: false,
    startAngle: 180,
    sweep: 180                          // a half circle
)
```

`GaugeScale` maps values to the arc, and finds zones:

```swift
let scale = GaugeScale(range: 40...200)
scale.fraction(for: 120)            // 0.5
scale.angle(for: 120)               // 270°: straight up
scale.ticks(count: 5)               // [40, 80, 120, 160, 200]
GaugeScale.zoneIndex(for: 152, thresholds: [114, 133, 152, 171])   // 3: zone 4
```

### Digital Crown

```swift
@State private var goal = 5.0
@State private var minutes = 30.0
@State private var activity = "Outdoor Run"

CrownStepper("Distance Goal", value: $goal, in: 1...42, step: 0.5, unit: "KM")

CrownStepper("Timer", value: $minutes, in: 0...59, step: 1, wraps: true, unit: "MIN") { value in
    "\(Int(value)) min"
}

CrownPicker("Workout", selection: $activity, options: ["Outdoor Run", "Walk", "Cycle", "Swim"], wraps: true)
```

On watchOS the view takes focus when it appears and the crown moves the value one step per detent, with haptics. On iOS and macOS the buttons do the same. The stepping rules are a plain value:

```swift
let stepping = CrownStepping(range: 0...10, step: 0.5)
stepping.snap(3.3)                  // 3.5
stepping.stepped(9.5, by: 4)        // 10: clamped
stepping.text(for: 7.5)             // "7.5"

let minutes = CrownStepping(range: 0...59, step: 1, wraps: true)
minutes.stepped(59, by: 1)          // 0
```

### Workout stats

```swift
struct RunView: View {
    let session: RunSession   // your HKWorkoutSession / HKLiveWorkoutBuilder wrapper

    var body: some View {
        TimelineView(.periodic(from: session.startDate, by: 1)) { context in
            WorkoutStatsPage(
                WorkoutSnapshot(
                    elapsed: session.elapsedTime(at: context.date),
                    heartRate: session.heartRate,           // BPM
                    activeEnergy: session.activeEnergy,     // kcal
                    distance: session.distance,             // meters
                    currentPacePerKilometer: session.pace   // seconds per km
                ),
                metrics: [.elapsedTime, .heartRate, .distance, .averagePace],
                unit: .kilometers,
                title: "Outdoor Run",
                symbolName: "figure.run"
            )
        }
    }
}
```

The formatting is available on its own:

```swift
WorkoutFormat.elapsedTime(1_721.27, showsHundredths: true)   // "28:41.27"
WorkoutFormat.elapsedTime(3_725)                             // "1:02:05"
WorkoutFormat.pace(312)                                      // "5'12\""
WorkoutFormat.averagePace(elapsed: 1_500, distance: 5_000, unit: .kilometers)   // 300
WorkoutFormat.distance(5_236, unit: .kilometers)             // "5.24"
WorkoutFormat.heartRate(nil)                                 // "--"
```

### Complications

The views fit the WidgetKit accessory families. Return them from your widget's entry view:

```swift
import WidgetKit
import WristKit

struct ActivityComplicationView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ActivityEntry

    var body: some View {
        switch family {
        case .accessoryCircular:
            CircularRingsComplication(rings: entry.rings)
        case .accessoryRectangular:
            RectangularRingsComplication(rings: entry.rings)
        case .accessoryCorner:
            CornerComplication(symbolName: "flame.fill", tint: .red)
                .widgetLabel {
                    ProgressView(value: entry.rings[0].progress.lapFraction)
                }
        default:
            RectangularStatComplication(title: "Move", value: "412", unit: "KCAL", symbolName: "flame.fill", tint: .red, progress: 0.82)
        }
    }
}
```

```swift
CircularGaugeComplication(value: 152, in: 40...200, symbolName: "heart.fill")
RectangularStatComplication(title: "Heart Rate", value: "152", unit: "BPM", symbolName: "heart.fill", tint: .red, progress: 0.7)
```

The parts that carry color are marked `widgetAccentable`, so they pick up the tint of accented watch faces. They are ordinary views, so you can also show them inside your app.

## How it works

Each ring is a stack of layers rotated to start at 12 o'clock: a faint track, a full gradient lap under an overflowing ring, round caps and the current lap as a trimmed circle stroked with an `AngularGradient` that ends exactly where the arc ends. The arc has flat ends and the round caps are separate circles underneath, so the start of the ring never picks up the end color of the gradient, and the head of an overflowing lap casts its shadow onto the lap below. Everything is built from `trim`, `rotationEffect` and gradients, so value changes animate smoothly. The gauge uses the same idea with a 270° arc rotated to its start angle. On watchOS the crown views become focusable, take focus on appear and bind `digitalCrownRotation` to a value with a stride, so the crown snaps to detents with haptics; `CrownStepping` snaps, clamps or wraps that value. The crown code is behind `#if os(watchOS)`, so the same views build on iOS and macOS.

## Example app

The `Example` folder contains a standalone Apple Watch app with vertically paged screens: activity rings, a live workout, a heart rate gauge, a crown stepper, a crown picker and complications. It uses [XcodeGen](https://github.com/yonaskolb/XcodeGen) so no project file has to live in the repo:

```bash
brew install xcodegen
cd Example && xcodegen generate
open WristDemo.xcodeproj
```

Launch it with `-screenshot rings`, `workout`, `gauge` or `picker` to open the scenes used for the screenshots above.

## Requirements

- Xcode 26 or later (Swift 6.2 or newer); built and tested with Xcode 27 and Swift 6.4
- watchOS 11+ (iOS 18+ and macOS 15+ are supported too)

## Contributing

Issues and pull requests are welcome. Please run `swift test` before opening a PR.

## License

WristKit is available under the MIT license. See [LICENSE](LICENSE).
