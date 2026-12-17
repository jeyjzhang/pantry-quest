import CoreGraphics
import Foundation
import ImageIO
import UIKit

/// Turns a recipe photo into a small pixel-art cover in the app's warm palette.
/// Runs on the device with Core Graphics; no AI or network involved.
enum PixelArtRenderer {
    /// Grid sizes matched to where covers appear, so pixels look the same size everywhere.
    enum Grid: Hashable {
        case thumbnail, card, banner

        var size: (width: Int, height: Int) {
            switch self {
            case .thumbnail: (32, 32)
            case .card: (56, 40)
            case .banner: (84, 46)
            }
        }
    }

    /// A small image on `grid`, or nil if the data isn't an image. Draw it with `.interpolation(.none)`.
    static func render(_ imageData: Data, grid: Grid = .card) -> UIImage? {
        let (width, height) = grid.size
        guard let source = thumbnail(from: imageData) else { return nil }
        guard let pixels = sample(source, width: width, height: height) else { return nil }
        return image(from: quantize(pixels, width: width, height: height), width: width, height: height)
    }

    // MARK: Steps

    private static func thumbnail(from data: Data) -> CGImage? {
        let options = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 256,
        ] as CFDictionary
        guard let source = ImageDownsampler.imageSource(for: data) else { return nil }
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options)
    }

    /// Center-crops (aspect fill) and averages the image down to the cover size. RGBA bytes.
    private static func sample(_ image: CGImage, width: Int, height: Int) -> [UInt8]? {
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let drawn: Bool = bytes.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(
                data: buffer.baseAddress, width: width, height: height,
                bitsPerComponent: 8, bytesPerRow: width * 4,
                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            context.interpolationQuality = .high
            let scale = max(CGFloat(width) / CGFloat(image.width), CGFloat(height) / CGFloat(image.height))
            let size = CGSize(width: CGFloat(image.width) * scale, height: CGFloat(image.height) * scale)
            let origin = CGPoint(x: (CGFloat(width) - size.width) / 2, y: (CGFloat(height) - size.height) / 2)
            context.draw(image, in: CGRect(origin: origin, size: size))
            return true
        }
        return drawn ? bytes : nil
    }

    /// Light contrast/saturation lift, 4×4 ordered dithering, then nearest palette color.
    static func quantize(_ bytes: [UInt8], width: Int, height: Int) -> [UInt8] {
        var output = bytes
        for y in 0..<height {
            for x in 0..<width {
                let i = (y * width + x) * 4
                var r = Double(bytes[i]) / 255, g = Double(bytes[i + 1]) / 255, b = Double(bytes[i + 2]) / 255
                let luma = 0.299 * r + 0.587 * g + 0.114 * b
                // Saturation ×1.2, contrast ×1.08 around mid-grey.
                r = (luma + (r - luma) * 1.2 - 0.5) * 1.08 + 0.5
                g = (luma + (g - luma) * 1.2 - 0.5) * 1.08 + 0.5
                b = (luma + (b - luma) * 1.2 - 0.5) * 1.08 + 0.5
                let threshold = (bayer[y % 4][x % 4] / 16 - 0.5) * 0.10
                let color = nearest(r: r + threshold, g: g + threshold, b: b + threshold)
                output[i] = color.r
                output[i + 1] = color.g
                output[i + 2] = color.b
                output[i + 3] = 255
            }
        }
        return output
    }

    private static func image(from bytes: [UInt8], width: Int, height: Int) -> UIImage? {
        let data = Data(bytes) as CFData
        guard let provider = CGDataProvider(data: data),
              let cgImage = CGImage(
                width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
                provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent
              )
        else { return nil }
        return UIImage(cgImage: cgImage)
    }

    // MARK: Palette

    struct PaletteColor: Equatable {
        let r: UInt8, g: UInt8, b: UInt8
        init(_ hex: UInt32) {
            r = UInt8((hex >> 16) & 0xFF)
            g = UInt8((hex >> 8) & 0xFF)
            b = UInt8(hex & 0xFF)
        }
    }

    /// The app's sprite colors plus a few food tones (greens, reds, creams) so photos stay recognizable.
    static let palette: [PaletteColor] = [
        0x1E1412, 0x3B2418, 0x5E3B26, 0x8B5A3C, 0xA85A1F, 0xD9792B, 0xD9A866, 0xEBD9B4,
        0xFFF6E0, 0xFFFFFF, 0xE8B84A, 0xB88A2A, 0xF2D06B, 0x6B8E4E, 0x4A6636, 0x2F4A2A,
        0xA7C47A, 0xA8434F, 0x7A2E38, 0xC8412E, 0x6E2C22, 0xE8A0A0, 0x8C8C9A, 0x5A5A66,
        0x3A3433, 0xC9C2B8, 0xA9C6D9, 0x3F5A7A,
    ].map(PaletteColor.init)

    private static let bayer: [[Double]] = [
        [0, 8, 2, 10],
        [12, 4, 14, 6],
        [3, 11, 1, 9],
        [15, 7, 13, 5],
    ]

    /// "Redmean" weighted distance: cheap and closer to how people see color than plain RGB.
    static func nearest(r: Double, g: Double, b: Double) -> PaletteColor {
        let r = min(max(r, 0), 1) * 255, g = min(max(g, 0), 1) * 255, b = min(max(b, 0), 1) * 255
        var best = palette[0]
        var bestDistance = Double.greatestFiniteMagnitude
        for color in palette {
            let pr = Double(color.r), pg = Double(color.g), pb = Double(color.b)
            let mean = (r + pr) / 2
            let dr = r - pr, dg = g - pg, db = b - pb
            let distance = (2 + mean / 256) * dr * dr + 4 * dg * dg + (2 + (255 - mean) / 256) * db * db
            if distance < bestDistance {
                bestDistance = distance
                best = color
            }
        }
        return best
    }
}

