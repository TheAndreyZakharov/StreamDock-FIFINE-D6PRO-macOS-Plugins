import AppKit
import CoreText

/// A reset countdown measures remaining time, never remaining quota. Both
/// authored timestamps survive deadline, stale snapshots, and focus changes.
struct ResetCountdown {
    enum Layout: String { case rings, bars, concentric, semicircles }
    enum Language {
        case en, ru
        static var automatic: Self {
            Locale.preferredLanguages.contains { $0.lowercased().split(separator:"-").first == "ru" } ? .ru : .en
        }
        static func setting(_ raw: Any?, fallback: Self = .automatic) -> Self {
            switch raw as? String {
            case "en": return .en
            case "ru": return .ru
            default: return fallback
            }
        }
    }
    enum State { case ready, partial, unavailable, stale }

    struct Row {
        let period: String
        let remaining: String
        let reset: String?
        let fraction: CGFloat?
    }

    let rows: [Row]
    let state: State
    let language: Language
    let updatedAt: Date?

    init(snapshot: ResetCountdownSnapshot?, now: Date, language: Language = .automatic,
         timeZone: TimeZone = .autoupdatingCurrent, failedRead: Bool = false) {
        self.language = language
        updatedAt = snapshot?.updatedAt
        let ru = language == .ru
        let dates = [snapshot?.short,snapshot?.long]
        if let updatedAt, failedRead || now.timeIntervalSince(updatedAt) > 300 { state = .stale }
        else if dates.allSatisfy({ $0 == nil }) { state = .unavailable }
        else if dates.contains(where: { $0 == nil }) { state = .partial }
        else { state = .ready }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier:"en_US_POSIX")
        formatter.calendar = Calendar(identifier:.gregorian)
        formatter.timeZone = timeZone
        formatter.dateFormat = "dd.MM HH:mm"

