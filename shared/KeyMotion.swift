import AppKit
import Foundation

// Only this lightweight foreground runs on the animation clock. The data plane
// is rasterized by each provider on its original, independent update schedule.
enum EquipmentGlyph: String {
    case headphones, speaker, display, microphone, other
    case mouse, keyboard, trackpad, controller, laptop, chargingCase = "case"
}

struct KeyFace {
    enum Family { case activity, ai, audio, battery, calendar, github, media, rgb, spotify, system }
    let base: CGImage
    let family: Family
    let action: String
    let style: KeyStyle
    var value: CGFloat?
    var compact = false
    var paused = false
    var equipment: EquipmentGlyph?
    var liveCell: CGRect?
    var ring: [NSColor]?
    var drawsGlyph = true
    var glyphTransform = CGAffineTransform.identity
    var drawsEqualizer = true

    private var displaysGlyph: Bool { drawsGlyph && style.showDecoration }
    var motionMode: String { displaysGlyph ? style.motion : "off" }

    func png(_ seconds: Double) -> Data? {
        guard let c = CGContext(data:nil, width:126, height:126, bitsPerComponent:8, bytesPerRow:0,
                                space:CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        c.draw(base, in:CGRect(x:0,y:0,width:126,height:126))
        let theta = CGFloat(seconds.truncatingRemainder(dividingBy: 4)) * .pi / 2
        if displaysGlyph { glyph(c, theta) }
        guard let image = c.makeImage() else { return nil }
        return NSBitmapImageRep(cgImage:image).representation(using:.png, properties:[:])
    }

    private func glyph(_ c: CGContext, _ t: CGFloat) {
        func color(_ rgb: Int) -> NSColor {
            NSColor(srgbRed:CGFloat(rgb >> 16)/255, green:CGFloat(rgb >> 8 & 255)/255,
                    blue:CGFloat(rgb & 255)/255, alpha:1)
        }
        let white = style.foreground
        let w = max(2.1, min(4, style.stroke))
        let pulse = (1 - cos(t)) * 0.5
        func tint(_ hex: Int) -> NSColor { style.accent ?? color(hex) }
        func highlight(_ hex: Int) -> NSColor { style.secondary ?? color(hex) }
        func p(_ x:CGFloat, _ y:CGFloat) -> CGPoint { CGPoint(x:x,y:y) }
        func dot(_ x:CGFloat, _ y:CGFloat, _ r:CGFloat, _ ink:NSColor) {
            c.setFillColor(ink.cgColor)
            c.fillEllipse(in:CGRect(x:x-r,y:y-r,width:2*r,height:2*r))
        }
        func line(_ points:[CGPoint], _ ink:NSColor, _ width:CGFloat = 3) {
            c.setLineWidth(width); c.setStrokeColor(ink.cgColor)
            c.addLines(between:points); c.strokePath()
        }
        func arc(_ x:CGFloat,_ y:CGFloat,_ r:CGFloat,_ a:CGFloat,_ b:CGFloat,_ ink:NSColor,_ width:CGFloat = 3) {
            c.setStrokeColor(ink.cgColor); c.setLineWidth(width)
            c.addArc(center:p(x,y),radius:r,startAngle:a,endAngle:b,clockwise:false)
            c.strokePath()
        }
        func rect(_ x:CGFloat,_ y:CGFloat,_ a:CGFloat,_ b:CGFloat,_ r:CGFloat,_ ink:NSColor,_ edge:CGFloat=0) {
            c.addPath(CGPath(roundedRect:CGRect(x:x,y:y,width:a,height:b),
                             cornerWidth:r,cornerHeight:r,transform:nil))
            if edge > 0 { c.setStrokeColor(ink.cgColor); c.setLineWidth(edge); c.strokePath() }
            else { c.setFillColor(ink.cgColor); c.fillPath() }
        }
        func shape(_ vertices:[CGPoint],_ ink:NSColor) {
            c.setFillColor(ink.cgColor); c.addLines(between:vertices); c.closePath(); c.fillPath()
        }
        func glint(_ x:CGFloat,_ y:CGFloat,_ r:CGFloat,_ ink:NSColor) {
            var points:[CGPoint] = []
            for i in 0..<8 {
                let angle = CGFloat(i) * .pi/4
                let size = i % 2 == 0 ? r : r * 0.38
                points.append(p(x + size*cos(angle),y + size*sin(angle)))
            }
            shape(points,ink)
        }
        c.setLineCap(.round); c.setLineJoin(.round)
        if let cell = liveCell {
            let edge = tint(0x65EE90).withAlphaComponent(0.5 + 0.5*pulse)
            rect(cell.minX,cell.minY,cell.width,cell.height,2,edge,1.6)
            return
        }
        c.translateBy(x:63,y:82)
        c.concatenate(glyphTransform)
        if compact {
            c.translateBy(x:0,y:7)
            c.scaleBy(x:0.64,y:0.64)
        }
        if family != .rgb, let glow = style.accent {
            c.setShadow(offset:.zero,blur:3+2*pulse,color:glow.withAlphaComponent(0.25).cgColor)
        }
        if let equipment, equipment != .microphone, equipment != .other {
            let a = tint(0x4CDBFF), b = highlight(0x969BFF)
            switch equipment {
            case .mouse:
                rect(-12,-17,24,34,11,white,w)
                line([p(0,15),p(0,3)],a,w)
                dot(0,5+6*pulse,2.6,b)
                line([p(-11,0),p(11,0)],a,2)
            case .keyboard:
                rect(-22,-13,44,26,4,white,w)
                for row in 0...1 {
                    for i in -2...2 {
                        let k = 0.65+0.35*cos(2*t-CGFloat(i)-CGFloat(row))
                        rect(CGFloat(i)*7-2,CGFloat(row)*6,4,3,1,a.withAlphaComponent(k))
                    }
                }
                line([p(-9,-6),p(9,-6)],b,w)
            case .trackpad:
                rect(-20,-15,40,30,5,white,w)
                for x: CGFloat in [-4,4] {
                    line([p(x,-6+7*pulse),p(x,-1+7*pulse)],a,4)
                }
            case .controller:
                rect(-21,-12,42,24,10,white,w)
                line([p(-15,0),p(-5,0)],a,w)
                line([p(-10,-5),p(-10,5)],a,w)
                dot(8,-3,2+pulse,b); dot(14,3,3-pulse,a)
            case .laptop:
                rect(-18,-9,36,24,3,white,w)
                line([p(-23,-13),p(23,-13)],a,w)
                line([p(-11+10*pulse,-3),p(-3+10*pulse,8)],b,2)
                line([p(-4+10*pulse,-3),p(0+10*pulse,2)],b,2)
            case .chargingCase:
                rect(-18,-15,36,30,9,white,w)
                line([p(-17,5),p(17,5)],a,w)
                dot(0,-4,2+pulse,b)
            case .headphones:
                arc(0,0,17,0,.pi,white,w)
                arc(0,0,13,0.62,2.52,a,2)
                for side: CGFloat in [-1,1] {
                    let x = side * 16
                    rect(x-5,-15,10,18,4,a)
                    line([p(side*11,-3),p(side*11,-12)],white,2.5)
                }
                for j in -1...1 {
                    let h = 2.5+3.5*(1+cos(2*t+CGFloat(j)*2))/2
                    let x = CGFloat(j)*4.5
                    line([p(x,-3-h),p(x,-3+h)],b,2)
                }
            case .speaker:
                shape([p(-20,-6),p(-13,-6),p(-4,-14),p(-4,14),p(-13,6),p(-20,6)],white)
                for j in 0..<3 {
                    let i = CGFloat(j)
                    let k = 0.67 + 0.33*cos(t*2-i*1.6)
                    arc(-2,0,7+i*6,-0.79,0.79,(j==2 ? b:a).withAlphaComponent(k),w)
                }
            case .display:
                rect(-21,-9,42,24,4,white,w)
                line([p(0,-10),p(0,-15)],white,w)
                line([p(-10,-15),p(10,-15)],a,w)
                for j in -2...2 {
                    let x = CGFloat(j)*6
                    let h = 1.5+2.4*(1+cos(2*t+CGFloat(j)*1.4))
                    line([p(x,3-h),p(x,3+h)],j == 0 ? b:a,2.5)
                }
            default: break
            }
            return
        }
        switch family {
        case .activity:
            let a = tint(0xFF638B), b = highlight(0xFFB365)
            if action == "goal" {
                // Keep the real progress arc on the data plate untouched.
                arc(0,-4,11,0,2 * .pi,a,w)
                dot(0,-4,4.5,b)
                let f = pulse*4
                line([p(1,-3),p(16+f,12+f)],white,2.6)
                shape([p(10+f,7+f),p(10+f,13+f),p(17+f,19+f),p(17+f,13+f),
                       p(23+f,13+f),p(17+f,7+f)],b)
            } else if action == "control" {
                arc(0,0,17,0,2 * .pi,a.withAlphaComponent(0.35),w)
                let phi = paused ? 0.2*sin(t) : t
                arc(0,0,17,phi,phi+4.2,a,w)
                if paused { shape([p(-5,-9),p(9,0),p(-5,9)],white) }
                else { for x: CGFloat in [-4,4] { line([p(x,-6),p(x,6)],white,4) } }
            } else if action == "application" {
                rect(-19,-11,34,25,4,white,w)
                dot(-13,8,1.8,a)
                dot(11,-6,12,style.background)
                arc(11,-6,10,0,2 * .pi,a,w)
                line([p(11,0),p(11,-6),p(11+6*sin(t),-6+6*cos(t))],b,2.5)
            } else {
                for j in 0..<3 {
                    let i = CGFloat(j)
                    arc(0,0,17-i*6,0,2 * .pi,white.withAlphaComponent(0.14),3)
                    arc(0,0,17-i*6,0.30+i+0.52*sin(t+i),4.70+i+0.70*sin(t+i),
                        [a,b,white][j],3.6)
                }
            }
        case .ai:
            let a = tint(0xB499FF), b = highlight(0x5DE9EC)
            if compact {
                c.translateBy(x:-73,y:36)
                c.scaleBy(x:0.57,y:0.57)
            }
            if action == "countdown" {
                for sign: CGFloat in [-1,1] {
                    line([p(-13,15*sign),p(13,15*sign)],a,3.7)
                    line([p(-10,13*sign),p(-10,9*sign),p(0,0),p(10,9*sign),p(10,13*sign)],white,2.6)
                }
                dot(0,-3-6*pulse,1.8,b)
                shape([p(-7,-12),p(0,-8+3*pulse),p(7,-12)],b)
            } else if action == "dual" {
                for j in 0..<2 {
                    let x = CGFloat(j)*21-10.5
                    let u = t + CGFloat(j) * .pi
                    arc(x,0,11.5,u,u+4.85,j == 0 ? a : b,3.6)
                    dot(x,0,2.4,white)
                }
            } else {
                glint(-3,0,16+3*pulse,a)
                glint(-3,0,8+2*pulse,white)
                glint(14,10,8-3*pulse,b)
                glint(14,-11,4+2*pulse,b)
            }
        case .audio:
            let a = tint(0x4CDBFF), b = highlight(0x969BFF)
            if action == "selectInput" || action == "lockInput" || equipment == .microphone {
                if action == "selectInput" || equipment == .microphone {
                    rect(-6,-5,12,21,6,white,w)
                    arc(0,1,13,.pi,2 * .pi,a,w)
                    line([p(0,-12),p(0,-17)],a,w)
                    line([p(-7,-17),p(7,-17)],b,w)
                } else {
                    arc(0,4,9,0,.pi,a,w)
                    rect(-13,-14,26,20,5,white)
                    line([p(0,0),p(0,-7)],style.background,3.4)
                }
                for side:CGFloat in [-1,1] {
                    for j in 0..<2 {
                        let h = 2.7+4*(0.5+0.5*cos(t*2+CGFloat(j)*2))
                        let x = side * (20+CGFloat(j)*6)
                        line([p(x,-h),p(x,h)], j == 0 ? a : b, 2.6)
                    }
                }
            } else if action == "profile" {
                for j in 0..<3 {
                    let y = CGFloat(j-1)*12
                    line([p(-19,y),p(19,y)],white,w)
                    let x = 12*cos(t+CGFloat(j)*2)
                    dot(x,y,6,style.background); dot(x,y,4.2,j==1 ? b:a)
                }
            } else {
                for j in 0..<7 {
                    let i = CGFloat(j-3)
                    let h = 3+(15-abs(i)*3)*(0.52+0.48*cos(t*2+i*1.28))
                    line([p(i*7,-h),p(i*7,h)],j==3 ? white : j%2==0 ? a:b,4)
                }
            }
        case .battery:
            let a = tint(0x6EECB5), b = highlight(0xCFFF73)
            if action == "overview" {
                for j in 0..<3 {
                    let x=CGFloat(j-1)*15
                    rect(x-5,-12,10,24,3,white,2.5)
                    line([p(x-1.5,15),p(x+1.5,15)],white,2)
                    dot(x,6*sin(t+CGFloat(j)*1.3),2.7,j==1 ? b:a)
                }
            } else {
                rect(-22,-12,42,24,5,white,w)
                line([p(25,-3),p(25,3)],a,3.2)
                if let value {
                    let width = 34 * max(0,min(1,value/100))
                    if width > 0 {
                        c.saveGState()
                        c.clip(to:CGRect(x:-18,y:-8,width:width,height:16))
                        let ink = value < 15 ? color(0xFF6473) : value < 30 ? color(0xFFBC63) : a
                        rect(-18,-8,34,16,2,ink)
                        let x = -29+56*pulse
                        shape([p(x,-8),p(x+6,-8),p(x+14,8),p(x+8,8)],white.withAlphaComponent(0.46))
                        c.restoreGState()
                    }
                    dot(25,0,2+0.9*pulse,b)
                } else {
                    for i:CGFloat in [-1,0,1] { dot(i*8,0,2.2,a.withAlphaComponent(0.6+0.4*cos(t*2-i))) }
                }
            }
        case .calendar:
            let a = tint(0xFF786E), b = highlight(0xFFC08D)
            if action == "next" {
                arc(0,0,16,0,2 * .pi,white,w)
                line([p(-6,5),p(0,0),p(10*sin(t),10*cos(t))],a,w)
                dot(0,0,2.3,b)
            } else if action == "reminders" {
                for i:CGFloat in [-1,0,1] {
                    let y = i*12
                    line([p(-4,y),p(16,y)],white,2.7)
                    let k = 0.55+0.45*cos(t+i)
                    line([p(-19,y),p(-15,y-4),p(-9,y+3)],a.withAlphaComponent(k),2.8)
                }
            } else {
                rect(-17,-15,34,28,4,white,w)
                rect(-17,5,34,9,3,a)
                for x: CGFloat in [-9,9] { line([p(x,10),p(x,17)],white,3.5) }
                if action == "tomorrow" {
                    let x = 5*pulse-3
                    line([p(-8+x,-5),p(7+x,-5)],b,2.8)
                    line([p(2+x,0),p(7+x,-5),p(2+x,-10)],b,2.8)
                } else {
                    let k = 0.75+0.25*cos(t)
                    line([p(-7*k,-4),p(-2*k,-8),p(7*k,0)],b,3)
                }
            }
        case .github:
            let a=tint(0x65EE90), b=highlight(0xB4F484)
            if action == "logo" {
                arc(0,3,33,0,2 * .pi,a.withAlphaComponent(0.22),2)
                for offset: CGFloat in [0,.pi] {
                    arc(0,3,33,t+offset,t+offset+1.25,a,2.5)
                    dot(33*cos(t+offset),3+33*sin(t+offset),2.3,b)
                }
            } else if action == "streak" {
                c.move(to:p(0,17+3*sin(t)))
                c.addCurve(to:p(-12,-2),control1:p(2,10),control2:p(-14,4))
                c.addCurve(to:p(12,-3),control1:p(-15,-21),control2:p(14,-20))
                c.addCurve(to:p(0,17+3*sin(t)),control1:p(15,8),control2:p(5,13))
                c.setFillColor(a.cgColor); c.fillPath()
                dot(0,-8,5+pulse,b)
            } else {
                line([p(-10,-12),p(-10,12)],a,w)
                line([p(-10,-5),p(11,5),p(11,12)],a,w)
                dot(-10+21*pulse,-5+10*pulse,2.7,b)
                for pt in [p(-10,-12),p(-10,12),p(11,12)] {
                    dot(pt.x,pt.y,5,white);dot(pt.x,pt.y,2.3,style.background)
                }
            }
        case .media:
            for i in 0..<15 {
                let x = CGFloat(i%5-2)*11, y = CGFloat(1-i/5)*11
                let brightness = 0.44 + 0.30 * cos(t+CGFloat(i)*0.59)
                let ink = CGFloat(i)==value ? white : tint(0xFF81BA).withAlphaComponent(brightness)
                rect(x-4,y-4,8,8,2,ink)
            }
        case .rgb:
            c.translateBy(x:0,y:-19)
            // Protect the label plate and leave dark LEDs dark. The neutral
            // standby orbit is inside, rather than on, an unlit LED ring.
            if ring?.allSatisfy({ $0.alphaComponent == 0 }) == true {
                arc(0,0,31,t,t+1.2,white.withAlphaComponent(0.36),1.5)
                return
            }
            c.clip(to:CGRect(x:-50,y:-43,width:100,height:86))
            // The ring is a cue on the LCD. It never creates a hardware write.
            for j in 0..<23 {
                let phi = CGFloat(j)*2 * .pi/23
                let fade = pow(max(0,cos(t+phi)),6)
                let point = p(39*sin(phi),39*cos(phi))
                let led = ring.flatMap { $0.indices.contains(j) ? $0[j] : nil } ?? tint(0x78C9FF)
                if led.alphaComponent == 0 { continue }
                dot(point.x,point.y,6+2*fade,led.withAlphaComponent(0.35*fade))
                dot(point.x,point.y,3.5,led.withAlphaComponent(0.8*fade))
            }
        case .spotify:
            let a = tint(0x33E482), b = highlight(0xACF388)
            if action == "idle" {
                // A breathing record, not playback bars, while disconnected.
                arc(0,0,16,0,2 * .pi,a.withAlphaComponent(0.45+0.5*pulse),w)
                arc(0,0,11,0.4,1.1,white,2)
                dot(0,0,5,b)
                dot(0,0,1.8,style.background)
            } else if action == "text" {
                arc(0,0,18,0,2 * .pi,a.withAlphaComponent(0.28),w)
                arc(0,0,18,t,t+3.8,a,w)
                if paused {
                    for x: CGFloat in [-4,4] { line([p(x,-6),p(x,6)],white,4) }
                } else if drawsEqualizer {
                    for i in -1...1 {
                        let x = CGFloat(i)*6
                        let h = 3+3*(1+cos(2*t+CGFloat(i)*1.6))
                        line([p(x,-h),p(x,h)],i == 0 ? white:b,3)
                    }
                }
            } else if drawsEqualizer {
                // Flank the original cover. Never move, crop or paint over it.
                let full = action == "cover"
                let y: CGFloat = full ? -27 : -9
                for sign: CGFloat in [-1,1] {
                    let bars = full ? 1 : 3
                    for i in 0..<bars {
                        let x = sign*(full ? 56 : 40+CGFloat(i)*7)
                        let length: CGFloat = full ? 27 : 10
                        let h = 5+length*(0.5+0.5*cos(t*2+CGFloat(i)*1.35))
                        if paused {
                            line([p(x,y-6),p(x,y+6)],a.withAlphaComponent(0.7+0.3*pulse),3)
                        } else { line([p(x,y-h),p(x,y+h)],i == 1 ? b:a,3) }
                    }
                }
            }
        case .system:
            let a = tint(0x69AFFF), b = highlight(0x50E9CE)
            if action == "graph" || action == "overview" || value == nil {
                let trace = [p(-23,0),p(-13,0),p(-7,12),p(1,-11),p(8,5),p(12,0),p(23,0)]
                line(trace,a,w)
                c.saveGState()
                c.clip(to:CGRect(x:-33+58*pulse,y:-14,width:11,height:28))
                line(trace,b,w+1); c.restoreGState()
            } else {
                arc(0,-7,21,0.24,2.90,white.withAlphaComponent(0.23),w+1)
                let fraction = max(0,min(1,(value ?? 0)/100))
                let angle = 2.90 - 2.66*fraction
                arc(0,-7,21,angle,2.90,a,w+1)
                line([p(0,-7),p(14*cos(angle),-7+14*sin(angle))],white,3.2)
                dot(0,-7,4,b)
                dot(21*cos(angle),-7+21*sin(angle),2.6+1.7*pulse,b)
            }
        }
    }
}

// A single timer for a plugin, with a fixed fair budget and no catch-up bursts.
// Monotonic time, not callbacks, controls phase. Neither I/O nor data polling
// belongs to the frame loop. Only the latest visible data plane is retained.
final class KeyMotion {
    private let frames: FrameQueue
    private let socket: URLSessionWebSocketTask
    private var faces: [String: KeyFace] = [:]
    private var order: [String] = []
    private var cursor = 0
    private var clock: Timer?
    private var due: [String: Double] = [:]
    private var previous: [String:Data] = [:]
    private var presentationTime = 0.0
    private var lastTick = ProcessInfo.processInfo.systemUptime
    private var reduceMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
    private var accessibilityObserver: NSObjectProtocol?
    private var systemObservers: [NSObjectProtocol] = []

