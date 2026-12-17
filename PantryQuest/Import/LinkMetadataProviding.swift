import Foundation
import SwiftUI

/// What a public web page shares about itself. Every field is optional: a page may
/// share nothing, and nothing is filled in that the page didn't state.
struct LinkMetadata: Equatable {
    /// Where the request ended up after redirects.
    var finalURL: URL
    var title: String?
    var summary: String?
    var siteName: String?
    var imageURL: URL?
    /// Present only when the page publishes a schema.org Recipe.
    var recipe: ParsedRecipe?

    var hasRecipe: Bool { recipe?.hasRecipeContent ?? false }
}

/// Reads public metadata for a link. Implementations must not sign in, send cookies,
/// or read anything beyond the single public page (and its preview image) the cook asked for.
protocol LinkMetadataProviding {
    func metadata(for url: URL) async throws -> LinkMetadata
    /// The page's preview image, downsampled; nil on any problem.
    func imageData(at url: URL) async -> Data?
}

/// Why a link wasn't read. Every case keeps the link and offers paste or manual entry.
enum LinkReadProblem: Error, Equatable {
    /// Deliberately not read, e.g. Instagram posts.
    case socialPost(platform: String)
    case offline
    case timedOut
    case siteUnreachable
    case insecure
    case notFound
    case loginRequired
    case blocked
    case serverError
    case notAPage
    case tooLarge

    var title: String {
        switch self {
        case .socialPost(let platform): "\(platform) posts aren't read automatically"
        case .offline: "You're offline"
        case .timedOut: "The page took too long"
        case .siteUnreachable: "Couldn't reach that site"
        case .insecure: "That page isn't secure"
        case .notFound: "That page wasn't found"
        case .loginRequired: "That page needs a login"
        case .blocked: "That site didn't let us read the page"
        case .serverError: "That site is having trouble"
        case .notAPage: "That link isn't a web page"
        case .tooLarge: "That page is too big to read"
        }
    }

    var message: String {
        switch self {
        case .socialPost(let platform):
            "\(platform) doesn't allow apps to read posts, and many need a login. Your link is kept for credit and Open Original. Paste the caption to fill in the recipe."
        case .offline:
            "Your link is kept. Try again when you're connected, or paste the recipe text now."
        case .timedOut, .serverError:
            "Your link is kept. Try again in a moment, or paste the recipe text."
        case .siteUnreachable:
            "Check the link for typos. It may also have moved or been deleted."
        case .insecure:
            "Only secure (https) pages are read. Your link is kept, and you can paste the recipe text."
        case .notFound:
            "It may have been deleted or made private. Your link is kept for reference."
        case .loginRequired:
            "Private or members-only pages are never read. Paste the recipe text if you have access."
        case .blocked:
            "Some sites don't allow apps to read their pages. Paste the recipe text instead."
        case .notAPage:
            "It looks like a file or video rather than a recipe page. Paste the recipe text instead."
        case .tooLarge:
            "Paste the recipe text instead."
        }
    }

    var canRetry: Bool {
        switch self {
        case .offline, .timedOut, .serverError, .siteUnreachable: true
        default: false
        }
    }
}

/// Which links are read at all. Social posts are never fetched: their platforms
/// don't permit automated reading and many posts sit behind a login.
enum LinkImportPolicy {
    private static let socialPlatforms: [(hosts: [String], name: String)] = [
        (["instagram.com", "instagr.am"], "Instagram"),
        (["facebook.com", "fb.com", "fb.watch"], "Facebook"),
        (["tiktok.com"], "TikTok"),
        (["threads.net", "threads.com"], "Threads"),
        (["x.com", "twitter.com"], "X"),
    ]

    /// nil means the public page may be read.
    static func reasonNotToRead(_ url: URL) -> LinkReadProblem? {
        guard let host = url.host()?.lowercased() else { return .notAPage }
        for platform in socialPlatforms where platform.hosts.contains(where: { host == $0 || host.hasSuffix("." + $0) }) {
            return .socialPost(platform: platform.name)
        }
        return nil
    }
}

private struct LinkMetadataProviderKey: EnvironmentKey {
    static let defaultValue: any LinkMetadataProviding = PublicPageMetadataProvider()
}

extension EnvironmentValues {
    var linkMetadataProvider: any LinkMetadataProviding {
        get { self[LinkMetadataProviderKey.self] }
        set { self[LinkMetadataProviderKey.self] = newValue }
    }
}
