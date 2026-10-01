import SwiftUI

/// A large numeral you change with the Digital Crown, with minus and plus buttons and a progress bar.
///
/// The crown moves the value in whole steps, with a haptic click at each one on watchOS. The buttons step too,
/// and VoiceOver users can swipe up and down. On iOS and macOS only the buttons are available.
///
/// ```swift
/// @State private var goal = 5.0
///
/// CrownStepper("Distance Goal", value: $goal, in: 1...42, step: 0.5, unit: "KM")
/// ```
public struct CrownStepper: View {
    @Binding private var value: Double
    private let stepping: CrownStepping
    private let title: String?
    private let unit: String?
    private let tint: Color
    private let format: ((Double) -> String)?

    @State private var crownValue: Double
    @State private var feedbackTrigger = 0

    /// - Parameters:
    ///   - title: A small caption above the numeral.
    ///   - value: The value, kept snapped to a step inside `range`.
    ///   - range: The allowed values.
    ///   - step: The distance between two crown detents; `0` makes the value continuous.
    ///   - wraps: Whether turning past one end continues from the other.
    ///   - unit: A small label under the numeral.
    ///   - tint: The color of the unit, the buttons and the progress bar.
    ///   - format: Turns the value into the numeral; by default it shows as many decimals as the step needs.
    public init(
        _ title: String? = nil,
        value: Binding<Double>,
        in range: ClosedRange<Double>,
        step: Double = 1,
        wraps: Bool = false,
        unit: String? = nil,
        tint: Color = .green,
        format: ((Double) -> String)? = nil
    ) {
        let stepping = CrownStepping(range: range, step: step, wraps: wraps)
        self._value = value
        self.stepping = stepping
        self.title = title
        self.unit = unit
        self.tint = tint
        self.format = format
        self._crownValue = State(initialValue: stepping.snap(value.wrappedValue))
    }

    public var body: some View {
        VStack(spacing: 6) {
            if let title {
                Text(title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            HStack(spacing: 4) {
                stepButton(-1, systemName: "minus")
                VStack(spacing: 0) {
                    Text(text)
                        .font(.system(size: 48, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .contentTransition(.numericText(value: value))
                    if let unit {
                        Text(unit)
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(tint)
                    }
                }
                .frame(maxWidth: .infinity)
                stepButton(1, systemName: "plus")
            }

            ProgressCapsule(fraction: stepping.fraction(of: value), tint: tint)
                .frame(height: 6)
                .padding(.horizontal, 8)
        }
        .animation(.snappy(duration: 0.2), value: value)
        .modifier(CrownRotation(
            value: $crownValue,
            range: stepping.range,
            step: stepping.isContinuous ? nil : stepping.step,
            wraps: stepping.wraps,
            hapticFeedback: true
        ))
        .onChange(of: crownValue) { _, newValue in
            let snapped = stepping.snap(newValue)
            if snapped != value {
                value = snapped
            }
        }
        .onChange(of: value) { _, newValue in
            // Follow changes made elsewhere, but leave the crown alone while it is between two detents.
            if abs(newValue - crownValue) > max(stepping.step / 2, 1e-9) {
                crownValue = newValue
            }
        }
        .sensoryFeedback(.selection, trigger: feedbackTrigger)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title ?? "Value")
        .accessibilityValue([text, unit].compactMap { $0 }.joined(separator: " "))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: change(by: 1)
            case .decrement: change(by: -1)
            @unknown default: break
            }
        }
    }

    private var text: String {
        format?(value) ?? stepping.text(for: value)
    }

    private func stepButton(_ steps: Int, systemName: String) -> some View {
        Button {
            change(by: steps)
        } label: {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(tint)
                .frame(width: 32, height: 32)
                .background(Circle().fill(tint.opacity(0.2)))
        }
        .buttonStyle(.plain)
        .disabled(!stepping.canStep(value, by: steps))
        .opacity(stepping.canStep(value, by: steps) ? 1 : 0.35)
    }

    private func change(by steps: Int) {
        let newValue = stepping.isContinuous
            ? stepping.clamp(value + Double(steps) * 0.1 * (stepping.range.upperBound - stepping.range.lowerBound))
            : stepping.stepped(value, by: steps)
        guard newValue != value else { return }
        value = newValue
        crownValue = newValue
        feedbackTrigger += 1
    }
}

/// A rounded progress bar that fills from the leading edge.
struct ProgressCapsule: View {
    let fraction: Double
    let tint: Color

    var body: some View {
        GeometryReader { proxy in
            let clamped = fraction.isFinite ? min(max(fraction, 0), 1) : 0
            ZStack(alignment: .leading) {
                Capsule().fill(tint.opacity(0.25))
                if clamped > 0 {
                    Capsule()
                        .fill(tint)
                        .frame(width: max(proxy.size.height, proxy.size.width * clamped))
                }
            }
        }
    }
}
