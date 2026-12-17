import Foundation

/// The network seam, so tests never touch the internet.
protocol HTTPFetching {
    /// Fetches at most `maxBytes`; throws `LinkReadProblem.tooLarge` past that.
    /// `accept` filters by content type before the body is downloaded.
    func fetch(_ request: URLRequest, maxBytes: Int, accept: (String) -> Bool) async throws -> (Data, HTTPURLResponse)
}

/// Reads one public page, once, when the cook asks. No cookies, no login, no stored
/// credentials, short timeouts, and a size cap. Only metadata the page publishes for
/// sharing is used: schema.org Recipe JSON-LD and Open Graph tags.
struct PublicPageMetadataProvider: LinkMetadataProviding {
    var fetcher: any HTTPFetching = URLSessionFetcher()
    static let pageByteLimit = 3_000_000
    static let imageByteLimit = 8_000_000

    func metadata(for url: URL) async throws -> LinkMetadata {
        if let reason = LinkImportPolicy.reasonNotToRead(url) { throw reason }
        let secureURL = Self.upgradedToHTTPS(url)

        var request = URLRequest(url: secureURL)
        request.setValue("text/html,application/xhtml+xml", forHTTPHeaderField: "Accept")
        let (data, response) = try await fetcher.fetch(request, maxBytes: Self.pageByteLimit) { type in
            type.isEmpty || type.contains("html")
        }

        let finalURL = response.url ?? secureURL
        if Self.looksLikeLoginPage(finalURL) { throw LinkReadProblem.loginRequired }
        // A redirect onto a social platform (e.g. a link shortener) gets the same treatment.
        if let reason = LinkImportPolicy.reasonNotToRead(finalURL) { throw reason }

        let html = String(decoding: data, as: UTF8.self)
        return RecipePageParser.parse(html: html, pageURL: finalURL)
    }

    func imageData(at url: URL) async -> Data? {
        guard url.scheme?.lowercased() == "https" else { return nil }
        var request = URLRequest(url: url)
        request.setValue("image/*", forHTTPHeaderField: "Accept")
        guard let (data, _) = try? await fetcher.fetch(request, maxBytes: Self.imageByteLimit, accept: { $0.hasPrefix("image/") }) else {
            return nil
        }
        return ImageDownsampler.jpegData(from: data)
    }

    // MARK: Helpers

    /// Pages are only read over https; most http links also work over https.
    static func upgradedToHTTPS(_ url: URL) -> URL {
        guard url.scheme?.lowercased() == "http", var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return url
        }
        components.scheme = "https"
        return components.url ?? url
    }

    static func looksLikeLoginPage(_ url: URL) -> Bool {
        let path = url.path().lowercased()
        return ["/login", "/signin", "/sign-in", "/accounts/login", "/auth/"].contains { path.contains($0) }
    }
}

/// `URLSession` with an ephemeral configuration: nothing stored, nothing sent from earlier visits.
struct URLSessionFetcher: HTTPFetching {
    private static let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.httpCookieAcceptPolicy = .never
        configuration.httpShouldSetCookies = false
        configuration.urlCredentialStorage = nil
        configuration.urlCache = nil
        configuration.timeoutIntervalForRequest = 10
        configuration.timeoutIntervalForResource = 20
        configuration.waitsForConnectivity = false
        return URLSession(configuration: configuration)
    }()

    func fetch(_ request: URLRequest, maxBytes: Int, accept: (String) -> Bool) async throws -> (Data, HTTPURLResponse) {
        let bytes: URLSession.AsyncBytes
        let response: URLResponse
        do {
            (bytes, response) = try await Self.session.bytes(for: request)
        } catch let error as URLError {
            throw Self.problem(for: error)
        }
        guard let http = response as? HTTPURLResponse else { throw LinkReadProblem.notAPage }
        if let problem = Self.problem(forStatus: http.statusCode) { throw problem }

        let type = (http.value(forHTTPHeaderField: "Content-Type") ?? "").lowercased()
        guard accept(type) else { throw LinkReadProblem.notAPage }
        if http.expectedContentLength > Int64(maxBytes) { throw LinkReadProblem.tooLarge }

        var data = Data()
        data.reserveCapacity(min(Int(max(http.expectedContentLength, 0)), maxBytes))
        do {
            for try await byte in bytes {
                data.append(byte)
                if data.count > maxBytes { throw LinkReadProblem.tooLarge }
            }
        } catch let error as URLError {
            throw Self.problem(for: error)
        }
        return (data, http)
    }

    static func problem(forStatus status: Int) -> LinkReadProblem? {
        switch status {
        case 200..<300: nil
        case 401, 407: .loginRequired
        case 403, 429, 451: .blocked
        case 404, 410: .notFound
        case 500...: .serverError
        // Odd statuses (400, 405…) mean the site turned the request away, not that it isn't a page.
        default: .siteUnreachable
        }
    }

    static func problem(for error: URLError) -> Error {
        switch error.code {
        case .cancelled: CancellationError()
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed, .internationalRoamingOff: LinkReadProblem.offline
        case .timedOut: LinkReadProblem.timedOut
        case .cannotFindHost, .dnsLookupFailed, .cannotConnectToHost, .badURL, .unsupportedURL: LinkReadProblem.siteUnreachable
        case .appTransportSecurityRequiresSecureConnection, .secureConnectionFailed, .serverCertificateUntrusted,
             .serverCertificateHasBadDate, .serverCertificateNotYetValid, .serverCertificateHasUnknownRoot,
             .clientCertificateRejected, .clientCertificateRequired:
            LinkReadProblem.insecure
        case .userAuthenticationRequired: LinkReadProblem.loginRequired
        case .httpTooManyRedirects, .redirectToNonExistentLocation: LinkReadProblem.siteUnreachable
        case .dataLengthExceedsMaximum: LinkReadProblem.tooLarge
        default: LinkReadProblem.siteUnreachable
        }
    }
}
