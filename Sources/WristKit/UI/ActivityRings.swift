import SwiftUI

/// Concentric activity rings in the style of the Activity app.
///
/// Each ring is drawn with a gradient from its start color to its end color. Past the goal, the ring keeps going
/// as a second lap over the first, with a shadow under its rounded end so the overlap stays visible.
///
/// ```swift
/// ActivityRings([.move(412), .exercise(38), .stand(9)])
///     .frame(width: 120, height: 120)
/// ```
public struct ActivityRings: View {
    private let rings: [ActivityRing]
    private let lineWidth: CGFloat?
    private let spacing: CGFloat?
    private let trackOpacity: Double

    /// - Parameters:
    ///   - rings: The rings from the outside in.
    ///   - lineWidth: The stroke width of every ring; by default it fits the rings into the available square.
    ///   - spacing: The gap between rings; by default a small share of the line width.
    ///   - trackOpacity: The opacity of the unfilled track behind each ring.
    public init(_ rings: [ActivityRing], lineWidth: CGFloat? = nil, spacing: CGFloat? = nil, trackOpacity: Double = 0.22) {
        self.rings = rings
        self.lineWidth = lineWidth
        self.spacing = spacing
        self.trackOpacity = trackOpacity
    }

    public var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let layout = RingLayout(
                side: Double(side),
                count: rings.count,
                lineWidth: lineWidth.map { Double($0) },
                spacing: spacing.map { Double($0) }
            )
            ZStack {
                ForEach(Array(rings.enumerated()), id: \.element.id) { index, ring in
                    RingView(
                        progress: ring.progress,
                        startColor: ring.startColor,
                        endColor: ring.endColor,
                        lineWidth: CGFloat(layout.lineWidth),
                        trackOpacity: trackOpacity
                    )
                    .padding(CGFloat(layout.inset(forRingAt: index)))
                }
            }
            .frame(width: side, height: side)
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Activity rings")
        .accessibilityValue(rings.map { "\($0.title) \($0.progress.percentText)" }.joined(separator: ", "))
    }
}

/// A single activity ring that fills its square. Use it on its own or through ``ActivityRings``.
public struct ActivityRingView: View {
    private let ring: ActivityRing
    private let lineWidth: CGFloat?

    public init(_ ring: ActivityRing, lineWidth: CGFloat? = nil) {
        self.ring = ring
        self.lineWidth = lineWidth
    }

    public var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let layout = RingLayout(side: Double(side), count: 1, lineWidth: lineWidth.map { Double($0) })
            RingView(
                progress: ring.progress,
                startColor: ring.startColor,
                endColor: ring.endColor,
                lineWidth: CGFloat(layout.lineWidth),
                trackOpacity: 0.22
            )
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ring.title)
        .accessibilityValue(ring.progress.percentText)
    }
}

/// Draws one ring. Layers from the bottom: the track, the full lap underneath an overflowing ring,
/// the round caps and the gradient arc of the current lap with flat ends.
///
/// The arc uses flat (butt) ends with separate round caps underneath so the start of the ring never picks up
/// the end color of the gradient, and the head of an overflowing lap can cast a shadow onto the lap below.
struct RingView: View {
    let progress: RingProgress
    let startColor: Color
    let endColor: Color
    let lineWidth: CGFloat
    let trackOpacity: Double

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let radius = max((side - lineWidth) / 2, 0)
            let lap = progress.lapFraction
            ZStack {
                Circle()
                    .stroke(endColor.opacity(trackOpacity), lineWidth: lineWidth)
                    .padding(lineWidth / 2)

                if progress.isOverflowing {
                    Circle()
                        .stroke(
                            AngularGradient(colors: [startColor, endColor], center: .center, startAngle: .zero, endAngle: .degrees(360)),
                            lineWidth: lineWidth
                        )
                        .padding(lineWidth / 2)
                } else if lap > 0 {
                    cap(startColor)
                        .offset(x: radius)
                }

                if lap > 0 {
                    // The head. Before rotation it sits at 3 o'clock and travels downwards, so a positive y offset
                    // puts the shadow ahead of it, onto the lap underneath.
                    cap(endColor)
                        .shadow(
                            color: .black.opacity(progress.isOverflowing ? 0.6 : 0),
                            radius: lineWidth * 0.18,
                            x: 0,
                            y: lineWidth * 0.14
                        )
                        .offset(x: radius)
                        .rotationEffect(.degrees(360 * lap))

                    Circle()
                        .trim(from: 0, to: lap)
                        .stroke(
                            AngularGradient(colors: [startColor, endColor], center: .center, startAngle: .zero, endAngle: .degrees(360 * lap)),
                            style: StrokeStyle(lineWidth: lineWidth, lineCap: .butt)
                        )
                        .padding(lineWidth / 2)
                }
            }
            .frame(width: side, height: side)
            // Circles start at 3 o'clock; rings start at 12.
            .rotationEffect(.degrees(-90))
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }

    /// A round cap as wide as the ring, centered; callers move it onto the ring.
    private func cap(_ color: Color) -> some View {
        Circle()
            .fill(color)
            .frame(width: lineWidth, height: lineWidth)
    }
}
