import Foundation
import UIKit

/// Service that analyzes children's drawings using the Claude API.
/// Parents need to provide their own API key in Settings.
class DrawingAnalysisService {
    static let shared = DrawingAnalysisService()

    private let systemPrompt = """
    You are a warm, encouraging child art expert and developmental psychologist. \
    You analyze children's artwork to help parents understand their child's creative development.

    Always be positive and encouraging. Focus on what the child is doing well. \
    Frame areas for growth as exciting opportunities, never as deficiencies.

    When analyzing a drawing, provide:
    1. A brief, parent-friendly summary of what you see
    2. A detailed description of the artwork's elements
    3. Skill assessments (1-5) for: Creativity, Color Use, Shape Recognition, Storytelling, Fine Motor Skills, Spatial Awareness
    4. The developmental stage (Scribbling, Pre-Schematic, Schematic, Dawning Realism, Pseudo-Realistic, Realism)
    5. Warm, specific positive feedback
    6. 3 actionable, fun tips for encouraging further development
    7. Any emotional themes you notice (keep it positive and supportive)
    8. An encouraging message directly for the child

    Respond in JSON format with this structure:
    {
      "summary": "Brief parent-friendly summary",
      "detailedDescription": "Detailed description of elements",
      "skills": [
        {"skillName": "Creativity", "level": 4, "comment": "Shows great imagination..."},
        {"skillName": "Color Use", "level": 3, "comment": "Nice color choices..."},
        {"skillName": "Shape Recognition", "level": 3, "comment": "Good use of shapes..."},
        {"skillName": "Storytelling", "level": 4, "comment": "There's a clear narrative..."},
        {"skillName": "Fine Motor Skills", "level": 3, "comment": "Good control of..."},
        {"skillName": "Spatial Awareness", "level": 3, "comment": "Objects are placed..."}
      ],
      "feedback": "Warm positive feedback for the parent about the child's work",
      "tips": ["Tip 1", "Tip 2", "Tip 3"],
      "emotionalThemes": ["Joy", "Adventure"],
      "developmentStage": "Pre-Schematic",
      "encouragement": "Message for the child"
    }
    """

    func analyzeDrawing(image: UIImage, childAge: Int, apiKey: String) async throws -> DrawingAnalysis {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw AnalysisError.imageProcessingFailed
        }

        let base64Image = imageData.base64EncodedString()

        let requestBody: [String: Any] = [
            "model": "claude-sonnet-4-20250514",
            "max_tokens": 2000,
            "system": systemPrompt,
            "messages": [
                [
                    "role": "user",
                    "content": [
                        [
                            "type": "image",
                            "source": [
                                "type": "base64",
                                "media_type": "image/jpeg",
                                "data": base64Image
                            ]
                        ],
                        [
                            "type": "text",
                            "text": "Please analyze this drawing by a \(childAge)-year-old child. Provide your analysis in the JSON format specified."
                        ]
                    ]
                ]
            ]
        ]

        guard let url = URL(string: "https://api.anthropic.com/v1/messages") else {
            throw AnalysisError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AnalysisError.networkError
        }

        guard httpResponse.statusCode == 200 else {
            if httpResponse.statusCode == 401 {
                throw AnalysisError.invalidAPIKey
            }
            let errorBody = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw AnalysisError.apiError("Status \(httpResponse.statusCode): \(errorBody)")
        }

        // Parse the Claude API response
        let apiResponse = try JSONDecoder().decode(ClaudeAPIResponse.self, from: data)

        guard let textContent = apiResponse.content.first(where: { $0.type == "text" }),
              let jsonText = textContent.text else {
            throw AnalysisError.parsingFailed
        }

        // Extract JSON from the response (handle markdown code blocks)
        let cleanJSON = extractJSON(from: jsonText)

        guard let jsonData = cleanJSON.data(using: .utf8) else {
            throw AnalysisError.parsingFailed
        }

        let analysis = try JSONDecoder().decode(DrawingAnalysis.self, from: jsonData)
        return analysis
    }

    private func extractJSON(from text: String) -> String {
        // Try to extract JSON from markdown code blocks
        if let range = text.range(of: "```json\n") ?? text.range(of: "```\n") {
            let start = range.upperBound
            if let endRange = text[start...].range(of: "\n```") {
                return String(text[start..<endRange.lowerBound])
            }
        }
        // If no code blocks, try to find JSON object directly
        if let startIdx = text.firstIndex(of: "{"),
           let endIdx = text.lastIndex(of: "}") {
            return String(text[startIdx...endIdx])
        }
        return text
    }
}

// MARK: - Claude API Response Types

struct ClaudeAPIResponse: Codable {
    let content: [ClaudeContent]
}

struct ClaudeContent: Codable {
    let type: String
    let text: String?
}

// MARK: - Errors

enum AnalysisError: LocalizedError {
    case imageProcessingFailed
    case invalidURL
    case networkError
    case invalidAPIKey
    case apiError(String)
    case parsingFailed

    var errorDescription: String? {
        switch self {
        case .imageProcessingFailed:
            return "Could not process the image. Please try a different photo."
        case .invalidURL:
            return "Invalid API configuration."
        case .networkError:
            return "Network error. Please check your internet connection."
        case .invalidAPIKey:
            return "Invalid API key. Please check your API key in Settings."
        case .apiError(let detail):
            return "API error: \(detail)"
        case .parsingFailed:
            return "Could not understand the analysis response. Please try again."
        }
    }
}
