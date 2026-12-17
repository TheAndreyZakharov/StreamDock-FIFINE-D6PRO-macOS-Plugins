import AppKit

// Two measured limits, read from the same snapshot as the existing layouts.
// The upper halves share one center and show how much of each window remains.
enum SemicircleLayout {
    struct Row {
        let period: String
        let remaining: Int?
        let reset: String
    }

    static func draw(_ canvas: CGContext, short: Row, long: Row, style: KeyStyle) {
        let bg = style.background.usingColorSpace(.sRGB)
        let light = bg.map { 0.213 * $0.redComponent + 0.715 * $0.greenComponent + 0.072 * $0.blueComponent > 0.55 } ?? false
        let neutral = (light ? NSColor.black : NSColor.white).withAlphaComponent(0.48)
        let track = (light ? NSColor.black : NSColor.white).withAlphaComponent(0.18)
        let center = CGPoint(x: 63, y: 52)
        let stroke = min(8, max(5, style.stroke + 3))

        func ink(_ hex: UInt32) -> NSColor {
            NSColor(srgbRed: CGFloat(hex >> 16) / 255,
                    green: CGFloat((hex >> 8) & 255) / 255,
                    blue: CGFloat(hex & 255) / 255, alpha: 1)
        }
        // Meter colors carry the remaining-usage meaning and don't inherit
        // the icon accent. Dark variants keep the bands distinct on light themes.
        func tone(_ remaining: Int?) -> NSColor {
            guard let remaining else { return neutral }
            if remaining >= 75 { return ink(light ? 0x087737 : 0x42EA88) }
            if remaining >= 40 { return ink(light ? 0x826000 : 0xFFDC59) }
            if remaining >= 15 { return ink(light ? 0x9B4600 : 0xFFA048) }
            return ink(light ? 0xB31940 : 0xFF526D)
        }
        func arc(_ radius: CGFloat, to angle: CGFloat, in color: NSColor) {
            canvas.setStrokeColor(color.cgColor)
            canvas.addArc(center: center, radius: radius, startAngle: .pi, endAngle: angle, clockwise: true)
            canvas.strokePath()
        }

        canvas.saveGState()
        canvas.setLineWidth(stroke)
        canvas.setLineCap(.round)
        for (row, radius, y) in [(short, CGFloat(45), CGFloat(31)), (long, CGFloat(33), CGFloat(14))] {
            let color = tone(row.remaining)
            arc(radius, to: 0, in: track)
            if let remaining = row.remaining, remaining > 0 {
                let fraction = min(1, CGFloat(remaining) / 100)
                arc(radius, to: .pi * (1 - fraction), in: color)
            }
            // A real 0% still gets a red dot; a missing window gets a neutral
            // dot and a dash. Neither requires the viewer to decode hue alone.
            canvas.setFillColor(color.cgColor)
            canvas.fillEllipse(in: CGRect(x: 7, y: y + 3, width: 5, height: 5))
            style.label(canvas, row.period, x: 29, y: y + 2, size: 9, color: .white, maxWidth: 29)
            style.label(canvas, row.remaining.map { "\($0)%" } ?? "—",
                        x: 63, y: y, size: 16, color: .white, minimum: 10, maxWidth: 40)
            style.label(canvas, row.reset, x: 103, y: y + 2, size: 9, color: .white, maxWidth: 35)
        }
        canvas.restoreGState()
    }
}
