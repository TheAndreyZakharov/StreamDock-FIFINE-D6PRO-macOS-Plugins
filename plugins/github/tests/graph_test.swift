import AppKit

@main struct BoardTest {
    static func main() throws {
        let asset = URL(fileURLWithPath:CommandLine.arguments[1])
        let symbol = NSImage(contentsOf:asset)!
        var area = CGRect(x:0,y:0,width:64,height:64)
        let mark = symbol.cgImage(forProposedRect:&area,context:nil,hints:nil)!
        let window = GitWindow(alignSunday:false)
        let values = Dictionary(uniqueKeysWithValues:window.dates.compactMap { $0 }.map { ($0,2) })
        precondition(window.total(values) == 98)
        var images = Set<Data>()
        for mode in ["grid","overlay","logo"] {
            let canvas = CGContext(data:nil,width:126,height:126,bitsPerComponent:8,bytesPerRow:0,
                                    space:CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
            canvas.setFillColor(NSColor.black.cgColor)
            canvas.fill(CGRect(x:0,y:0,width:126,height:126))
            let board = GraphBoard(window:window,values:values,mode:mode,commits:false,status:"ready",style:KeyStyle())
            let face = board.render(canvas,mark:mark)!
            precondition(face.png(0) != face.png(1))
            images.insert(face.png(0)!)
            let pixels = NSBitmapImageRep(cgImage:face.base)
            if mode == "grid" {
                for x in 0...6 { for y in 0...6 {
                    precondition(pixels.colorAt(x:15+x*16,y:15+y*16)!.greenComponent > 0.2)
                }}
                precondition(pixels.colorAt(x:23,y:15)!.greenComponent < 0.05)
            }
            if mode == "logo" {
                let white = (16..<64).flatMap { y in (38..<87).map { x in pixels.colorAt(x:x,y:y)!.redComponent } }
                precondition(white.filter { $0 > 0.9 }.count > 400 && white.filter { $0 < 0.1 }.count > 400)
            }
        }
        precondition(images.count == 3)
        // In the expanded logo mode the halo still moves, while the
        // original mark and the count remain entirely inside the key.
        let expanded = KeyStyle(["appearance": ["showTitle": false]])
        func expandedLogo(mark: CGImage?) -> KeyFace {
            let canvas = CGContext(data:nil,width:126,height:126,bitsPerComponent:8,bytesPerRow:0,
                                   space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
            canvas.setFillColor(NSColor.black.cgColor)
            canvas.fill(CGRect(x:0,y:0,width:126,height:126))
            return GraphBoard(window:window,values:values,mode:"logo",commits:false,status:"ready",style:expanded)
                .render(canvas,mark:mark)!
        }
        let face = expandedLogo(mark:mark)
        let first = NSBitmapImageRep(data:face.png(0)!)!
        let second = NSBitmapImageRep(data:face.png(1)!)!
        precondition(face.png(0) != face.png(1))
        for x in 36..<90 {
            for y in 27..<55 { precondition(first.colorAt(x:x,y:y) == second.colorAt(x:x,y:y)) }
        }
        // When the packaged mark is unavailable, the logo fallback heading
        // must not bypass Show title, but the readout remains visible.
        let withoutMark = NSBitmapImageRep(cgImage:expandedLogo(mark:nil).base)
        for x in 29..<97 {
            for y in 8..<65 { precondition(withoutMark.colorAt(x:x,y:y)!.redComponent < 0.01) }
        }
        precondition((70..<100).contains { y in
            (26..<100).contains { x in withoutMark.colorAt(x:x,y:y)!.redComponent > 0.9 }
        })

        print("GitHub: 49 square cells, overlay, mark transparency and halo passed.")
    }
}
