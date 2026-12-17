import Foundation

private let githubEndpoint = URL(string: "https://api.github.com/graphql")!
private let viewerQuery = "query { viewer { login createdAt } }"
private let calendarQuery = "query($from:DateTime!, $to:DateTime!) { viewer { contributionsCollection(from:$from, to:$to) { contributionCalendar { totalContributions weeks { contributionDays { date contributionCount } } } } } }"

struct ContributionDay: Codable {
    let date: String
    let count: Int
}

struct YearCache: Codable {
    let year: Int
    let total: Int
    let days: [ContributionDay]
    let updatedAt: Date
}

struct ContributionCache: Codable {
    let login: String
    let createdAt: String
    var years: [String: YearCache]
    var scope: String?
}

enum GitHubFailure: Error {
    case network, invalidResponse, authorization, rateLimited, api(String)
}

final class GitHubClient {
    private let token: String
    private let scope: String?
    static var defaultCache: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/FIFINEPluginSuite/github-contributions.json")
    }
    private let endpoint: URL
    private let session: URLSession
    private let cacheURL: URL

    init(token: String, endpoint: URL = githubEndpoint, session: URLSession = .shared, cacheURL: URL? = nil, scope: String? = nil) {
        self.scope = scope
        self.token = token
        self.endpoint = endpoint
        self.session = session
        if let cacheURL { self.cacheURL = cacheURL; return }
        self.cacheURL = Self.defaultCache
        try? FileManager.default.createDirectory(at: self.cacheURL.deletingLastPathComponent(), withIntermediateDirectories: true)
    }

    private func query(_ text: String, variables: [String: String] = [:]) throws -> [String: Any] {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.timeoutInterval = 20
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("FIFINE-GitHub-Contributions", forHTTPHeaderField: "User-Agent")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: ["query": text, "variables": variables])
        let semaphore = DispatchSemaphore(value: 0)
        var responseData: Data?
        var response: URLResponse?
        session.dataTask(with: request) { data, result, _ in
            responseData = data
            response = result
            semaphore.signal()
        }.resume()
        guard semaphore.wait(timeout: .now() + 22) == .success,
              let http = response as? HTTPURLResponse, let data = responseData else { throw GitHubFailure.network }
        if http.statusCode == 401 { throw GitHubFailure.authorization }
        if http.statusCode == 429 || (http.statusCode == 403 && http.value(forHTTPHeaderField: "X-RateLimit-Remaining") == "0") {
            throw GitHubFailure.rateLimited
        }
        if http.statusCode == 403 { throw GitHubFailure.authorization }
        if http.statusCode >= 500 { throw GitHubFailure.network }
        guard http.statusCode == 200,
              let object = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw GitHubFailure.api("HTTP error")
        }
        if let errors = object["errors"] as? [[String: Any]], !errors.isEmpty {
            if errors.contains(where: { $0["type"] as? String == "RATE_LIMITED" }) { throw GitHubFailure.rateLimited }
            throw GitHubFailure.api("GraphQL request failed")
        }
        guard let result = object["data"] as? [String: Any] else { throw GitHubFailure.invalidResponse }
        return result
    }

    private func loadCache(login: String) -> ContributionCache? {
        guard let data = try? Data(contentsOf: cacheURL),
              let cache = try? JSONDecoder().decode(ContributionCache.self, from: data),
              cache.scope == scope, cache.login == login else { return nil }
        return cache
    }

    private func save(_ cache: ContributionCache) {
        guard let data = try? JSONEncoder().encode(cache) else { return }
        try? data.write(to: cacheURL, options: .atomic)
    }

    private func fetchYear(_ year: Int) throws -> YearCache {
        let from = String(format: "%04d-01-01T00:00:00Z", year)
        let currentYear = GitWindow.calendar.component(.year, from: Date())
        let to = year == currentYear ? ISO8601DateFormatter().string(from: Date())
            : String(format: "%04d-12-31T23:59:59Z", year)
        let data = try query(calendarQuery, variables: ["from": from, "to": to])
        guard let viewer = data["viewer"] as? [String: Any],
              let collection = viewer["contributionsCollection"] as? [String: Any],
              let calendar = collection["contributionCalendar"] as? [String: Any],
              let total = calendar["totalContributions"] as? Int,
              let weeks = calendar["weeks"] as? [[String: Any]] else { throw GitHubFailure.invalidResponse }
        let days = weeks.flatMap { $0["contributionDays"] as? [[String: Any]] ?? [] }
            .compactMap { item -> ContributionDay? in
                guard let date = item["date"] as? String,
                      let count = item["contributionCount"] as? Int,
                      date.hasPrefix(String(format: "%04d-", year)) else { return nil }
                return ContributionDay(date: date, count: count)
            }
        return YearCache(year: year, total: total, days: days, updatedAt: Date())
    }

    // Separate aliases prevent repo/page limits from silently truncating a day.
    // Only request these fields while a visible graph explicitly asks for commits.
    private func commitDays() throws -> [String:Int] {
        let now = Date()
        let dates = GitWindow(today:now,alignSunday:false).dates.compactMap { $0 }
        let end = ISO8601DateFormatter().string(from:now)
        let fields = dates.enumerated().map { index, date -> String in
            let to = index == dates.count - 1 ? end : date + "T23:59:59Z"
            return "d\(index): contributionsCollection(from:\"\(date)T00:00:00Z\", to:\"\(to)\") { totalCommitContributions }"
        }.joined(separator:"\n")
        let data = try query("query { viewer { \(fields) } }")
        guard let viewer = data["viewer"] as? [String:Any] else { throw GitHubFailure.invalidResponse }
        var result: [String:Int] = [:]
        for (index,date) in dates.enumerated() {
            guard let day = viewer["d\(index)"] as? [String:Any],
                  let count = day["totalCommitContributions"] as? NSNumber,
                  CFGetTypeID(count) != CFBooleanGetTypeID(), count.doubleValue == Double(count.intValue),
                  (0...Int(Int32.max)).contains(count.intValue) else { throw GitHubFailure.invalidResponse }
            result[date] = count.intValue
        }
        return result
    }

    func snapshot(includeCommits:Bool = false) -> [String: Any] {
        do {
            let data = try query(viewerQuery)
            guard let viewer = data["viewer"] as? [String: Any],
                  let login = viewer["login"] as? String,
                  let created = viewer["createdAt"] as? String,
                  let firstYear = Int(created.prefix(4)) else { throw GitHubFailure.invalidResponse }
            let currentYear = GitWindow.calendar.component(.year, from: Date())
            guard (2007...currentYear).contains(firstYear) else { throw GitHubFailure.invalidResponse }
            var cache = loadCache(login: login) ?? ContributionCache(login: login, createdAt: created, years: [:], scope: scope)
            var statusError: String?
            for year in (firstYear...currentYear).reversed() {
                let key = String(year)
                let stale = cache.years[key].map { Date().timeIntervalSince($0.updatedAt) > (year == currentYear ? 600 : 2_592_000) } ?? true
                if stale {
                    do { cache.years[key] = try fetchYear(year); save(cache) }
                    catch GitHubFailure.authorization { throw GitHubFailure.authorization }
                    catch GitHubFailure.rateLimited { statusError = "GitHub rate limited"; break }
                    catch { statusError = "Some contribution years could not be loaded"; break }
                }
            }
            let complete = statusError == nil && (firstYear...currentYear).allSatisfy { cache.years[String($0)] != nil }
            let days = cache.years.values.flatMap(\.days).sorted { $0.date < $1.date }
            var snapshot: [String:Any] = [
                "status": complete ? "ready" : "partial",
                "login": login,
                "complete": complete,
                "lifetimeTotal": complete ? cache.years.values.reduce(0) { $0 + $1.total } as Any : NSNull(),
                "days": days.map { ["date": $0.date, "count": $0.count] },
                "updatedAt": cache.years[String(currentYear)].map { ISO8601DateFormatter().string(from: $0.updatedAt) } ?? "",
                "error": statusError ?? ""
            ]
            if includeCommits {
                do {
                    if statusError == "GitHub rate limited" { throw GitHubFailure.rateLimited }
                    snapshot["commitDays"] = try commitDays()
                } catch GitHubFailure.authorization { throw GitHubFailure.authorization }
                catch GitHubFailure.rateLimited { snapshot["commitError"] = "Commit count rate limited" }
                catch { snapshot["commitError"] = "Daily commit counts unavailable" }
            }
            return snapshot
        } catch GitHubFailure.authorization {
            return ["status": "needsAuth", "error": "GitHub rejected access. Reconnect in settings."]
        } catch GitHubFailure.rateLimited {
            return ["status": "error", "error": "GitHub rate limited; retry later"]
        } catch GitHubFailure.network {
            if let scope, let data = try? Data(contentsOf: cacheURL),
               let cache = try? JSONDecoder().decode(ContributionCache.self, from: data), cache.scope == scope {
                let days = cache.years.values.flatMap(\.days).sorted { $0.date < $1.date }
                return ["status": "offline", "login": cache.login, "complete": false,
                        "lifetimeTotal": NSNull(), "days": days.map { ["date": $0.date, "count": $0.count] },
                        "error": "GitHub unavailable; showing cached days"]
            }
            return ["status": "error", "error": "GitHub unavailable"]
        } catch { return ["status": "error", "error": "Invalid GitHub response"]
        }
    }
}
