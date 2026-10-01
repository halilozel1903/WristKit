import SwiftUI
#if canImport(WidgetKit) && (os(watchOS) || os(iOS))
import WidgetKit
#endif

// Small views sized for the WidgetKit accessory families on Apple Watch. They are plain SwiftUI views:
// return them from a widget's entry view, or show them inside the app, without needing a widget extension.
// In the accented and vibrant rendering modes, the parts that carry color are marked as accentable.

/// Activity rings for `.accessoryCircular`.
public struct CircularRingsComplication: View {
    private let rings: [ActivityRing]

    public init(rings: [ActivityRing]) {
        self.rings = rings
    }

    public var body: some View {
        ActivityRings(rings, trackOpacity: 0.3)
            .padding(2)
            .wristAccentable()
    }
}

/// A small gauge with a numeral, for `.accessoryCircular`.
public struct CircularGaugeComplication: View {
    private let value: Double
    private let scale: GaugeScale
    private let valueText: String?
    private let symbolName: String?
    private let colors: [Color]

    public init(
        value: Double,
        in range: ClosedRange<Double>,
        valueText: String? = nil,
        symbolName: String? = nil,
        colors: [Color] = WristPalette.heartRateZones
    ) {
        self.value = value
        self.scale = GaugeScale(range: range)
        self.valueText = valueText
        self.symbolName = symbolName
        self.colors = colors
    }

    public var body: some View {
        GeometryReader { proxy in
            let side = max(min(proxy.size.width, proxy.size.height), 1)
            ZStack {
                GaugeDial(fraction: scale.fraction(for: value), scale: scale, colors: colors, lineWidth: max(side * 0.1, 2))
                    .wristAccentable()
                Text(valueText ?? NumberText.fixed(value, digits: 0))
                    .font(.system(size: side * 0.3, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .padding(.horizontal, side * 0.16)
                if let symbolName {
                    Image(systemName: symbolName)
                        .font(.system(size: side * 0.17, weight: .bold))
                        .foregroundStyle(colors.last ?? .primary)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                        .wristAccentable()
                }
            }
            .frame(width: side, height: side)
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

/// A title, a large value and an optional progress bar, for `.accessoryRectangular`.
public struct RectangularStatComplication: View {
    private let title: String
    private let value: String
    private let unit: String?
    private let symbolName: String?
    private let tint: Color
    private let progress: Double?

    public init(title: String, value: String, unit: String? = nil, symbolName: String? = nil, tint: Color = .green, progress: Double? = nil) {
        self.title = title
        self.value = value
        self.unit = unit
        self.symbolName = symbolName
        self.tint = tint
        self.progress = progress
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                if let symbolName {
                    Image(systemName: symbolName)
                }
                Text(title.uppercased())
                    .lineLimit(1)
            }
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .foregroundStyle(tint)
            .wristAccentable()

            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(.system(size: 28, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                if let unit {
                    Text(unit)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)

            if let progress {
                ProgressCapsule(fraction: progress, tint: tint)
                    .frame(height: 5)
                    .wristAccentable()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

/// Activity rings beside one line per ring ("412/500 KCAL"), for `.accessoryRectangular`.
public struct RectangularRingsComplication: View {
    private let rings: [ActivityRing]

    public init(rings: [ActivityRing]) {
        self.rings = rings
    }

    public var body: some View {
        HStack(spacing: 8) {
            ActivityRings(rings, trackOpacity: 0.3)
                .wristAccentable()
            VStack(alignment: .leading, spacing: 0) {
                ForEach(rings) { ring in
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text(ring.valueText)
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                        Text(ring.unit)
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(ring.startColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .wristAccentable()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

/// A symbol with an optional short value, for the center of `.accessoryCorner`.
/// Add the curved text or gauge yourself with `.widgetLabel { … }`.
public struct CornerComplication: View {
    private let symbolName: String
    private let valueText: String?
    private let tint: Color

    public init(symbolName: String, valueText: String? = nil, tint: Color = .green) {
        self.symbolName = symbolName
        self.valueText = valueText
        self.tint = tint
    }

    public var body: some View {
        VStack(spacing: 0) {
            Image(systemName: symbolName)
                .font(.system(size: valueText == nil ? 22 : 15, weight: .semibold))
                .foregroundStyle(tint)
                .wristAccentable()
            if let valueText {
                Text(valueText)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

extension View {
    /// Marks the view as part of the accent group in WidgetKit's accented rendering mode. Does nothing
    /// outside a widget or on platforms without accessory widgets.
    @ViewBuilder
    func wristAccentable(_ accentable: Bool = true) -> some View {
        #if canImport(WidgetKit) && (os(watchOS) || os(iOS))
        self.widgetAccentable(accentable)
        #else
        self
        #endif
    }
}
