import Foundation

final class MockProtocol: URLProtocol {
    static var calendarCalls = 0
    static var code = 200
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
        let year = Calendar.current.component(.year, from: Date())
        let object: [String: Any]
        if query.contains("createdAt") {
            object = ["data": ["viewer": ["login": "TestUser", "createdAt": "\(year - 1)-04-01T00:00:00Z"]]]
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
        MockProtocol.code = 503
        precondition(client.snapshot()["status"] as? String == "offline")
        let second = GitHubClient(token: "test-token", session: session, cacheURL: cache, scope: "second")
        precondition(second.snapshot()["days"] == nil)
        for code in [401, 403, 429] {
            MockProtocol.code = code
            let denied = client.snapshot()
            precondition(denied["days"] == nil)
            precondition(denied["status"] as? String == (code == 429 ? "error" : "needsAuth"))
        }
        print("github GraphQL: cache isolation, auth, throttling and lifetime OK")
    }
}
