import Foundation
import UIKit

nonisolated enum ReceiptImageProcessor {
    static let maxInputBytes = 25 * 1024 * 1024
    static let maxStoredBytes = 5 * 1024 * 1024
    static let maxPixelDimension: CGFloat = 2048

    /// Runs on the concurrent pool so decoding and compression never block the UI.
    @concurrent
    static func process(_ data: Data) async throws -> Data {
        guard data.count <= maxInputBytes, let image = UIImage(data: data) else {
            throw RepositoryError.invalidReceiptImage
        }

        let renderedImage = resizedImageIfNeeded(image)
        var quality: CGFloat = 0.8

        while quality >= 0.4 {
            if let jpegData = renderedImage.jpegData(compressionQuality: quality),
               jpegData.count <= maxStoredBytes
            {
                return jpegData
            }

            quality -= 0.1
        }

        throw RepositoryError.invalidReceiptImage
    }

    private static func resizedImageIfNeeded(_ image: UIImage) -> UIImage {
        let longestSide = max(image.size.width, image.size.height)
        guard longestSide > maxPixelDimension else {
            return image
        }

        let scale = maxPixelDimension / longestSide
        let targetSize = CGSize(
            width: image.size.width * scale,
            height: image.size.height * scale
        )
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1

        return UIGraphicsImageRenderer(size: targetSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
}
