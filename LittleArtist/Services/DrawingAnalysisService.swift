import Foundation
import UIKit

/// Service that sends drawing images to our backend server for analysis.
/// The backend holds the API key and proxies requests to Claude.
class DrawingAnalysisService {
    static let shared = DrawingAnalysisService()

    // MARK: - Configuration

    /// Base URL of the backend server.
    /// Change this to your deployed server URL (e.g., "https://little-artist-api.railway.app")
    private let baseURL = "https://your-server-url.com"

    /// Shared secret that matches the APP_SECRET on your backend server.
    /// This prevents unauthorized apps from using your server.
    private let appSecret = "your-shared-secret-here"

    // MARK: - Analysis

    func analyzeDrawing(image: UIImage, childAge: Int) async throws -> DrawingAnalysis {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw AnalysisError.imageProcessingFailed
        }

        guard let url = URL(string: "\(baseURL)/api/analyze") else {
            throw AnalysisError.invalidURL
        }

        // Build multipart/form-data request
        let boundary = UUID().uuidString
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.setValue(appSecret, forHTTPHeaderField: "x-app-secret")
        request.timeoutInterval = 60

        var body = Data()

        // Add age field
        body.appendMultipart(boundary: boundary, name: "age", value: "\(childAge)")

        // Add image file
        body.appendMultipart(boundary: boundary, name: "image", fileName: "drawing.jpg", mimeType: "image/jpeg", data: imageData)

        // Close boundary
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AnalysisError.networkError
        }

        guard httpResponse.statusCode == 200 else {
            if httpResponse.statusCode == 429 {
                throw AnalysisError.rateLimited
            }
            let errorBody = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw AnalysisError.apiError("Status \(httpResponse.statusCode): \(errorBody)")
        }

        // Parse the backend response: { "success": true, "analysis": { ... } }
        let backendResponse = try JSONDecoder().decode(BackendAnalysisResponse.self, from: data)

        guard backendResponse.success, let analysis = backendResponse.analysis else {
            throw AnalysisError.apiError(backendResponse.error ?? "Unknown error")
        }

        return analysis
    }
}

// MARK: - Backend Response

struct BackendAnalysisResponse: Codable {
    let success: Bool
    let analysis: DrawingAnalysis?
    let error: String?
}

// MARK: - Multipart Form Data Helper

extension Data {
    mutating func appendMultipart(boundary: String, name: String, value: String) {
        append("--\(boundary)\r\n".data(using: .utf8)!)
        append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".data(using: .utf8)!)
        append("\(value)\r\n".data(using: .utf8)!)
    }

    mutating func appendMultipart(boundary: String, name: String, fileName: String, mimeType: String, data: Data) {
        append("--\(boundary)\r\n".data(using: .utf8)!)
        append("Content-Disposition: form-data; name=\"\(name)\"; filename=\"\(fileName)\"\r\n".data(using: .utf8)!)
        append("Content-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
        append(data)
        append("\r\n".data(using: .utf8)!)
    }
}

// MARK: - Errors

enum AnalysisError: LocalizedError {
    case imageProcessingFailed
    case invalidURL
    case networkError
    case rateLimited
    case apiError(String)
    case parsingFailed

    var errorDescription: String? {
        switch self {
        case .imageProcessingFailed:
            return "Could not process the image. Please try a different photo."
        case .invalidURL:
            return "Invalid server configuration."
        case .networkError:
            return "Network error. Please check your internet connection."
        case .rateLimited:
            return "You've analyzed many drawings recently. Please wait a bit and try again."
        case .apiError(let detail):
            return "Analysis error: \(detail)"
        case .parsingFailed:
            return "Could not understand the analysis response. Please try again."
        }
    }
}
