import Foundation
import UIKit

/// Handles saving and loading drawing images from the app's documents directory.
class ImageStorageService {
    static let shared = ImageStorageService()

    private var imagesDirectory: URL {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let imagesPath = documentsPath.appendingPathComponent("DrawingImages", isDirectory: true)
        try? FileManager.default.createDirectory(at: imagesPath, withIntermediateDirectories: true)
        return imagesPath
    }

    func saveImage(_ image: UIImage, fileName: String) throws {
        guard let data = image.jpegData(compressionQuality: 0.85) else {
            throw ImageStorageError.compressionFailed
        }
        let fileURL = imagesDirectory.appendingPathComponent(fileName)
        try data.write(to: fileURL)
    }

    func loadImage(fileName: String) -> UIImage? {
        let fileURL = imagesDirectory.appendingPathComponent(fileName)
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return UIImage(data: data)
    }

    func deleteImage(fileName: String) {
        let fileURL = imagesDirectory.appendingPathComponent(fileName)
        try? FileManager.default.removeItem(at: fileURL)
    }

    func generateFileName() -> String {
        return "\(UUID().uuidString).jpg"
    }
}

enum ImageStorageError: LocalizedError {
    case compressionFailed

    var errorDescription: String? {
        switch self {
        case .compressionFailed:
            return "Failed to compress the image."
        }
    }
}
