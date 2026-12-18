import AppKit

@main
struct DecorationTests {
    static func plate(_ style: KeyStyle, value: CGFloat) -> CGImage {
        let size = 126
        let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                          space: CGColorSpaceCreateDeviceRGB(),
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        c.setFillColor(style.background.cgColor)
        c.fill(CGRect(x: 0, y: 0, width: size, height: size))
        c.setFillColor(NSColor.systemGreen.cgColor)
        c.fill(CGRect(x: 20, y: 25, width: value, height: 9))
        style.label(c, "READOUT", y: 106, size: 11, color: .white)
        return c.makeImage()!
    }

    static func main() throws {
        let a = KeyStyle()
        precondition(a.showTitle && a.showDecoration)
        for raw in ["0", "1", "null", "\"false\"", "true", "false"] {
            let settings = try JSONSerialization.jsonObject(with: Data(
                "{\"appearance\":{\"showDecoration\":\(raw),\"showTitle\":false}}".utf8)) as! [String: Any]
            let style = KeyStyle(settings)
            precondition(style.showDecoration == (raw != "false") && !style.showTitle, raw)
        }
        for title in [true, false] {
            let on = KeyStyle(["appearance": ["showTitle": title, "showDecoration": true, "motion": "experimental60"]])
            let off = KeyStyle(["appearance": ["showTitle": title, "showDecoration": false, "motion": "experimental60"]])
            let primary = plate(on, value: 57)
            let moving = KeyFace(base: primary, family: .audio, action: "selectInput", style: on)
            let bare = KeyFace(base: plate(off, value: 57), family: .audio, action: "selectInput", style: off)
            let plateOnly = KeyFace(base: primary, family: .audio, action: "selectInput", style: on, drawsGlyph: false)
            precondition(moving.motionMode == "experimental60" && moving.png(0) != moving.png(0.9))
            precondition(bare.motionMode == "off" && bare.png(0) == bare.png(0.9) && bare.png(0) == plateOnly.png(0))
            let updated = KeyFace(base: plate(off, value: 80), family: .audio, action: "selectInput", style: off)
            precondition(updated.png(0) != bare.png(0), "a primary data update must still change the LCD")
        }
        let noTitle = KeyStyle(["appearance": ["showTitle": false, "showDecoration": false]])
        let titled = KeyStyle(["appearance": ["showTitle": true, "showDecoration": false]])
        let a0 = KeyFace(base: plate(noTitle, value: 57), family: .audio, action: "selectInput", style: noTitle)
        let a1 = KeyFace(base: plate(titled, value: 57), family: .audio, action: "selectInput", style: titled)
        precondition(a0.png(0) != a1.png(0), "the title is still independently displayed")
        print("Shared decoration: strict bool/default ON, independent title, no adornment frames, primary raster updates.")
    }
}