    init(_ frames: FrameQueue, _ socket: URLSessionWebSocketTask) {
        self.frames = frames
        self.socket = socket
        accessibilityObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification,
            object:nil, queue:.main) { [weak self] _ in
                guard let self else { return }
                self.reduceMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
                self.schedule()
            }
        for name in [ProcessInfo.thermalStateDidChangeNotification, .NSProcessInfoPowerStateDidChange] {
            systemObservers.append(NotificationCenter.default.addObserver(forName:name, object:nil, queue:.main) {
                [weak self] _ in self?.schedule()
            })
        }
    }

    deinit {
        clock?.invalidate()
        if let accessibilityObserver { NSWorkspace.shared.notificationCenter.removeObserver(accessibilityObserver) }
        for observer in systemObservers { NotificationCenter.default.removeObserver(observer) }
    }

    func forget(_ context: String) {
        faces.removeValue(forKey:context)
        due.removeValue(forKey:context)
        previous.removeValue(forKey:context)
        order.removeAll { $0 == context }
        frames.forget(context)
        schedule()
    }

    func show(_ face: KeyFace, on context: String) {
        let old = faces.updateValue(face,forKey:context)
        if old?.motionMode != face.motionMode {
            order.removeAll { $0 == context }
            if face.motionMode != "off" { order.append(context) }
            due.removeValue(forKey:context)
        }
        send(context, face, at:ProcessInfo.processInfo.systemUptime, force:true)
        schedule()
    }

