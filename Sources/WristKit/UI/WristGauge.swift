import SwiftUI

/// A round gauge with a gradient arc, a marker at the current value and a large numeral in the middle.
///
/// ```swift
/// WristGauge(value: heartRate, in: 40...200, unit: "BPM", symbolName: "heart.fill")
/// ```
public struct WristGauge: View {
    private let value: Double
    private let scale: GaugeScale
    private let valueText: String?
    private let unit: String?
    private let symbolName: String?
    private let colors: [Color]
    private let showsBounds: Bool
    private let lineWidth: CGFloat?

    /// - Parameters:
    ///   - value: The current value; values outside `range` pin the marker to the end of the arc.
    ///   - range: The values at the start and end of the arc.
    ///   - valueText: The numeral in the middle; by default the value rounded to a whole number.
    ///   - unit: A small label under the numeral, such as "BPM".
    ///   - symbolName: An SF Symbol above the numeral.
    ///   - colors: The gradient along the arc, from low to high.
    ///   - showsBounds: Whether the lower and upper bounds are shown in the gap at the bottom.
    ///   - lineWidth: The width of the arc; by default it scales with the gauge.
    ///   - startAngle: Where the arc starts, in degrees clockwise from 3 o'clock.
    ///   - sweep: How far the arc goes, in degrees.
    public init(
        value: Double,
        in range: ClosedRange<Double>,
        valueText: String? = nil,
        unit: String? = nil,
        symbolName: String? = nil,
        colors: [Color] = WristPalette.heartRateZones,
        showsBounds: Bool = true,
        lineWidth: CGFloat? = nil,
        startAngle: Double = 135,
        sweep: Double = 270
    ) {
        self.value = value
        self.scale = GaugeScale(range: range, startAngle: startAngle, sweep: sweep)
        self.valueText = valueText
        self.unit = unit
        self.symbolName = symbolName
        self.colors = colors
        self.showsBounds = showsBounds
        self.lineWidth = lineWidth
    }

    public var body: some View {
        GeometryReader { proxy in
            let side = max(min(proxy.size.width, proxy.size.height), 1)
            let width = lineWidth ?? max(side * 0.085, 3)
            ZStack {
                GaugeDial(fraction: scale.fraction(for: value), scale: scale, colors: colors, lineWidth: width)

                VStack(spacing: 0) {
                    if let symbolName {
                        Image(systemName: symbolName)
                            .font(.system(size: side * 0.11, weight: .semibold))
                            .foregroundStyle(colors.last ?? .primary)
                    }
                    Text(displayText)
                        .font(.system(size: side * 0.27, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .contentTransition(.numericText(value: value))
                    if let unit {
                        Text(unit)
                            .font(.system(size: side * 0.09, weight: .semibold, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, width * 2)

                if showsBounds {
                    HStack {
                        Text(NumberText.fixed(scale.range.lowerBound, digits: 0))
                        Spacer(minLength: 0)
                        Text(NumberText.fixed(scale.range.upperBound, digits: 0))
                    }
                    .font(.system(size: side * 0.08, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, side * 0.22)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, side * 0.04)
                }
            }
            .frame(width: side, height: side)
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityValue([displayText, unit].compactMap { $0 }.joined(separator: " "))
    }

    private var displayText: String {
        valueText ?? NumberText.fixed(value, digits: 0)
    }
}

/// The arc of a gauge with a marker. The arc and the marker are laid out from 3 o'clock and then rotated
/// to the scale's start angle, so the gradient always runs from the start to the end of the arc.
struct GaugeDial: View {
    let fraction: Double
    let scale: GaugeScale
    let colors: [Color]
    let lineWidth: CGFloat
    var trackOpacity: Double = 1

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let radius = max((side - lineWidth) / 2, 0)
            let gradient = AngularGradient(
                colors: colors.isEmpty ? [.primary] : colors,
                center: .center,
                startAngle: .zero,
                endAngle: .degrees(scale.sweep)
            )
            ZStack {
                Circle()
                    .trim(from: 0, to: scale.sweep / 360)
                    .stroke(gradient, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .opacity(trackOpacity)
                    .padding(lineWidth / 2)

                Circle()
                    .fill(Color.white)
                    .overlay(Circle().strokeBorder(Color.black, lineWidth: max(lineWidth * 0.22, 1)))
                    .frame(width: lineWidth * 1.2, height: lineWidth * 1.2)
                    .offset(x: radius)
                    .rotationEffect(.degrees(scale.sweep * fraction))
            }
            .frame(width: side, height: side)
            .rotationEffect(.degrees(scale.startAngle))
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}
