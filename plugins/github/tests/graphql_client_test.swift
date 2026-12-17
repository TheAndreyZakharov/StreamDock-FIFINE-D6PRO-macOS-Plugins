import Foundation

final class MockProtocol: URLProtocol {
    static var calendarCalls = 0
    static var code = 200
    static var missingCommit = false
    static var commitCalls = 0
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}
    override func startLoading() {
        precondition(request.value(forHTTPHeaderField: "Authorization") == "Bearer test-token")
        var body = request.httpBody ?? Data()
        if body.isEmpty, let stream = request.httpBodyStream {
            stream.open()
            defer { stream.close() }
            var buffer = [UInt8](repeating: 0, count: 4096)
            while stream.hasBytesAvailable {
                let count = stream.read(&buffer, maxLength: buffer.count)
                if count <= 0 { break }
                body.append(contentsOf: buffer.prefix(count))
            }
        }
        let payload = try! JSONSerialization.jsonObject(with: body) as! [String: Any]
        let query = payload["query"] as! String
        let year = GitWindow.calendar.component(.year, from: Date())
        let object: [String: Any]
        if query.contains("createdAt") {
            object = ["data": ["viewer": ["login": "TestUser", "createdAt": "\(year - 1)-04-01T00:00:00Z"]]]
        } else if query.contains("totalCommitContributions") {
            Self.commitCalls += 1
            precondition(query.components(separatedBy:"totalCommitContributions").count == 50)
            var viewer: [String:Any] = [:]
            for i in 0..<49 where !(Self.missingCommit && i == 14) {
                viewer["d\(i)"] = ["totalCommitContributions":i]
            }
            object = ["data":["viewer":viewer]]
        } else {
            Self.calendarCalls += 1
            let variables = payload["variables"] as! [String: String]
            let requested = Int(variables["from"]!.prefix(4))!
            let amount = requested == year ? 3 : 2
            object = ["data": ["viewer": ["contributionsCollection": ["contributionCalendar": [
                "totalContributions": amount,
                "weeks": [["contributionDays": [["date": "\(requested)-04-02", "contributionCount": amount]]]]
            ]]]]]
        }
        let data = try! JSONSerialization.data(withJSONObject: object)
        client?.urlProtocol(self, didReceive: HTTPURLResponse(url: request.url!, statusCode: Self.code,
            httpVersion: "HTTP/1.1", headerFields: [:])!, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: data)
        client?.urlProtocolDidFinishLoading(self)
    }
}

@main struct Test {
    static func main() {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockProtocol.self]
        let session = URLSession(configuration: config)
        let cache = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("fifine-github-test-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: cache) }
        let client = GitHubClient(token: "test-token", session: session, cacheURL: cache, scope: "first")
        let result = client.snapshot()
        precondition(result["status"] as? String == "ready")
        precondition(result["lifetimeTotal"] as? Int == 5)
        precondition((result["days"] as? [[String: Any]])?.count == 2)
        precondition(MockProtocol.calendarCalls == 2)
        let again = client.snapshot()
        precondition(again["lifetimeTotal"] as? Int == 5)
        precondition(MockProtocol.calendarCalls == 2)
        let thursday = ISO8601DateFormatter().date(from:"2026-01-01T00:15:00Z")!
        let window = GitWindow(today:thursday)
        precondition(window.dates.count == 49 && window.todayIndex == 46)
        precondition(window.dates[0] == "2025-11-16" && window.dates[46] == "2026-01-01")
        precondition(window.dates[47] == nil && window.dates[48] == nil)
        let rolling = GitWindow(today:thursday,alignSunday:false)
        precondition(rolling.dates[0] == "2025-11-14" && rolling.todayIndex == 48)
        precondition(window.total(["2026-01-01":5]) == nil)
        precondition(MockProtocol.commitCalls == 0)
        let mixed = client.snapshot(includeCommits:true)
        let commits = mixed["commitDays"] as! [String:Int]
        precondition(commits.count == 49 && commits.values.reduce(0,+) == 1176)
        precondition(mixed["lifetimeTotal"] as? Int == 5)
        MockProtocol.missingCommit = true
        let partial = client.snapshot(includeCommits:true)
        precondition(partial["commitDays"] == nil && partial["commitError"] != nil)
        precondition(partial["lifetimeTotal"] as? Int == 5)
        MockProtocol.code = 503
        let offline = client.snapshot(includeCommits:true)
        precondition(offline["status"] as? String == "offline" && offline["commitDays"] == nil)
        let second = GitHubClient(token: "test-token", session: session, cacheURL: cache, scope: "second")
        precondition(second.snapshot()["days"] == nil)
        for code in [401, 403, 429] {
            MockProtocol.code = code
            let denied = client.snapshot()
            precondition(denied["days"] == nil)
            precondition(denied["status"] as? String == (code == 429 ? "error" : "needsAuth"))
        }
        print("github GraphQL: 7×7 calendars, daily commits, cache isolation, auth, throttling and lifetime OK")
    }
}
