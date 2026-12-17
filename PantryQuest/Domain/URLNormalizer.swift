import Foundation

/// Produces a canonical key for a source URL so the same post shared through
/// different links (tracking parameters, `www.`, `/reel/` vs `/p/`) is
/// recognised as a duplicate.
enum URLNormalizer {
    static let trackingParameterNames: Set<String> = [
        "igsh", "igshid", "fbclid", "gclid", "mc_cid", "mc_eid", "si", "ref", "ref_src", "s",
    ]

    /// Returns nil for anything that is not an http(s) URL with a host.
    static func normalizedKey(for url: URL) -> String? {
        guard
            let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
            let scheme = components.scheme?.lowercased(),
            scheme == "http" || scheme == "https",
            var host = components.host?.lowercased(),
            !host.isEmpty
        else { return nil }

        if host.hasPrefix("www.") { host.removeFirst(4) }
        if host == "m.instagram.com" || host == "instagr.am" { host = "instagram.com" }

        var pathSegments = components.path.split(separator: "/").map(String.init)
        if host == "instagram.com" {
            pathSegments = canonicalInstagramPath(pathSegments)
        }
        let path = pathSegments.isEmpty ? "" : "/" + pathSegments.joined(separator: "/")

        let query = (components.queryItems ?? [])
            .filter { !isTrackingParameter($0.name) }
            .sorted { $0.name < $1.name }
            .map { "\($0.name)=\($0.value ?? "")" }
            .joined(separator: "&")

        return query.isEmpty ? host + path : host + path + "?" + query
    }

    /// Parses user-entered text into a web URL, adding `https://` when the scheme is missing.
    static func webURL(from text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !trimmed.contains(" ") else { return nil }
        let candidate = trimmed.contains("://") ? trimmed : "https://" + trimmed
        guard let url = URL(string: candidate), normalizedKey(for: url) != nil,
              let host = url.host, host.contains(".") else { return nil }
        return url
    }

    private static func isTrackingParameter(_ name: String) -> Bool {
        let lower = name.lowercased()
        return lower.hasPrefix("utm_") || trackingParameterNames.contains(lower)
    }

    /// `/reel/ID`, `/reels/ID`, `/tv/ID` and `/username/p/ID` all name the post `/p/ID`.
    private static func canonicalInstagramPath(_ segments: [String]) -> [String] {
        let postKinds: Set<String> = ["p", "reel", "reels", "tv"]
        if let index = segments.firstIndex(where: { postKinds.contains($0.lowercased()) }),
           index + 1 < segments.count {
            return ["p", segments[index + 1]]
        }
        return segments
    }
}
