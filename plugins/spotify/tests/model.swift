import AppKit

@main struct NowPlayingTests {
    @MainActor static func main() async throws {
        let reply = SpotifyReply()!
        let fields = ["state":"playing","id":"test","title":"Track 🎶\nwith a newline"]
        SpotifyReply.send(fields,to:reply.url.path)
        let response = reply.receive(timeout:1)!
        let decoded = try JSONDecoder().decode([String:String].self,from:response)
        precondition(decoded == fields)
        precondition(reply.receive(timeout:0.005) == nil)
        func unexpected() -> [String:String] { preconditionFailure("Invalid FIFO must not request a snapshot") }
        SpotifyReply.send(unexpected(),to:reply.url.appendingPathExtension("json").path)
        func parse(_ json:String) -> Playback { Playback.decode(Data(json.utf8)) }
        let a = parse(#"{"state":"playing","title":"Песня\nс очень длинным названием","artist":"Artist 🎶","id":"One","artwork":"https://i.scdn.co/image/abc"}"#)
        precondition(a.title == "Песня с очень длинным названием" && a.artwork != nil)
        for state in ["stopped","closed","denied","changed","unavailable"] {
            let item = parse("{\"state\":\"\(state)\",\"id\":\"hidden\",\"title\":\"old\"}")
            precondition(item.title.isEmpty && item.artwork == nil && !item.hasTrack)
        }
        for url in ["file:///tmp/example","http://i.scdn.co/a","https://i.scdn.co.invalid/a",
                    "https://i.scdn.co@localhost/","https://i.scdn.co:1234/a"] {
            precondition(Artwork.allowed(url) == nil)
        }
        let ctx = CGContext(data:nil,width:36,height:36,bitsPerComponent:8,bytesPerRow:0,
                            space:CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.setFillColor(NSColor.red.cgColor)
        ctx.fill(CGRect(x:0,y:0,width:36,height:36))
        let image = ctx.makeImage()!
        let data = NSBitmapImageRep(cgImage:image).representation(using:.png,properties:[:])!
        precondition(Artwork.thumbnail(data)?.width == 36)
        precondition(Artwork.thumbnail(Data([1,2,3])) == nil)
        let b = Playback(state:"paused",id:"Next",title:"Next song",artist:"Singer")
        var images = Set<Data>()
        for layout in TrackKey.modes {
            let key = TrackKey(settings:["layout":layout,"enabled":true])
            precondition(key.wantsArtwork(a) == (layout != "text"))
            let plain = TrackKey(settings:["layout":layout,"enabled":true,
                                           "appearance":["showDecoration":false,"motion":"experimental60"]])
            precondition(!plain.wantsArtwork(a))
            let words = plain.render(a,cover:image)!
            precondition(words.motionMode == "off")
            precondition(words.png(0) == words.png(0.9) && words.png(0) == plain.render(a,cover:nil)?.png(0))
            let face = key.render(a,cover:image)!
            precondition(face.png(0) != face.png(0.9))
            images.insert(face.png(0)!)
            let noBars = TrackKey(settings:["layout":layout,"enabled":true,"animateEqualizer":false]).render(a,cover:image)!
            precondition(!noBars.drawsEqualizer)
            precondition(NSBitmapImageRep(cgImage:noBars.base).tiffRepresentation ==
                         NSBitmapImageRep(cgImage:face.base).tiffRepresentation)
            precondition(noBars.png(0) != face.png(0))
            if layout == "text" {
                precondition(noBars.drawsGlyph && noBars.png(0) != noBars.png(0.9))
            } else {
                precondition(!noBars.drawsGlyph && noBars.motionMode == "off" && noBars.png(0) == noBars.png(0.9))
            }
            let fallback = key.render(a,cover:nil)!
            let pixels = NSBitmapImageRep(cgImage:face.base)
            if layout != "text" {
                precondition(face.png(0) != fallback.png(0))
                precondition(pixels.colorAt(x:63,y:60)!.redComponent > 0.9)
            } else { precondition(face.png(0) == fallback.png(0)) }
            precondition(key.render(b,cover:nil)?.png(0) != fallback.png(0))
        }
        precondition(images.count == 3)
        let disabled = TrackKey(settings:[:]).render(a,cover:image)!
        let noBarsIdle = TrackKey(settings:["animateEqualizer":false]).render(a,cover:image)!
        precondition(disabled.action == "idle" && disabled.png(0) != disabled.png(0.75))
        precondition(disabled.png(0.75) == noBarsIdle.png(0.75))
        let hidden = TrackKey(settings:["enabled":true,"hidePaused":true]).render(b,cover:image)!
        precondition(hidden.paused && hidden.action == "text")
        precondition(!TrackKey(settings:[:]).visible(a).hasTrack)
        precondition(!TrackKey(settings:["enabled":true,"hidePaused":true]).visible(b).hasTrack)

        let slot = CoverSlot()
        var callbacks = 0
        slot.update(a,wanted:true,loader:{ _ in
            try? await Task.sleep(nanoseconds:60_000_000)
            return image
        }) { callbacks += 1 }
        await Task.yield()
        slot.update(b,wanted:true) { callbacks += 1 }
        try await Task.sleep(nanoseconds:80_000_000)
        precondition(slot.image == nil && callbacks == 0)
        slot.update(a,wanted:true,loader:{ _ in image }) { callbacks += 1 }
        try await Task.sleep(nanoseconds:40_000_000)
        precondition(slot.image != nil && callbacks == 1)
        slot.update(a,wanted:false) { callbacks += 1 }
        precondition(slot.image == nil)
        print("Spotify: playback, privacy, cover validation, stale cancellation and all three key layouts passed.")
    }
}
