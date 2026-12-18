import AppKit
import CoreFoundation
import CoreText
import Foundation

enum DeckRuntime {
    // Isolated runs never invoke account helpers or use the user's activity database.
    static let isolated = ProcessInfo.processInfo.environment["FIFINE_ISOLATED_HOME"]
    static var home: URL {
        isolated.map { URL(fileURLWithPath: $0, isDirectory: true) } ?? FileManager.default.homeDirectoryForCurrentUser
    }
}

// At most one image in flight and one pending replacement per visible key.
// Older images cease to be useful as soon as a newer frame exists.
final class FrameQueue {
    private var sending = Set<String>()
    private var next: [String: String] = [:]

    var onFailure: (() -> Void)?
    var inFlightCount: Int { sending.count }
    func isBusy(_ context: String) -> Bool { sending.contains(context) }
    func forget(_ context: String) { next.removeValue(forKey: context) }

    func submit(_ value: String, context: String, socket: URLSessionWebSocketTask) {
        guard sending.insert(context).inserted else { next[context] = value; return }
        socket.send(.string(value)) { [weak self] error in
            DispatchQueue.main.async {
                guard let self else { return }
                self.sending.remove(context)
                if error != nil { self.next.removeValue(forKey:context); self.onFailure?(); return }
                if let replacement = self.next.removeValue(forKey: context), error == nil {
                    self.submit(replacement, context: context, socket: socket)
                }
            }
        }
    }
}

struct KeyStyle {
    let background: NSColor
    let foreground: NSColor
    let accent: NSColor?
    let secondary: NSColor?
    let scale: CGFloat
    let stroke: CGFloat
    let title: String
    let showTitle: Bool
    let showDecoration: Bool
    let motion: String

    init(_ settings: [String: Any] = [:]) {
        let style = settings["appearance"] as? [String: Any] ?? [:]
        func color(_ field: String) -> NSColor? {
            guard let hex = style[field] as? String, hex.count == 7, hex.hasPrefix("#"),
                  let rgb = UInt32(hex.dropFirst(), radix: 16) else { return nil }
            return NSColor(srgbRed: CGFloat(rgb >> 16) / 255, green: CGFloat((rgb >> 8) & 255) / 255,
                           blue: CGFloat(rgb & 255) / 255, alpha: 1)
        }
        background = color("background") ?? .black
        motion = style["motion"] as? String ?? "auto"
        foreground = color("foreground") ?? .white
        accent = color("accent")
        secondary = color("secondary") ?? accent?.blended(withFraction:0.32,of:.white)
        scale = CGFloat(min(120, max(75, (style["size"] as? NSNumber)?.intValue ?? 100))) / 100
        stroke = CGFloat(min(8, max(2, (style["stroke"] as? NSNumber)?.intValue ?? 3)))
        title = String((style["title"] as? String ?? "").prefix(20))
        showTitle = style["showTitle"] as? Bool ?? true
        // Match the inspector and JS renderer: only an explicit boolean false
        // hides decoration. Do not bridge a legacy numeric field to Bool.
        if let flag = style["showDecoration"] as? NSNumber, CFGetTypeID(flag) == CFBooleanGetTypeID() {
            showDecoration = flag.boolValue
        } else {
            showDecoration = true
        }
    }

    func label(_ canvas: CGContext, _ raw: String, x: CGFloat = 63, y: CGFloat,
               size: CGFloat, color: NSColor, minimum: CGFloat = 7, maxWidth: CGFloat = 126) {
        let heading = y >= 100 && !["OFFLINE", "PARTIAL", "STALE"].contains(raw)
        if heading && !showTitle { return }
        let text = (heading && !title.isEmpty ? title : raw).replacingOccurrences(of: "\n", with: " ")
        // Reserve the accent for the animated symbol and the plot. A dark
        // or saturated LED color must never reduce the contrast of the data.
        let warning = ["LOW BATTERY","HID ERROR","STALE","PARTIAL","OFFLINE"].contains(raw)
        var ink = warning && (color == .systemRed || color == .systemOrange) ? color : foreground
        if let bg = background.usingColorSpace(.sRGB), let fg = ink.usingColorSpace(.sRGB) {
            let luminance = { (c: NSColor) in c.redComponent * 0.2126 + c.greenComponent * 0.7152 + c.blueComponent * 0.0722 }
            if abs(luminance(bg) - luminance(fg)) < 0.32 {
                ink = fg.blended(withFraction: 0.57, of: luminance(bg) > 0.5 ? .black : .white) ?? ink
            }
        }
        func make(_ pointSize: CGFloat) -> CTLine {
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.monospacedDigitSystemFont(ofSize: pointSize, weight: .semibold),
                .foregroundColor: ink
            ]
            return CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attrs))
        }
        let available = min(maxWidth, min(x, 126 - x) * 2 - (x == 63 ? 10 : 17))
        let font = size * scale
        var line = make(font)
        var width = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
        if width > available {
            line = make(max(minimum, font * (available - 1) / width))
            let ellipsis = CTLineCreateWithAttributedString(NSAttributedString(string: "…",
                attributes: [.font: NSFont.systemFont(ofSize: minimum), .foregroundColor: ink]))
            line = CTLineCreateTruncatedLine(line, Double(available), .end, ellipsis) ?? line
            width = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
        }
        canvas.textPosition = CGPoint(x: x - width / 2, y: y)
        CTLineDraw(line, canvas)
    }
}
