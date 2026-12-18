import AppKit

struct GraphBoard {
    let window: GitWindow
    let values: [String:Int]
    let mode: String
    let commits: Bool
    let status: String
    let style: KeyStyle

    // The original monochrome GitHub mark stays still; only the outer halo moves.
    static let mark: CGImage? = {
        let url = URL(fileURLWithPath:ProcessInfo.processInfo.arguments[0]).deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("images/mark-github-16.svg")
        guard let symbol = NSImage(contentsOf:url) else { return nil }
        var area = CGRect(x:0,y:0,width:64,height:64)
        return symbol.cgImage(forProposedRect:&area,context:nil,hints:nil)
    }()

    func render(_ canvas: CGContext, mark: CGImage? = GraphBoard.mark) -> KeyFace? {
        let total = window.total(values)
        let text = total.map(String.init) ?? "—"
        let warning = status == "offline" ? "OFFLINE" : (total == nil ? "PARTIAL" : "")
        let ink = style.accent ?? NSColor(srgbRed:0.32,green:0.87,blue:0.49,alpha:1)
        let expanded = !style.showTitle
        let customTitle = style.showTitle && !style.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        var live: CGRect?
        var glyph = CGAffineTransform.identity
        if mode == "logo", !style.showDecoration {
            if style.showTitle { style.label(canvas, "GITHUB", y: 108, size: 11, color: .white) }
            style.label(canvas, text, y: expanded ? 56 : 50, size: expanded ? 40 : 36, color: .white)
            style.label(canvas, commits ? "COMMITS" : "CONTRIBUTIONS", y: 29, size: 11, color: .white)
            if !warning.isEmpty {
                style.label(canvas, warning, y: 10, size: 10, color: .white)
            }
        } else if mode == "logo" {
            if let mark {
                let size: CGFloat = expanded ? 58 : customTitle ? 48 : 52
                let center: CGFloat = expanded ? 86 : customTitle ? 82 : 85
                let frame = CGRect(x: 63 - size / 2, y: center - size / 2, width: size, height: size)
                canvas.saveGState()
                canvas.clip(to:frame,mask:mark)
                canvas.setFillColor(style.foreground.cgColor)
                canvas.fill(frame)
                canvas.restoreGState()
            } else if !expanded && !customTitle {
                style.label(canvas,"GitHub",y:81,size:13,color:.white)
            }
            if customTitle {
                // Reserve space for an explicit title without changing legacy
                // logo keys, and keep the animated halo centered on the mark.
                glyph = CGAffineTransform(a: 0.78, b: 0, c: 0, d: 0.78, tx: 0, ty: -2.34)
            } else if expanded {
                glyph = CGAffineTransform(translationX: 0, y: 1)
            }
            style.label(canvas, text, y: expanded ? 28 : 22, size: expanded ? 30 : 25, color: .white)
            style.label(canvas,warning.isEmpty ? (commits ? "COMMITS" : "CONTRIBUTIONS") : warning,
                        y: expanded ? 9 : 6, size: expanded ? 10 : 9, color: .white)
        } else {
            let columns = window.weeks
            let bottomWarning = !warning.isEmpty && (expanded || customTitle)
            let bottom: CGFloat = bottomWarning ? 16 : expanded ? 2 : 5
            let height: CGFloat = expanded ? (bottomWarning ? 107 : 122)
                : customTitle ? (106 - bottom)
                : warning.isEmpty ? 116 : 98
            let width: CGFloat = expanded ? 122 : 116
            let step = min(width/CGFloat(columns),height/7).rounded(.down)
            let x = floor((126-step*CGFloat(columns))/2)
            let y = floor((height-step*7)/2)+bottom
            for (index,date) in window.dates.enumerated() {
                let origin = CGPoint(x:x+CGFloat(index/7)*step,y:y+CGFloat(6-index%7)*step)
                let cell = CGRect(origin:origin,size:CGSize(width:step,height:step)).insetBy(dx:1,dy:1)
                let path = CGPath(roundedRect:cell,cornerWidth:2,cornerHeight:2,transform:nil)
                if index == window.todayIndex { live = cell }
                guard let date, let count = values[date] else {
                    canvas.setStrokeColor(style.foreground.withAlphaComponent(date == nil ? 0.10:0.38).cgColor)
                    canvas.setLineWidth(1); canvas.addPath(path); canvas.strokePath()
                    continue
                }
                let intensity = min(1,0.26 + log2(Double(count)+1)*0.18)
                let color = count == 0 ? style.foreground.withAlphaComponent(0.16) : ink.withAlphaComponent(intensity)
                canvas.setFillColor(color.cgColor); canvas.addPath(path); canvas.fillPath()
            }
            if !warning.isEmpty {
                style.label(canvas, warning, y: bottomWarning ? 4 : 108, size: bottomWarning ? 8 : 10, color: .white)
            }
            if mode == "overlay" {
                let width = min(120,30+CGFloat(text.count)*(expanded ? 19 : 17))
                let box = CGRect(x: 63 - width / 2, y: expanded ? 42 : 44, width: width, height: expanded ? 40 : 36)
                canvas.setFillColor(style.background.withAlphaComponent(0.94).cgColor)
                canvas.addPath(CGPath(roundedRect:box,cornerWidth:10,cornerHeight:10,transform:nil))
                canvas.fillPath()
                style.label(canvas, text, y: expanded ? 52 : 53,
                            size: min(expanded ? 29 : 25, 104 / CGFloat(max(1,text.count))), color: .white)
            }
        }
        if customTitle && (mode != "logo" || style.showDecoration) {
            style.label(canvas, "GITHUB", y: 112, size: 10, color: .white, maxWidth: 108)
        }
        if !style.showDecoration, let live {
            // Today is a chart reading, not decoration. Keep its outline,
            // but paint it once instead of animating it through KeyMotion.
            canvas.setLineWidth(1.6)
            canvas.setStrokeColor(ink.withAlphaComponent(0.55).cgColor)
            canvas.addPath(CGPath(roundedRect: live, cornerWidth: 2, cornerHeight: 2, transform: nil))
            canvas.strokePath()
        }
        guard let image = canvas.makeImage() else { return nil }
        return KeyFace(base: image, family: .github, action: mode, style: style, liveCell: live,
                       drawsGlyph: style.showDecoration, glyphTransform: glyph)
    }
}