/// Keeps rendered covers so scrolling doesn't redo the work. Keyed by recipe id,
/// `Recipe.imageVersion` and grid, so a changed photo gets a new cover without the
/// photo bytes ever being hashed. Failed renders are remembered too. Thread-safe:
/// render off the main thread and read hits from anywhere.
final class PixelArtCache: @unchecked Sendable {
    static let shared = PixelArtCache()
    private let cache = CoverImageCache(countLimit: 300)

    static func key(recipeID: UUID, imageVersion: Int, grid: PixelArtRenderer.Grid) -> String {
        "\(recipeID.uuidString)-v\(imageVersion)-\(grid)"
    }

    /// A finished lookup without rendering: `.some(nil)` means the photo couldn't be rendered.
    func cached(recipeID: UUID, imageVersion: Int, grid: PixelArtRenderer.Grid = .card) -> UIImage?? {
        cache.lookup(Self.key(recipeID: recipeID, imageVersion: imageVersion, grid: grid))
    }

    /// Returns the cached cover, or renders and caches it. Call off the main thread on a miss.
    func cover(for recipeID: UUID, imageVersion: Int, imageData: Data, grid: PixelArtRenderer.Grid = .card) -> UIImage? {
        let key = Self.key(recipeID: recipeID, imageVersion: imageVersion, grid: grid)
        if let hit = cache.lookup(key) { return hit }
        let image = PixelArtRenderer.render(imageData, grid: grid)
        cache.store(image, for: key)
        return image
    }
}

/// Decoded photos for the plain-photo cover style, ready to draw (decoded off the
/// main thread with `preparingForDisplay`). Same keys and negative caching as `PixelArtCache`.
final class PhotoCoverCache: @unchecked Sendable {
    static let shared = PhotoCoverCache()
    private let cache = CoverImageCache(countLimit: 120)

    static func key(recipeID: UUID, imageVersion: Int, maxPixelSize: Int) -> String {
        "\(recipeID.uuidString)-v\(imageVersion)-\(maxPixelSize)"
    }

    func cached(recipeID: UUID, imageVersion: Int, maxPixelSize: Int) -> UIImage?? {
        cache.lookup(Self.key(recipeID: recipeID, imageVersion: imageVersion, maxPixelSize: maxPixelSize))
    }

    /// Returns the cached photo, or decodes (and downsamples to `maxPixelSize`) and caches it.
    func image(for recipeID: UUID, imageVersion: Int, imageData: Data, maxPixelSize: Int) -> UIImage? {
        let key = Self.key(recipeID: recipeID, imageVersion: imageVersion, maxPixelSize: maxPixelSize)
        if let hit = cache.lookup(key) { return hit }
        let image = ImageDownsampler.cgImage(from: imageData, maxPixelSize: maxPixelSize)
            .map { UIImage(cgImage: $0) }
            .map { $0.preparingForDisplay() ?? $0 }
        cache.store(image, for: key)
        return image
    }
}

/// An `NSCache` of images that also remembers failures.
final class CoverImageCache: @unchecked Sendable {
    private final class Entry {
        let image: UIImage?
        init(_ image: UIImage?) { self.image = image }
    }

    private let cache = NSCache<NSString, Entry>()

    init(countLimit: Int) { cache.countLimit = countLimit }

    /// nil on a miss; `.some(nil)` for a remembered failure.
    func lookup(_ key: String) -> UIImage?? {
        guard let entry = cache.object(forKey: key as NSString) else { return nil }
        return .some(entry.image)
    }

    func store(_ image: UIImage?, for key: String) {
        cache.setObject(Entry(image), forKey: key as NSString)
    }

    func removeAll() { cache.removeAllObjects() }
}

/// How recipe photos are shown on covers. Stored in user defaults.
enum CoverStyle: String, CaseIterable {
    case pixelArt
    case photo

    static let storageKey = "pq.coverStyle"
}
