import CoreGraphics
import Foundation

// Deterministic, delayed transport. Hold an SDK completion while the producer
// pushes many generations, then check precisely which packets were submitted.
@main struct PipeTests {
    static func main() {
        let cg=CGContext(data:nil,width:1,height:1,bitsPerComponent:8,bytesPerRow:0,
            space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!.makeImage()!
        var log=[String](), ack:((Bool)->Void)?, dropped=0, cancelled=0, sent=0
        func wait(_ condition:()->Bool) {
            let cutoff=ProcessInfo.processInfo.systemUptime+3
            while !condition() && ProcessInfo.processInfo.systemUptime<cutoff {
                _=RunLoop.current.run(mode:.default,before:Date(timeIntervalSinceNow:0.002))
            }
            precondition(condition(),"timed out waiting for local queue")
        }
        let pipe=WallPipe { packet, callback in
            precondition(ack==nil,"overlapping send")
            log.append(packet); ack=callback
        }
        func offer(_ group:String, _ serial:Int) {
            pipe.offer(group,prepare:{ WallPipe.Batch(image:cg,packets:(0..<3).map { "\(group)\(serial):\($0)" }) },
                       done:{ result,_,_ in
                switch result {
                case .superseded:dropped+=1
                case .cancelled:cancelled+=1
                case .sent:sent+=1
                case .failed:preconditionFailure()
                }
            })
        }
        func finish(_ expected:String) {
            wait { ack != nil }
            precondition(log.last==expected,"wrong packet order")
            let callback=ack!; ack=nil; callback(true)
        }
        offer("A",0); wait { ack != nil }
        for n in 1...60 { offer("A",n) }
        offer("B",1)
        precondition(log==["A0:0"] && dropped==59)
        for i in 0..<3 { finish("A0:\(i)") }
        for i in 0..<3 { finish("A60:\(i)") }
        wait { ack != nil }
        // Cancel an already-started B. The one SDK write in flight is not
        // retractable; the two unsent packets and pre-reset pending B must die.
        offer("B",2); pipe.invalidate("B"); offer("B",3)
        finish("B1:0")
        for i in 0..<3 { finish("B3:\(i)") }
        precondition(sent==3 && cancelled==2)
        precondition(log==["A0:0","A0:1","A0:2","A60:0","A60:1","A60:2","B1:0","B3:0","B3:1","B3:2"])
        print("wall queue: one send in flight, 59 whole-frame replacements, ordered finish, cancellation and fresh generation OK")
    }
}
