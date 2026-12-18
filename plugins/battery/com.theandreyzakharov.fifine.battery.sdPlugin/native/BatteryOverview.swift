import AppKit
import CoreText

enum BatteryOverview: String {
    case animated, rings, bars, concentric, semicircles

    static func layout(_ raw: Any?) -> Self {
        (raw as? String).flatMap(Self.init(rawValue:)) ?? .animated
    }

    func draw(_ canvas: CGContext, devices: [BatteryDevice], style: KeyStyle) {
        let rows = Array(devices.prefix(4))
        guard !rows.isEmpty else { return }
        let expanded = !style.showTitle
        // These charts and their color coding are readings, not decoration.
        // In the simpler view, give the data labels more visual weight.
        let emphasis: CGFloat = style.showDecoration ? 0 : 1
        let crowded = rows.count > 2
        let light = style.background.usingColorSpace(.sRGB).map {
            0.213 * $0.redComponent + 0.715 * $0.greenComponent + 0.072 * $0.blueComponent > 0.55
        } ?? false
        let track = (light ? NSColor.black : NSColor.white).withAlphaComponent(0.18)
        let neutral = (light ? NSColor.black : NSColor.white).withAlphaComponent(0.48)

        func tone(_ device: BatteryDevice) -> NSColor {
            guard device.connected, device.stale != true, let level = device.level else { return neutral }
            return NSColor(hue:0.34 * CGFloat(level) / 100,saturation:0.84,brightness:light ? 0.58 : 0.96,alpha:1)
        }
        func val(_ device: BatteryDevice) -> String {
            guard let level = device.level else { return "—" }
            return "\(device.connected && device.stale != true ? "" : "~")\(level)%"
        }
        func dot(_ point: CGPoint, _ color: NSColor, diameter: CGFloat = 5) {
            canvas.setFillColor(color.cgColor)
            canvas.fillEllipse(in: CGRect(x:point.x-diameter/2,y:point.y-diameter/2,width:diameter,height:diameter))
        }
        func ring(_ device: BatteryDevice, _ center: CGPoint, _ radius: CGFloat, _ width: CGFloat) {
            canvas.setLineWidth(width)
            canvas.setStrokeColor(NSColor(white:0.18,alpha:1).cgColor)
            canvas.strokeEllipse(in:CGRect(x:center.x-radius,y:center.y-radius,width:radius*2,height:radius*2))
            guard let level = device.level else { return }
            let color = tone(device)
            if level == 0 { dot(CGPoint(x:center.x,y:center.y+radius),color,diameter:width); return }
            canvas.setStrokeColor(color.cgColor)
            canvas.addArc(center:center,radius:radius,startAngle:.pi/2,
                          endAngle:.pi/2 + 2 * .pi * min(1,CGFloat(level)/100),clockwise:false)
            canvas.strokePath()
        }
        func titleAndValue(_ device: BatteryDevice, x: CGFloat = 63, y: CGFloat, size: CGFloat, maxWidth: CGFloat = 126) {
            style.label(canvas, "\(device.label(limit:9)) \(val(device))", x:x,y:y,size:size,color:.white,maxWidth:maxWidth)
        }

        canvas.saveGState()
        defer { canvas.restoreGState() }
        canvas.setLineCap(.round)
        switch self {
        case .animated: break
        case .rings:
            for (i, row) in rows.enumerated() {
                let singleInRow = rows.count == 1 || (rows.count == 3 && i == 2)
                let x: CGFloat = singleInRow ? 63 : (i % 2 == 0 ? (expanded ? 32 : 34) : (expanded ? 94 : 92))
                let top = i < 2
                let y: CGFloat = crowded ? (top ? (expanded ? 87 : 79) : (expanded ? 36 : 32))
                    : (expanded ? 83 : 72)
                let r: CGFloat = crowded ? (expanded ? 18 : 16) : (expanded ? 26 : 23)
                ring(row,CGPoint(x:x,y:y),r,style.stroke)
                style.label(canvas,val(row),x:x,y:y-(expanded && !crowded ? 6 : 5),size:crowded ? 10 : (expanded ? 16 : 13),color:.white)
                style.label(canvas,row.label(limit:9),x:x,y:crowded ? y-r-12 : (expanded ? 42 : 39),
                            size:(crowded ? 8 : (expanded ? 10 : 9)) + emphasis,color:.white)
                if !crowded && row.charging && row.connected {
                    style.label(canvas,"CHARGING",x:x,y:expanded ? 23 : 22,size:8,color:.white)
                }
            }
        case .bars:
            for (i,row) in rows.enumerated() {
                let y = crowded ? CGFloat((expanded ? 93 : 85) - i * 24)
                                : CGFloat(expanded ? 83 - i*50 : 74 - i*44)
                let x: CGFloat = expanded ? 10 : 13
                let width: CGFloat = expanded ? 106 : 100
                let height: CGFloat = expanded ? 9 : 7
                let labelY = min(99,y+(crowded ? 6 : (expanded ? 14 : 8)))
                let size: CGFloat = (expanded ? 12 : 10) + emphasis
                if crowded {
                    titleAndValue(row,y:labelY,size:size)
                } else {
                    style.label(canvas,row.label(limit:8),x:33,y:labelY,size:size,color:.white,maxWidth:42)
                    style.label(canvas,val(row),x:63,y:labelY,size:size,color:.white,maxWidth:35)
                    if row.charging && row.connected {
                        style.label(canvas,"CHARGING",x:98,y:labelY,size:7,color:.white,maxWidth:39)
                    }
                }
                canvas.setFillColor(NSColor(white:0.25,alpha:1).cgColor)
                canvas.fill(CGRect(x:x,y:y-5,width:width,height:height))
                if let level = row.level {
                    canvas.setFillColor(tone(row).cgColor)
                    canvas.fill(CGRect(x:x,y:y-5,width:max(2,width*CGFloat(level)/100),height:height))
                }
            }
        case .concentric:
            for (i,row) in rows.enumerated() {
                let center = CGPoint(x:63,y:crowded ? (expanded ? 74 : 68) : (expanded ? 67 : 61))
                let radius = CGFloat(crowded ? (expanded ? 40 : 35) - i*8 : (expanded ? 46 - i*11 : 40 - i*8))
                ring(row,center,radius,style.stroke)
                if crowded {
                    let y = CGFloat(20 - i/2 * 12)
                    style.label(canvas,row.label(limit:5),x:i % 2 == 0 ? 23 : 84,y:y,size:8,color:.white,maxWidth:28)
                    style.label(canvas,val(row),x:i % 2 == 0 ? 49 : 109,y:y,size:8+emphasis,color:.white,maxWidth:28)
                } else {
                    titleAndValue(row,y:CGFloat(expanded ? 72 - i*21 : 65 - i*18),size:(expanded ? 13 : 10)+emphasis,maxWidth:expanded ? 54 : 126)
                }
            }
        case .semicircles:
            let center = CGPoint(x:63,y:expanded ? 57 : 52)
            let stroke = min(8,max(5,style.stroke+3))
            canvas.setLineWidth(stroke)
            func arc(_ radius: CGFloat, _ fraction: CGFloat, _ color: NSColor) {
                canvas.setStrokeColor(color.cgColor)
                canvas.addArc(center:center,radius:radius,startAngle:.pi,endAngle:.pi*(1-fraction),clockwise:true)
                canvas.strokePath()
            }
            // Measure one percentage column at the actual appearance scale.
            // Reserve at least 100%, and include any actual stale marker.
            let valueSize: CGFloat = (crowded ? 10 : (expanded ? 18 : 16)) + emphasis
            let nameSize: CGFloat = crowded ? 8 : (expanded ? 10 : 9)
            let nameFont = NSFont.systemFont(ofSize:nameSize * style.scale,weight:.semibold)
            let ink = legendInk(style)
            func line(_ text: String, _ font: NSFont) -> CTLine {
                CTLineCreateWithAttributedString(NSAttributedString(string:text,
                    attributes:[.font:font,.foregroundColor:ink]))
            }
            let right: CGFloat = 118
            let left: CGFloat = 17
            let gap: CGFloat = 7
            let values = ["100%"] + rows.map(val)
            func widest(_ font: NSFont) -> CGFloat {
                values.map { text -> CGFloat in
                    let probe = line(text,font)
                    return max(CGFloat(CTLineGetTypographicBounds(probe,nil,nil,nil)),
                               CTLineGetBoundsWithOptions(probe,.useGlyphPathBounds).width)
                }.max() ?? 0
            }
            let nominalFont = NSFont.monospacedDigitSystemFont(ofSize:valueSize * style.scale,weight:.semibold)
            let nominalWidth = widest(nominalFont)
            let valueFont = nominalWidth > 50 ? NSFont.monospacedDigitSystemFont(
                ofSize:nominalFont.pointSize * 50 / nominalWidth,weight:.semibold) : nominalFont
            let nameWidth = right - widest(valueFont).rounded(.up) - gap - left
            let ellipsis = line("…",nameFont)

            for (i,row) in rows.enumerated() {
                let radius = CGFloat((expanded ? 52 : 45) - i * (crowded ? 10 : (expanded ? 14 : 12)))
                let y = CGFloat(crowded ? 37 - i * 10 : (expanded ? 34 - i*20 : 31 - i*17))
                let color = tone(row)
                arc(radius,1,track)
                if let value = row.level, value > 0 { arc(radius,CGFloat(value)/100,color) }
                dot(CGPoint(x:9.5,y:y+5.5),color,diameter:crowded ? 4 : 5)
                let name = row.name.split(whereSeparator:{ $0.isWhitespace }).joined(separator:" ")
                let charging = row.charging && row.connected && !crowded ? "⚡︎ " : ""
                let fullName = line(charging + name,nameFont)
                let visibleName = CTLineGetTypographicBounds(fullName,nil,nil,nil) <= nameWidth ? fullName
                    : CTLineCreateTruncatedLine(fullName,Double(nameWidth),.end,ellipsis)
                if let visibleName {
                    canvas.textPosition = CGPoint(x:left,y:y+2)
                    CTLineDraw(visibleName,canvas)
                }
                let value = line(val(row),valueFont)
                let bounds = CTLineGetBoundsWithOptions(value,.useGlyphPathBounds)
                canvas.textPosition = CGPoint(x:right-bounds.maxX,y:y)
                CTLineDraw(value,canvas)
            }
        }
    }

    private func legendInk(_ style: KeyStyle) -> NSColor {
        guard let bg = style.background.usingColorSpace(.sRGB), let fg = style.foreground.usingColorSpace(.sRGB)
        else { return style.foreground }
        func luminance(_ color: NSColor) -> CGFloat {
            0.2126*color.redComponent + 0.7152*color.greenComponent + 0.0722*color.blueComponent
        }
        guard abs(luminance(bg)-luminance(fg)) < 0.32 else { return fg }
        return fg.blended(withFraction:0.57,of:luminance(bg) > 0.5 ? .black : .white) ?? fg
    }
}
