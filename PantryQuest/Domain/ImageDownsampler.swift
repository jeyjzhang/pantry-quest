import ImageIO
import UIKit

/// Shrinks picked photos before they are stored, so a 12 MP image doesn't bloat the cookbook.
enum ImageDownsampler {
    static func jpegData(from data: Data, maxPixelSize: Int = 1600, quality: CGFloat = 0.8) -> Data? {
        guard let image = cgImage(from: data, maxPixelSize: maxPixelSize) else { return nil }
        return UIImage(cgImage: image).jpegData(compressionQuality: quality)
    }

    /// A decoded image no larger than `maxPixelSize` on its long side, upright, or nil if the data isn't an image.
    static func cgImage(from data: Data, maxPixelSize: Int) -> CGImage? {
        guard let source = imageSource(for: data) else { return nil }
        let thumbnailOptions = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
        ] as CFDictionary
        return CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions)
    }

    /// An image source only when the data really is an image, so ImageIO never logs
    /// "failed to create thumbnail" for text or truncated bytes.
    static func imageSource(for data: Data) -> CGImageSource? {
        guard !data.isEmpty else { return nil }
        let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, sourceOptions),
              CGImageSourceGetType(source) != nil,
              CGImageSourceGetCount(source) > 0
        else { return nil }
        return source
    }
}
