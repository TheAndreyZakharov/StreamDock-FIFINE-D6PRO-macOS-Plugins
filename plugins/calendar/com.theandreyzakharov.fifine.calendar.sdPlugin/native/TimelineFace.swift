import AppKit
import CoreText

enum TimelineFace {
    static func draw(_ model: CalendarStats, on canvas: CGContext, style: KeyStyle) {
        let timeline = CalendarTimeline(model: model)
        let chartTop: CGFloat = style.showTitle ? 80 : 97
        let bottom: CGFloat = 12
        let dayTitle: CGFloat = style.showTitle ? 94 : 111
        let swatchY = chartTop + 4
        let foreground = style.foreground.usingColorSpace(.sRGB) ?? .white
        let background = style.background.usingColorSpace(.sRGB) ?? .black
        let brightness = 0.213 * background.redComponent + 0.715 * background.greenComponent + 0.072 * background.blueComponent
        let level = 0.213 * foreground.redComponent + 0.715 * foreground.greenComponent + 0.072 * foreground.blueComponent
        let ink: NSColor = abs(brightness-level) >= 0.32 ? foreground : brightness > 0.5 ? .black : .white
        func y(_ minute: Double) -> CGFloat { chartTop - CGFloat(minute / 1440) * (chartTop - bottom) }
        func label(_ value: String, x: CGFloat, y: CGFloat, size: CGFloat, alpha: CGFloat = 1) {
            let font = NSFont.monospacedDigitSystemFont(ofSize: size, weight: .semibold)
            let text = CTLineCreateWithAttributedString(NSAttributedString(string: value,
                attributes: [.font: font, .foregroundColor: ink.withAlphaComponent(alpha)]))
            canvas.textPosition = CGPoint(x: x - CGFloat(CTLineGetTypographicBounds(text, nil, nil, nil)) / 2, y: y)
            CTLineDraw(text, canvas)
        }
        func tone(_ hex: String?) -> NSColor {
            guard let hex, hex.count == 7, hex.hasPrefix("#"), let rgb = UInt32(hex.dropFirst(), radix: 16) else {
                return style.accent ?? .systemBlue
            }
            return NSColor(srgbRed: CGFloat(rgb >> 16 & 255) / 255, green: CGFloat(rgb >> 8 & 255) / 255,
                           blue: CGFloat(rgb & 255) / 255, alpha: 1)
        }
        let columnWidth: CGFloat = 43
        let origins: [CGFloat] = [23, 70]
        for (index, day) in timeline.days.enumerated() {
            let x = origins[index]
            label(index == 0 ? "TODAY" : "TOMORROW", x: x + columnWidth / 2, y: dayTitle, size: 7.8)
            canvas.setFillColor(ink.withAlphaComponent(0.06).cgColor)
            canvas.fill(CGRect(x: x, y: bottom, width: columnWidth, height: chartTop-bottom))
            canvas.fill(CGRect(x: x, y: swatchY, width: columnWidth, height: 5))
            let swatches = Array(day.allDay.prefix(10))
            let swatchWidth = (columnWidth - CGFloat(max(0, swatches.count-1))) / CGFloat(max(1, swatches.count))
            for (i, color) in swatches.enumerated() {
                canvas.setFillColor(tone(color).cgColor)
                canvas.fill(CGRect(x: x + CGFloat(i)*(swatchWidth+1), y: swatchY, width: swatchWidth, height: 5))
            }
        }
        for hour in [0, 6, 12, 18, 24] {
            let location = y(Double(hour * 60))
            canvas.setFillColor(ink.withAlphaComponent(0.23).cgColor)
            for x in origins { canvas.fill(CGRect(x: x, y: location, width: columnWidth, height: 0.65)) }
            label(String(format:"%02d", hour), x: 14, y: location-2, size: 6.8, alpha: 0.85)
        }
        for (index, day) in timeline.days.enumerated() {
            let x = origins[index]
            for block in day.timed {
                let gap: CGFloat = block.lanes > 12 ? 0 : 1
                let step = columnWidth / CGFloat(max(1, block.lanes))
                let left = x + CGFloat(block.lane) * step + gap/2
                let top = min(chartTop, max(bottom+1.5, y(block.start)))
                let low = max(bottom, min(top-1.5, y(block.end)))
                let rect = CGRect(x: left, y: low, width: step-gap, height: top-low)
                canvas.setFillColor(tone(block.color).cgColor)
                canvas.addPath(CGPath(roundedRect: rect, cornerWidth: min(1.5, rect.width/2),
                                      cornerHeight: min(1.5, rect.height/2), transform: nil))
                canvas.fillPath()
            }
            if day.allDay.isEmpty && day.timed.isEmpty {
                label(model.eventFeed.complete ? "FREE" : "—", x: x + columnWidth/2,
                      y: (bottom+chartTop)/2+3, size: 8, alpha: 0.72)
            }
        }
        if !model.eventFeed.complete { label("PARTIAL", x: 63, y: 3, size: 7) }
    }
}
