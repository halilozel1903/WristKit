import SwiftUI

/// Binds the Digital Crown to `value` on watchOS: the view becomes focusable, takes focus when it appears and
/// turns crown rotation into changes of `value`, with detent haptics. On other platforms it does nothing,
/// so the same views compile and preview on iOS and macOS.
struct CrownRotation: ViewModifier {
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double?
    let wraps: Bool
    let hapticFeedback: Bool

    #if os(watchOS)
    @FocusState private var isFocused: Bool
    #endif

    init(value: Binding<Double>, range: ClosedRange<Double>, step: Double?, wraps: Bool, hapticFeedback: Bool) {
        self._value = value
        self.range = range
        self.step = step
        self.wraps = wraps
        self.hapticFeedback = hapticFeedback
    }

    @ViewBuilder
    func body(content: Content) -> some View {
        #if os(watchOS)
        if range.lowerBound < range.upperBound {
            content
                .focusable()
                .focused($isFocused)
                .digitalCrownRotation(
                    $value,
                    from: range.lowerBound,
                    through: range.upperBound,
                    by: step,
                    sensitivity: .medium,
                    isContinuous: wraps,
                    isHapticFeedbackEnabled: hapticFeedback
                )
                .onAppear { isFocused = true }
        } else {
            content
        }
        #else
        content
        #endif
    }
}
