import SwiftUI
import WristKit

struct ContentView: View {
    let scene: ScreenshotScene?

    var body: some View {
        NavigationStack {
            if let scene {
                // A single page with no paging, so every capture looks the same.
                page(for: scene)
            } else {
                TabView {
                    RingsPage()
                    LiveWorkoutPage()
                    GaugePage()
                    PickerPage()
                    WheelPage()
                    ComplicationsPage()
                }
                .tabViewStyle(.verticalPage)
            }
        }
    }

    @ViewBuilder
    private func page(for scene: ScreenshotScene) -> some View {
        switch scene {
        case .rings: RingsPage()
        // Four lines fit the smaller watches without scrolling.
        case .workout: WorkoutPage(snapshot: DemoData.run, metrics: [.elapsedTime, .heartRate, .distance, .averagePace])
        case .gauge: GaugePage()
        case .picker: PickerPage()
        }
    }
}

struct RingsPage: View {
    var body: some View {
        VStack(spacing: 8) {
            ActivityRings(DemoData.rings)
                .frame(maxHeight: 112)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(DemoData.rings) { ring in
                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                        Text(ring.valueText)
                            .font(.system(size: 19, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                        Text(ring.unit)
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                        Spacer(minLength: 0)
                        Text(ring.progress.percentText)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                    .foregroundStyle(ring.startColor)
                }
            }
        }
        .padding(.horizontal, 4)
        .navigationTitle("Activity")
    }
}

struct WorkoutPage: View {
    let snapshot: WorkoutSnapshot
    var metrics: [WorkoutMetric] = [.elapsedTime, .heartRate, .activeEnergy, .distance, .averagePace]

    var body: some View {
        WorkoutStatsPage(snapshot, metrics: metrics, title: "Outdoor Run", symbolName: "figure.run")
            .padding(.horizontal, 4)
    }
}

struct LiveWorkoutPage: View {
    @State private var start = Date()

    var body: some View {
        TimelineView(.periodic(from: start, by: 1)) { context in
            ScrollView {
                WorkoutPage(snapshot: DemoData.liveRun(elapsed: context.date.timeIntervalSince(start)))
            }
        }
    }
}

struct GaugePage: View {
    var body: some View {
        let zone = GaugeScale.zoneIndex(for: DemoData.heartRate, thresholds: DemoData.zoneThresholds)
        VStack(spacing: 6) {
            WristGauge(value: DemoData.heartRate, in: 40...200, unit: "BPM", symbolName: "heart.fill")
                .frame(maxHeight: 104)
            Text("ZONE \(zone + 1)")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(WristPalette.heartRateZones[min(zone, WristPalette.heartRateZones.count - 1)])
            HStack(spacing: 12) {
                CircularGaugeComplication(value: DemoData.heartRate, in: 40...200, symbolName: "heart.fill")
                    .frame(width: 44, height: 44)
                CircularRingsComplication(rings: DemoData.rings)
                    .frame(width: 44, height: 44)
                CornerComplication(symbolName: "figure.run", valueText: "5.24", tint: WristPalette.exerciseStart)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color.white.opacity(0.12)))
            }
        }
        .navigationTitle("Heart Rate")
    }
}

struct PickerPage: View {
    @State private var goal = 7.5

    var body: some View {
        VStack(spacing: 10) {
            CrownStepper(
                "Distance Goal",
                value: $goal,
                in: 1...42,
                step: 0.5,
                unit: "KM",
                tint: WristPalette.exerciseStart
            )
            Text("Turn the Digital Crown")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 4)
        .navigationTitle("Goal")
    }
}

struct WheelPage: View {
    @State private var workout = DemoData.workouts[0]

    var body: some View {
        CrownPicker("Workout", selection: $workout, options: DemoData.workouts, wraps: true, tint: WristPalette.exerciseStart)
            .padding(.horizontal, 4)
            .navigationTitle("Start")
    }
}

struct ComplicationsPage: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                RectangularRingsComplication(rings: DemoData.rings)
                    .frame(height: 64)
                    .padding(8)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.1)))
                RectangularStatComplication(
                    title: "Heart Rate",
                    value: "152",
                    unit: "BPM",
                    symbolName: "heart.fill",
                    tint: WristPalette.heartRate,
                    progress: GaugeScale.heartRate.fraction(for: 152)
                )
                .frame(height: 64)
                .padding(8)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.1)))
            }
        }
        .navigationTitle("Complications")
    }
}