    static func target(_ mode: String) -> Int {
        switch mode {
        case "off": return 0
        case "slow": return 2
        case "fluid": return 15
        case "adaptive30": return 30
        case "experimental60": return 60
        default: return 10
        }
    }

    private var quiet: Bool {
        ProcessInfo.processInfo.isLowPowerModeEnabled || ProcessInfo.processInfo.thermalState == .serious
    }

    private func schedule() {
        let peak = order.compactMap { faces[$0].map { Self.target($0.motionMode) } }.max() ?? 0
        let hz = quiet ? min(peak, 10) : peak
        guard hz > 0, !reduceMotion, ProcessInfo.processInfo.thermalState != .critical else {
            clock?.invalidate(); clock = nil; return
        }
        let interval = 1 / Double(hz)
        if let existing = clock, abs(existing.timeInterval - interval) < 0.0001 { return }
        clock?.invalidate()
        lastTick = ProcessInfo.processInfo.systemUptime
        clock = Timer.scheduledTimer(withTimeInterval:interval,repeats:true) { [weak self] _ in self?.tick() }
        clock?.tolerance = min(0.004, interval / 15)
    }

    private func tick() {
        guard !order.isEmpty, !reduceMotion, ProcessInfo.processInfo.thermalState != .critical,
              let interval = clock?.timeInterval else { return }
        let now = ProcessInfo.processInfo.systemUptime, constrained = quiet
        // A late tick never earns extra slots. The 60-update ceiling applies per
        // plugin process only when a 30/60 key opts in; otherwise it stays at 30.
        let budget = constrained ? 10 : (interval <= 1.0/29.0 ? 60 : 30)
        let slots = min(3, max(1, Int((Double(budget) * interval).rounded())))
        let count = min(slots, order.count)
        let speed = min(constrained ? 0.25 : 1, Double(count) / Double(order.count))
        presentationTime += max(0,min(0.2,now-lastTick))*speed
        lastTick = now
        var used = 0
        for _ in 0..<order.count {
            if used >= count || frames.inFlightCount >= 4 { break }
            let context = order[cursor % order.count]
            cursor = (cursor+1) % order.count
            guard let face = faces[context], !frames.isBusy(context) else { continue }
            let hz = min(constrained ? 2 : 60, Self.target(face.motionMode))
            guard hz > 0 else { continue }
            let period = 1 / Double(hz), next = due[context] ?? now
            guard next <= now + min(0.001,period/16) else { continue }
            due[context] = max(now + period * 0.5, next + period)
            send(context,face,at:now,force:false)
            used += 1
        }
    }

    private func send(_ context: String, _ face: KeyFace, at now: Double, force: Bool) {
        let still = face.motionMode == "off" || reduceMotion || ProcessInfo.processInfo.thermalState == .critical
        let t = still ? 0 : presentationTime * (face.motionMode == "slow" ? 0.3 : 1)
        guard let data=face.png(t), force || previous[context] != data else { return }
        previous[context]=data
        if force { due[context] = now + 1 / Double(max(1, Self.target(face.motionMode))) }
        let payload:[String:Any] = ["target":0,"image":"data:image/png;base64,"+data.base64EncodedString()]
        let message:[String:Any] = ["event":"setImage","context":context,"payload":payload]
        guard let json=try? JSONSerialization.data(withJSONObject:message),
              let body=String(data:json,encoding:.utf8) else { return }
        frames.submit(body,context:context,socket:socket)
    }
}
