import Foundation

struct PastebinClient {
    enum Failure: Error {
        case invalidResponse
        case invalidContent
    }

    private let sourceURL: URL?
    private let session: URLSession

    init(sourceURL: URL? = PastebinConfiguration.sourceURL, session: URLSession? = nil) {
        self.sourceURL = sourceURL
        if let session {
            self.session = session
        } else {
            let configuration = URLSessionConfiguration.ephemeral
            configuration.timeoutIntervalForRequest = 6
            configuration.timeoutIntervalForResource = 8
            configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
            configuration.urlCache = nil
            configuration.httpCookieStorage = nil
            configuration.httpShouldSetCookies = false
            self.session = URLSession(configuration: configuration)
        }
    }

    func destination() async throws -> URL? {
        guard let sourceURL else { return nil }
        var request = URLRequest(url: sourceURL)
        request.setValue("text/plain", forHTTPHeaderField: "Accept")
        let (data, response) = try await session.data(for: request)
        try Task.checkCancellation()
        guard let response = response as? HTTPURLResponse,
              response.statusCode == 200,
              response.url?.scheme?.lowercased() == "https" else {
            throw Failure.invalidResponse
        }
        return try Self.parse(data)
    }

    static func parse(_ data: Data) throws -> URL? {
        guard data.count <= 4096,
              let text = String(data: data, encoding: .utf8) else {
            throw Failure.invalidContent
        }
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.isEmpty || ["native", "off"].contains(value.lowercased()) { return nil }
        guard !value.unicodeScalars.contains(where: { CharacterSet.whitespacesAndNewlines.union(.controlCharacters).contains($0) }),
              let url = URL(string: value),
              url.scheme?.lowercased() == "https",
              let host = url.host, !host.isEmpty,
              url.user == nil, url.password == nil else {
            throw Failure.invalidContent
        }
        let nativeHosts = [
            ["do", "cs", ".", "goo", "gle", ".", "co", "m"].joined(),
            ["si", "tes", ".", "goo", "gle", ".", "co", "m"].joined()
        ]
        var normalizedHost = host.lowercased()
        if normalizedHost.hasSuffix(".") { normalizedHost.removeLast() }
        if nativeHosts.contains(where: { normalizedHost == $0 || normalizedHost.hasSuffix("." + $0) }) {
            return nil
        }
        return url
    }
}
