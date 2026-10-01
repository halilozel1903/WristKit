import SwiftUI

/// A compact wheel of options you turn with the Digital Crown.
///
/// The selected option sits in the middle in a tinted capsule, with its neighbours fading above and below.
/// Each crown detent moves one option, with a haptic click on watchOS; tapping a neighbour selects it too.
///
/// ```swift
/// @State private var activity = "Run"
///
/// CrownPicker("Workout", selection: $activity, options: ["Run", "Walk", "Cycle", "Swim"], wraps: true)
/// ```
public struct CrownPicker<Value: Hashable>: View {
    @Binding private var selection: Value
    private let options: [Value]
    private let title: String?
    private let wraps: Bool
    private let tint: Color
    private let label: (Value) -> String

    @State private var crownValue: Double
    @State private var tapCount = 0

    /// - Parameters:
    ///   - title: A small caption above the wheel.
    ///   - selection: The selected option. A value that is not in `options` shows the first option.
    ///   - options: The options from top to bottom.
    ///   - wraps: Whether turning past the last option continues with the first.
    ///   - tint: The color of the selection capsule.
    ///   - label: The text for an option.
    public init(
        _ title: String? = nil,
        selection: Binding<Value>,
        options: [Value],
        wraps: Bool = false,
        tint: Color = .green,
        label: @escaping (Value) -> String
    ) {
        self._selection = selection
        self.options = options
        self.title = title
        self.wraps = wraps
        self.tint = tint
        self.label = label
        self._crownValue = State(initialValue: Double(options.firstIndex(of: selection.wrappedValue) ?? 0))
    }

    private var stepping: CrownStepping {
        CrownStepping(range: 0...Double(max(options.count - 1, 0)), step: 1, wraps: wraps)
    }

    private var selectedIndex: Int {
        options.firstIndex(of: selection) ?? 0
    }

    public var body: some View {
        VStack(spacing: 4) {
            if let title {
                Text(title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            VStack(spacing: 2) {
                ForEach(-2...2, id: \.self) { offset in
                    slot(offset: offset)
                }
            }
            .animation(.snappy(duration: 0.2), value: selectedIndex)
        }
        .modifier(CrownRotation(
            value: $crownValue,
            range: stepping.range,
            step: 1,
            wraps: wraps,
            hapticFeedback: true
        ))
        .onChange(of: crownValue) { _, newValue in
            guard !options.isEmpty else { return }
            let option = options[stepping.index(of: newValue)]
            if option != selection {
                selection = option
            }
        }
        .onChange(of: selection) { _, newValue in
            if let index = options.firstIndex(of: newValue), stepping.index(of: crownValue) != index {
                crownValue = Double(index)
            }
        }
        .sensoryFeedback(.selection, trigger: tapCount)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title ?? "Picker")
        .accessibilityValue(options.isEmpty ? "" : label(options[selectedIndex]))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: move(by: 1)
            case .decrement: move(by: -1)
            @unknown default: break
            }
        }
    }

    /// The option `offset` places away from the selection, or `nil` past the ends of a list that does not wrap.
    private func optionIndex(offset: Int) -> Int? {
        guard !options.isEmpty else { return nil }
        let target = selectedIndex + offset
        if wraps {
            return CrownStepping.wrap(target, count: options.count)
        }
        return options.indices.contains(target) ? target : nil
    }

    @ViewBuilder
    private func slot(offset: Int) -> some View {
        let isSelected = offset == 0
        let distance = abs(offset)
        Group {
            if let index = optionIndex(offset: offset) {
                Button {
                    select(index)
                } label: {
                    Text(label(options[index]))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else {
                Text(" ")
            }
        }
        .font(.system(size: isSelected ? 22 : 15, weight: isSelected ? .semibold : .medium, design: .rounded))
        .foregroundStyle(isSelected ? Color.primary : Color.secondary)
        .opacity(isSelected ? 1 : (distance == 1 ? 0.75 : 0.4))
        .frame(maxWidth: .infinity, minHeight: isSelected ? 36 : 22)
        .background {
            if isSelected {
                Capsule()
                    .fill(tint.opacity(0.28))
                    .overlay(Capsule().strokeBorder(tint, lineWidth: 1.5))
            }
        }
    }

    private func select(_ index: Int) {
        guard options.indices.contains(index) else { return }
        selection = options[index]
        crownValue = Double(index)
        tapCount += 1
    }

    private func move(by steps: Int) {
        guard let index = optionIndex(offset: steps) else { return }
        select(index)
    }
}

extension CrownPicker where Value: CustomStringConvertible {
    /// A picker that labels each option with its `description`.
    public init(
        _ title: String? = nil,
        selection: Binding<Value>,
        options: [Value],
        wraps: Bool = false,
        tint: Color = .green
    ) {
        self.init(title, selection: selection, options: options, wraps: wraps, tint: tint) { $0.description }
    }
}
