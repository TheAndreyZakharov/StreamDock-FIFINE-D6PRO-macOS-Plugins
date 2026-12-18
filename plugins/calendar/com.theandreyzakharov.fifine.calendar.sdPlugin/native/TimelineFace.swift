import AppKit
import CoreText

enum TimelineFace {
    static func draw(_ model: CalendarStats, range: CalendarTimeline.Range, on canvas: CGContext, style: KeyStyle, stale: Bool) {
        let timeline = CalendarTimeline(model: model, range: range)
        let chartTop: CGFloat = style.showTitle ? 86 : 101
        let bottom: CGFloat = 5
        let dayTitle = chartTop + 13
        let swatchY = chartTop + 3
        let foreground = style.foreground.usingColorSpace(.sRGB) ?? .white
        let background = style.background.usingColorSpace(.sRGB) ?? .black
        let brightness = 0.213 * background.redComponent + 0.715 * background.greenComponent + 0.072 * background.blueComponent
        let level = 0.213 * foreground.redComponent + 0.715 * foreground.greenComponent + 0.072 * foreground.blueComponent
        let ink: NSColor = abs(brightness-level) >= 0.32 ? foreground : brightness > 0.5 ? .black : .white
        let todayAccent = style.accent ?? .systemCyan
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
        let count = timeline.days.count
        let gutter: CGFloat = 1
        let left: CGFloat = 14
        let right: CGFloat = 124
        let columnWidth = (right - left - gutter * CGFloat(count-1)) / CGFloat(count)
        func x(_ index: Int) -> CGFloat { left + CGFloat(index) * (columnWidth + gutter) }
        func today(_ day: CalendarTimeline.Day) -> Bool {
            day.date.map { model.calendar.isDate($0, inSameDayAs: model.now) } ?? false
        }
        if style.showTitle { style.label(canvas, "MICRO CALENDAR", y: 113, size: 10, color: .white) }
        for (index, day) in timeline.days.enumerated() {
            let origin = x(index)
            let current = today(day)
            let name: String
            if range == .week {
                name = day.date.map { String(model.calendar.component(.day, from: $0)) } ?? "—"
            } else {
                name = range == .tomorrow || (range == .twoDays && index == 1) ? "TOMORROW" : "TODAY"
            }
            if current {
                canvas.setFillColor(todayAccent.withAlphaComponent(0.23).cgColor)
                let emphasis = min(columnWidth, range == .week ? 13 : 36)
                canvas.fill(CGRect(x:origin+(columnWidth-emphasis)/2,y:dayTitle-2,width:emphasis,height:10))
            }
            label(name, x: origin + columnWidth/2, y: dayTitle, size: range == .week ? 7.3 : 8)
            canvas.setFillColor(ink.withAlphaComponent(current ? 0.10 : 0.065).cgColor)
            canvas.fill(CGRect(x: origin, y: bottom, width: columnWidth, height: chartTop-bottom))
            canvas.fill(CGRect(x: origin, y: swatchY, width: columnWidth, height: 6))
            let swatches = Array(day.allDay.prefix(max(1, Int(columnWidth / 2))))
            let swatchWidth = (columnWidth - CGFloat(max(0, swatches.count-1))) / CGFloat(max(1, swatches.count))
            for (i, color) in swatches.enumerated() {
                canvas.setFillColor(tone(color).cgColor)
                canvas.fill(CGRect(x: origin + CGFloat(i)*(swatchWidth+1), y: swatchY, width: swatchWidth, height: 6))
            }
        }
        for hour in stride(from: 0, through: 24, by: 3) {
            let location = y(Double(hour*60))
            canvas.setFillColor(ink.withAlphaComponent(hour.isMultiple(of: 6) ? 0.26 : 0.11).cgColor)
            for index in 0..<count { canvas.fill(CGRect(x:x(index),y:location,width:columnWidth,height:0.65)) }
            if hour.isMultiple(of: 6), hour < 24 {
                label(String(format:"%02d",hour), x: 7, y: location-2, size: 6.4, alpha: 0.86)
            }
        }
        for (index, day) in timeline.days.enumerated() {
            for block in day.timed {
                let step = columnWidth / CGFloat(max(1, block.lanes))
                let gap: CGFloat = block.lanes > 1 ? min(0.8, step * 0.15) : 0
                let plotX = x(index) + CGFloat(block.lane) * step + gap/2
                let top = min(chartTop, max(bottom+1, y(block.start)))
                let low = max(bottom, min(top-1, y(block.end)))
                // Opaque rectangular blocks: the complete width of that
                // event's lane, placed at its wall time for its real duration.
                canvas.setFillColor(tone(block.color).cgColor)
                canvas.fill(CGRect(x:plotX,y:low,width:step-gap,height:top-low))
            }
            if day.allDay.isEmpty && day.timed.isEmpty {
                label(model.eventFeed.complete ? (range == .week ? "·" : "FREE") : "—",
                      x: x(index)+columnWidth/2, y: (bottom+chartTop)/2+3, size: 8, alpha: 0.66)
            }
        }
        let notes = [!model.eventFeed.complete ? "PARTIAL" : nil, stale ? "STALE" : nil].compactMap { $0 }
        if !notes.isEmpty { label(notes.joined(separator: " · "), x: 63, y: 0, size: 5.8) }
    }
}
