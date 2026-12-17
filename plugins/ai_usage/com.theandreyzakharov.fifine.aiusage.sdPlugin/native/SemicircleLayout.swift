import AppKit

enum UsageMeterPalette {
    static func isLight(_ background: NSColor) -> Bool {
        background.usingColorSpace(.sRGB).map {
            0.213 * $0.redComponent + 0.715 * $0.greenComponent + 0.072 * $0.blueComponent > 0.55
        } ?? false
    }

    static func ink(_ remaining: Int, light: Bool) -> NSColor {
        // Original Battery Overview gradient. Preserve the same hue but
        // darken it on light backgrounds so yellow is still legible.
        NSColor(hue: 0.34 * CGFloat(remaining) / 100, saturation: 0.84,
                brightness: light ? 0.58 : 0.96, alpha: 1)
    }
}

// Two measured limits, read from the same snapshot as the existing layouts.
// The upper halves share one center and show how much of each window remains.
enum SemicircleLayout {
    struct Row {
        let period: String
        let remaining: Int?
        let reset: String
    }

    static func draw(_ canvas: CGContext, short: Row, long: Row, style: KeyStyle) {
        let light = UsageMeterPalette.isLight(style.background)
        let showTitle = style.showTitle
        let neutral = (light ? NSColor.black : NSColor.white).withAlphaComponent(0.48)
        let track = (light ? NSColor.black : NSColor.white).withAlphaComponent(0.18)
        let center = CGPoint(x: 63, y: showTitle ? 52 : 57)
        let stroke = min(8, max(5, style.stroke + 3))

        func arc(_ radius: CGFloat, to angle: CGFloat, in color: NSColor) {
            canvas.setStrokeColor(color.cgColor)
            canvas.addArc(center: center, radius: radius, startAngle: .pi, endAngle: angle, clockwise: true)
            canvas.strokePath()
        }

        canvas.saveGState()
        canvas.setLineWidth(stroke)
        canvas.setLineCap(.round)
        let rows: [(Row, CGFloat, CGFloat)] = [
            (short, showTitle ? 45 : 52, showTitle ? 31 : 34),
            (long, showTitle ? 33 : 38, 14),
        ]
        for (row, radius, y) in rows {
            let color = row.remaining.map { UsageMeterPalette.ink($0, light: light) } ?? neutral
            arc(radius, to: 0, in: track)
            if let remaining = row.remaining, remaining > 0 {
                let fraction = min(1, CGFloat(remaining) / 100)
                arc(radius, to: .pi * (1 - fraction), in: color)
            }
            // A real 0% still gets a red dot; a missing window gets a neutral
            // dot and a dash. Neither requires the viewer to decode hue alone.
            canvas.setFillColor(color.cgColor)
            canvas.fillEllipse(in: CGRect(x: 7, y: y + 3, width: 5, height: 5))
            style.label(canvas, row.period, x: 29, y: y + 2, size: showTitle ? 9 : 10, color: .white, maxWidth: 29)
            style.label(canvas, row.remaining.map { "\($0)%" } ?? "—",
                        x: 63, y: y, size: showTitle ? 16 : 18, color: .white, minimum: 10, maxWidth: showTitle ? 40 : 44)
            style.label(canvas, row.reset, x: 103, y: y + 2, size: showTitle ? 9 : 10, color: .white, maxWidth: 35)
        }
        canvas.restoreGState()
    }
}
