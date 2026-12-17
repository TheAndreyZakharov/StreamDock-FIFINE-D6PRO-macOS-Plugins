import CoreGraphics
import Foundation

// The SDK has no batch/vsync call. Prepare every packet before sending the
// first, then finish this sequence before starting any other wall on the
// socket. A control/membership change may retract unsent packets, never the
// single setImage already handed to the SDK.
final class WallPipe {
    struct Batch {
        let image: CGImage
        let packets: [String]
    }
    enum Result { case sent, superseded, cancelled, failed }
    typealias Done = (Result, Batch?, Double) -> Void
    private final class Job {
        let id: String
        let prepare: () -> Batch?
        let done: Done
        var valid = true
        init(_ id: String, _ prepare: @escaping () -> Batch?, _ done: @escaping Done) {
            self.id=id; self.prepare=prepare; self.done=done
        }
    }
    private let send: (String,@escaping (Bool)->Void)->Void
    private let worker = DispatchQueue(label:"fifine.media.prepare",qos:.userInitiated)
    private var active: Job?
    private var waiting: [String:Job] = [:]
    private var order: [String] = []
    private var earliest = 0.0
    private var armed = false
    private var now: Double { ProcessInfo.processInfo.systemUptime }
    private static let groups = 8, maxMessages = 900.0, maxBytes = 8.0*1024*1024

    init(send: @escaping (String,@escaping (Bool)->Void)->Void) { self.send=send }

    func offer(_ id: String, prepare: @escaping () -> Batch?, done: @escaping Done) {
        let job=Job(id,prepare,done)
        if let old=waiting[id] { old.done(.superseded,nil,0) }
        else {
            guard waiting.count < Self.groups else { done(.superseded,nil,0); return }
            order.append(id)
        }
        waiting[id]=job
        pump()
    }

    func invalidate(_ id: String) {
        if active?.id == id { active?.valid=false }
        if let old=waiting.removeValue(forKey:id) { old.done(.cancelled,nil,0) }
        order.removeAll { $0 == id }
    }

    private func pump() {
        guard active == nil, !order.isEmpty else { return }
        let delay = earliest-now
        if delay > 0 {
            if !armed {
                armed=true
                DispatchQueue.main.asyncAfter(deadline:.now()+delay) { [weak self] in
                    self?.armed=false; self?.pump()
                }
            }
            return
        }
        let id=order.removeFirst()
        guard let job=waiting.removeValue(forKey:id) else { return }
        active=job
        worker.async {
            let batch=autoreleasepool { job.prepare() }
            DispatchQueue.main.async {
                guard job.valid else { self.finish(job,.cancelled,nil,0); return }
                guard let batch, batch.packets.count <= 15 else { self.finish(job,.failed,nil,0); return }
                let start=self.now
                let bytes=batch.packets.reduce(0) { $0+$1.utf8.count }
                // Reserve whole-wall bandwidth, not a per-tile pause. A slow
                // encode or send earns no catch-up credit.
                self.earliest = start + max(Double(batch.packets.count)/Self.maxMessages,
                                            Double(bytes)/Self.maxBytes)
                self.drain(job,batch,0,start)
            }
        }
    }

    private func drain(_ job: Job, _ batch: Batch, _ index: Int, _ started: Double) {
        guard job.valid else { finish(job,.cancelled,nil,0); return }
        guard index < batch.packets.count else { finish(job,.sent,batch,now-started); return }
        send(batch.packets[index]) { [weak self] ok in
            guard let self else { return }
            if ok { self.drain(job,batch,index+1,started) }
            else { self.finish(job,.failed,nil,0) }
        }
    }

    private func finish(_ job: Job, _ result: Result, _ batch: Batch?, _ span: Double) {
        active=nil
        job.done(result,batch,span)
        pump()
    }
}