        rows = dates.enumerated().map { index, date in
            let period = index == 0 ? (ru ? "5ч" : "5h") : (ru ? "7д" : "7d")
            guard let date else { return Row(period:period,remaining:"—",reset:nil,fraction:nil) }
            let seconds = date.timeIntervalSince(now)
            let fraction = CGFloat(min(1,max(0,seconds / (index == 0 ? 18_000 : 604_800))))
            guard seconds > 0 else {
                return Row(period:period,remaining:ru ? "ПОРА" : "DUE",reset:formatter.string(from:date),fraction:fraction)
            }
            let minutes = Int(ceil(seconds / 60))
            let days = ru ? "д" : "d", hours = ru ? "ч" : "h", mins = ru ? "м" : "m"
            let remaining: String
            if minutes >= 1440 {
                remaining = "\(minutes / 1440)\(days) \(minutes / 60 % 24)\(hours)"
            } else if minutes >= 60 {
                remaining = "\(minutes / 60)\(hours) \(minutes % 60)\(mins)"
            } else { remaining = "\(minutes)\(mins)" }
            return Row(period:period,remaining:remaining,reset:formatter.string(from:date),fraction:fraction)
        }
    }

    var inspector: [String: Any] {
        ["shortReset": rows[0].reset as Any? ?? NSNull(),
         "longReset": rows[1].reset as Any? ?? NSNull(), "stale": state == .stale]
    }

    func draw(_ canvas: CGContext, layout: Layout, style: KeyStyle, emphasizeDate: Bool) {
        let expanded = !style.showTitle
        let light = UsageMeterPalette.isLight(style.background)
        let colors: [NSColor] = light ? [
            .init(srgbRed:0.05,green:0.35,blue:0.65,alpha:1),
            .init(srgbRed:0.44,green:0.22,blue:0.68,alpha:1)
        ] : [
            .init(srgbRed:0.36,green:0.68,blue:1,alpha:1),
            .init(srgbRed:0.77,green:0.63,blue:1,alpha:1)
        ]
        let track = (light ? NSColor.black : NSColor.white).withAlphaComponent(0.18)
        let ink = Self.legibleInk(style)
        let width = max(3,min(8,style.stroke+1))
        let weight: NSFont.Weight = emphasizeDate ? .medium : .semibold

        func text(_ label: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat,
                  width: CGFloat, height: CGFloat, alignment: TextAlignment = .center,
                  weight: NSFont.Weight = .semibold, color: NSColor? = nil) {
            let make = { (points: CGFloat) in
                CTLineCreateWithAttributedString(NSAttributedString(string:label,
                    attributes:[.font:NSFont.monospacedDigitSystemFont(ofSize:points,weight:weight),
                                .foregroundColor:color ?? ink]))
            }
            let points = size * style.scale
            var line = make(points)
            var box = CTLineGetBoundsWithOptions(line,.useGlyphPathBounds)
            let fit = min(1,width/max(1,box.width),height/max(1,box.height))
            if fit < 1 {
                line = make(points*fit)
                box = CTLineGetBoundsWithOptions(line,.useGlyphPathBounds)
            }
            let offset: CGFloat
            switch alignment {
            case .left: offset = box.minX
            case .center: offset = box.midX
            case .right: offset = box.maxX
            }
            canvas.textPosition = CGPoint(x:x-offset,y:y-box.midY)
            CTLineDraw(line,canvas)
        }

        func remaining(_ index: Int, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat,
                       _ available: CGFloat, _ height: CGFloat = 13) {
            text(rows[index].remaining,x,y,size-(emphasizeDate ? 1 : 0),width:available,height:height,weight:weight)
        }
        func circle(_ index: Int, _ center: CGPoint, _ radius: CGFloat, _ stroke: CGFloat) {
            canvas.setLineWidth(stroke)
            canvas.setStrokeColor(track.cgColor)
            canvas.strokeEllipse(in:CGRect(x:center.x-radius,y:center.y-radius,width:radius*2,height:radius*2))
            guard let progress = rows[index].fraction, progress > 0 else { return }
            canvas.setStrokeColor(colors[index].cgColor)
            canvas.addArc(center:center,radius:radius,startAngle:.pi/2,
                          endAngle:.pi/2 + 2 * .pi * progress,clockwise:false)
            canvas.strokePath()
        }

        canvas.saveGState()
        defer { canvas.restoreGState() }
        canvas.setLineCap(.round)
        switch layout {
        case .rings:
            let y: CGFloat = expanded ? 77 : 72
            let radius: CGFloat = expanded ? 25 : 22
            for index in rows.indices {
                let x: CGFloat = index == 0 ? 33 : 93
                circle(index,CGPoint(x:x,y:y),radius,width)
                remaining(index,x,y,expanded ? 17 : 15,2 * radius-width-6)
            }
        case .bars:
            for index in rows.indices {
                let y = CGFloat((expanded ? 78 : 73) - index * 30)
                let rect = CGRect(x:9,y:y,width:108,height:min(8,width+2))
                func bar(_ segment: CGRect, _ color: NSColor) {
                    canvas.setFillColor(color.cgColor)
                    let corner = min(segment.width/2,segment.height/2)
                    canvas.addPath(CGPath(roundedRect:segment,cornerWidth:corner,cornerHeight:corner,transform:nil))
                    canvas.fillPath()
                }
                bar(rect,track)
                if let progress = rows[index].fraction, progress > 0 {
                    var fill = rect; fill.size.width *= progress
                    bar(fill,colors[index])
                }
                remaining(index,63,y+16,expanded ? 17 : 15,100)
            }
        case .concentric:
            // A side dial leaves a wide column for both complete countdowns.
            let y: CGFloat = expanded ? 76 : 71
            let radius: CGFloat = expanded ? 28 : 25
            for index in rows.indices {
                circle(index,CGPoint(x:36,y:y),radius-CGFloat(index)*10,width)
                remaining(index,94,y+11-CGFloat(index)*22,expanded ? 17 : 15,50)
            }
        case .semicircles:
            let y: CGFloat = expanded ? 47 : 43
            let radius: CGFloat = expanded ? 50 : 46
            let spacing: CGFloat = expanded ? 14 : 11
            let stroke = min(8,max(5,style.stroke+3))
            canvas.setLineWidth(stroke)
            func arc(_ r: CGFloat, _ progress: CGFloat, _ color: NSColor) {
                canvas.setStrokeColor(color.cgColor)
                canvas.addArc(center:CGPoint(x:63,y:y),radius:r,startAngle:.pi,
                              endAngle:.pi*(1-progress),clockwise:true)
                canvas.strokePath()
            }
            for index in rows.indices {
                let r = radius-CGFloat(index)*spacing
                arc(r,1,track)
                if let progress = rows[index].fraction, progress > 0 { arc(r,progress,colors[index]) }
            }
            // Reserve the chord at each line's TOP edge inside the inner
            // arc, even with the thickest stroke and largest text setting.
            let clearRadius = radius-spacing-stroke/2-1.5
            for index in rows.indices {
                let offset: CGFloat = index == 0 ? (expanded ? 19 : 18) : 4
                let edge = offset+5.5
                let chord = 2 * sqrt(max(1,clearRadius*clearRadius-edge*edge))
                remaining(index,63,y+offset,expanded ? 17 : 15,chord,11)
            }
        }

        // Legend is an invariant: left dot and period, one right-aligned
        // exact timestamp, and no countdown or art encroaching on either row.
        for index in rows.indices {
            let y: CGFloat = index == 0 ? 26 : 12
            canvas.setFillColor(colors[index].cgColor)
            canvas.fillEllipse(in:CGRect(x:7,y:y-2.5,width:5,height:5))
            text(rows[index].period,17,y,12,width:19,height:10.5,alignment:.left)
            text(rows[index].reset ?? "—",118,y,emphasizeDate ? 15 : 13,width:79,height:11.5,alignment:.right,
                 weight:emphasizeDate ? .bold : .semibold)
        }

        let ru = language == .ru
        switch state {
        case .ready: break
        case .partial: text(ru ? "ЧАСТИЧНО" : "PARTIAL",63,3,6.5,width:100,height:5.5,weight:.medium)
        case .unavailable: text(ru ? "НЕТ ДАННЫХ" : "NO DATA",63,3,6.5,width:100,height:5.5,weight:.medium)
        case .stale:
            let warning: NSColor = light ? .init(srgbRed:0.56,green:0.25,blue:0,alpha:1)
                                         : .init(srgbRed:1,green:0.65,blue:0.33,alpha:1)
            text(ru ? "УСТАРЕЛО" : "STALE",63,3,6.5,width:100,height:5.5,weight:.bold,color:warning)
        }
    }

    private enum TextAlignment { case left, center, right }

    private static func legibleInk(_ style: KeyStyle) -> NSColor {
        guard let bg = style.background.usingColorSpace(.sRGB), let fg = style.foreground.usingColorSpace(.sRGB)
        else { return style.foreground }
        func luminance(_ color: NSColor) -> CGFloat {
            0.213*color.redComponent + 0.715*color.greenComponent + 0.072*color.blueComponent
        }
        return abs(luminance(bg)-luminance(fg)) >= 0.32 ? fg
            : fg.blended(withFraction:0.67,of:luminance(bg)>0.5 ? .black : .white) ?? fg
    }
}
