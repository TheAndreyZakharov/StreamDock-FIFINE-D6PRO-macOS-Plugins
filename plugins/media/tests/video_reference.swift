import AppKit
import AVFoundation
import Foundation

// Independent, uncropped decoded video frames for a pixel-for-pixel oracle.
// No CanvasGroup renderer, plugin transport, or physical LCD is involved.
@main struct VideoReference {
    static func main() throws {
        let args=CommandLine.arguments
        let generator=AVAssetImageGenerator(asset:AVURLAsset(url:URL(fileURLWithPath:args[1])))
        generator.requestedTimeToleranceBefore = .zero
        generator.requestedTimeToleranceAfter = .zero
        for i in 0..<60 {
            let time=CMTime(value:CMTimeValue(i*2+1),timescale:120)
            let image=try generator.copyCGImage(at:time,actualTime:nil)
            precondition(image.width==630 && image.height==378)
            let c=CGContext(data:nil,width:630,height:378,bitsPerComponent:8,bytesPerRow:0,
                            space:CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
            c.draw(image,in:CGRect(x:0,y:0,width:630,height:378))
            let png=NSBitmapImageRep(cgImage:c.makeImage()!).representation(using:.png,properties:[:])!
            try png.write(to:URL(fileURLWithPath:args[2]).appendingPathComponent(String(format:"ref%02d.png",i)))
        }
    }
}
