import ImageIO
import UIKit

/// Shrinks picked photos before they are stored, so a 12 MP image doesn't bloat the cookbook.
enum ImageDownsampler {
    static func jpegData(from data: Data, maxPixelSize: Int = 1600, quality: CGFloat = 0.8) -> Data? {
        let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, sourceOptions) else { return nil }
        let thumbnailOptions = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
        ] as CFDictionary
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions) else { return nil }
        return UIImage(cgImage: image).jpegData(compressionQuality: quality)
    }
}
