import Foundation

/// Service that sends chat messages to our backend server for AI-powered responses.
/// The backend holds the API key and proxies requests to Claude.
class AssistantService {
    static let shared = AssistantService()

    // MARK: - Configuration

    /// Base URL of the backend server.
    /// Change this to your deployed server URL (e.g., "https://little-artist-api.railway.app")
    private let baseURL = "https://your-server-url.com"

    /// Shared secret that matches the APP_SECRET on your backend server.
    private let appSecret = "your-shared-secret-here"

    // MARK: - Chat

    func sendMessage(_ message: String, history: [AssistantMessage]) async throws -> String {
        guard let url = URL(string: "\(baseURL)/api/assistant") else {
            throw AssistantError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(appSecret, forHTTPHeaderField: "x-app-secret")
        request.timeoutInterval = 60

        // Build history payload (exclude last user message — it's sent as `message`)
        let historyPayload = history.map { msg in
            ["role": msg.role.rawValue, "content": msg.content]
        }

        let body: [String: Any] = [
            "message": message,
            "history": historyPayload,
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AssistantError.networkError
        }

        guard httpResponse.statusCode == 200 else {
            if httpResponse.statusCode == 429 {
                throw AssistantError.rateLimited
            }
            let errorBody = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw AssistantError.apiError("Status \(httpResponse.statusCode): \(errorBody)")
        }

        let decoded = try JSONDecoder().decode(BackendAssistantResponse.self, from: data)

        guard decoded.success, let reply = decoded.reply else {
            throw AssistantError.apiError(decoded.error ?? "Unknown error")
        }

        return reply
    }
}

// MARK: - Backend Response

struct BackendAssistantResponse: Codable {
    let success: Bool
    let reply: String?
    let error: String?
}

// MARK: - Errors

enum AssistantError: LocalizedError {
    case invalidURL
    case networkError
    case rateLimited
    case apiError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid server configuration."
        case .networkError:
            return "Network error. Please check your internet connection."
        case .rateLimited:
            return "You've sent many messages recently. Please wait a bit and try again."
        case .apiError(let detail):
            return "Assistant error: \(detail)"
        }
    }
}
