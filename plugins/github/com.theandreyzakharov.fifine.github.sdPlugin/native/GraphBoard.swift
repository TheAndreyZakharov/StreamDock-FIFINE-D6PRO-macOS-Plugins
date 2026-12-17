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
        var live: CGRect?
        if mode == "logo" {
            if let mark {
                canvas.saveGState()
                let frame = CGRect(x:37,y:59,width:52,height:52)
                canvas.clip(to:frame,mask:mark)
                canvas.setFillColor(style.foreground.cgColor)
                canvas.fill(frame)
                canvas.restoreGState()
            } else {
                style.label(canvas,"GitHub",y:81,size:13,color:.white)
            }
            style.label(canvas,text,y:22,size:25,color:.white)
            style.label(canvas,warning.isEmpty ? (commits ? "COMMITS" : "CONTRIBUTIONS") : warning,
                        y:6,size:9,color:.white)
        } else {
            let columns = window.weeks
            let height: CGFloat = warning.isEmpty ? 116 : 98
            let step = min(116/CGFloat(columns),height/7).rounded(.down)
            let x = floor((126-step*CGFloat(columns))/2)
            let y = floor((height-step*7)/2)+5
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
            if !warning.isEmpty { style.label(canvas,warning,y:108,size:10,color:.white) }
            if mode == "overlay" {
                let width = min(120,30+CGFloat(text.count)*17)
                let box = CGRect(x:63-width/2,y:44,width:width,height:36)
                canvas.setFillColor(style.background.withAlphaComponent(0.94).cgColor)
                canvas.addPath(CGPath(roundedRect:box,cornerWidth:10,cornerHeight:10,transform:nil))
                canvas.fillPath()
                style.label(canvas,text,y:53,size:min(25,104/CGFloat(max(1,text.count))),color:.white)
            }
        }
        guard let image = canvas.makeImage() else { return nil }
        return KeyFace(base:image,family:.github,action:mode,style:style,liveCell:live)
    }
}
