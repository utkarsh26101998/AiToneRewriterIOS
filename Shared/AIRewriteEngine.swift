import Foundation

/// AI-powered text rewriting engine using OpenAI Chat Completions API.
/// Privacy first: no messages are stored or logged.
final class AIRewriteEngine {

    static let shared = AIRewriteEngine()

    private let baseURL = "https://api.openai.com/v1/chat/completions"
    private let model = "gpt-4o-mini"
    private let session: URLSession

    /// App Group identifier for sharing data between main app and keyboard extension
    static let appGroupID = "group.com.utkarsh.aitonerewriter"
    static let apiKeyKey = "openai_api_key"

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        session = URLSession(configuration: config)
    }

    // MARK: - API Key Management

    /// Saves the API key to shared App Group UserDefaults
    static func saveAPIKey(_ key: String) {
        let defaults = UserDefaults(suiteName: appGroupID)
        defaults?.set(key, forKey: apiKeyKey)
        defaults?.synchronize()
    }

    /// Retrieves the API key from shared App Group UserDefaults
    static func getAPIKey() -> String? {
        let defaults = UserDefaults(suiteName: appGroupID)
        return defaults?.string(forKey: apiKeyKey)
    }

    /// Checks if an API key is configured
    static var isAPIKeyConfigured: Bool {
        guard let key = getAPIKey() else { return false }
        return !key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Rewrite

    /// Rewrites the given text using the specified mood/tone.
    /// - Parameters:
    ///   - text: The original text to rewrite
    ///   - mood: The target mood/tone
    /// - Returns: The rewritten text
    func rewrite(text: String, mood: Mood) async throws -> String {
        guard let apiKey = Self.getAPIKey(), !apiKey.isEmpty else {
            throw RewriteError.noAPIKey
        }

        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw RewriteError.emptyText
        }

        let requestBody = buildRequestBody(text: text, mood: mood)
        let jsonData = try JSONSerialization.data(withJSONObject: requestBody)

        var request = URLRequest(url: URL(string: baseURL)!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw RewriteError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            let body = String(data: data, encoding: .utf8) ?? "No response body"
            throw RewriteError.apiError(statusCode: httpResponse.statusCode, message: body)
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw RewriteError.parsingError
        }

        return content.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Private

    private func buildRequestBody(text: String, mood: Mood) -> [String: Any] {
        let systemPrompt = """
        \(mood.systemPrompt)

        Rules:
        - Return ONLY the rewritten message, nothing else.
        - Do NOT add quotes around the message.
        - Do NOT add any explanation or prefix.
        - Keep the same language as the original message.
        - Preserve any names, dates, or specific details mentioned.
        - Match the approximate length of the original (unless the mood is "Short & Crisp").
        """

        let messages: [[String: String]] = [
            ["role": "system", "content": systemPrompt],
            ["role": "user", "content": text]
        ]

        return [
            "model": model,
            "messages": messages,
            "max_tokens": 500,
            "temperature": 0.7
        ]
    }
}

// MARK: - Errors

enum RewriteError: LocalizedError {
    case noAPIKey
    case emptyText
    case invalidResponse
    case apiError(statusCode: Int, message: String)
    case parsingError

    var errorDescription: String? {
        switch self {
        case .noAPIKey:
            return "OpenAI API key not configured. Please set it in the app."
        case .emptyText:
            return "No text to rewrite."
        case .invalidResponse:
            return "Invalid response from server."
        case .apiError(let code, let message):
            return "API error (\(code)): \(message)"
        case .parsingError:
            return "Failed to parse AI response."
        }
    }
}
