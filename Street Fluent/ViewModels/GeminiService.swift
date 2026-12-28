import Foundation

/// Asks Google's Gemini for an example sentence and a difficulty level.
/// The key is read from Secrets.plist (GEMINI_API_KEY), which git ignores.
/// Without a key this simply returns nil and the app works as before.
enum GeminiService {
    private static let model = "gemini-3.5-flash-lite"

    struct Result: Decodable {
        let level: String
        let example: String
        let pronunciation: String
        let translation: String
    }

    private static var apiKey: String? {
        guard let url = Bundle.main.url(forResource: "Secrets", withExtension: "plist"),
              let values = NSDictionary(contentsOf: url),
              let key = values["GEMINI_API_KEY"] as? String, !key.isEmpty else { return nil }
        return key
    }

    static func describe(_ word: String, language: TargetLanguage) async -> Result? {
        guard let apiKey,
              let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent")
        else { return nil }

        let prompt = """
        For a learner of \(language.displayName), describe the word "\(word)".
        Reply with JSON only, with these string keys:
        "level": its CEFR difficulty (A1, A2, B1, B2, C1 or C2),
        "example": one short, everyday \(language.displayName) sentence using the word exactly,
        "pronunciation": that sentence in Latin letters (pinyin for Chinese, empty for English),
        "translation": the sentence in English.
        """
        let body: [String: Any] = [
            "contents": [["parts": [["text": prompt]]]],
            "generationConfig": ["responseMimeType": "application/json"]
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200,
              let reply = try? JSONDecoder().decode(Reply.self, from: data),
              let text = reply.candidates.first?.content.parts.first?.text
        else { return nil }

        return try? JSONDecoder().decode(Result.self, from: Data(text.utf8))
    }

    // shape of Gemini's reply
    private struct Reply: Decodable { let candidates: [Candidate] }
    private struct Candidate: Decodable { let content: Content }
    private struct Content: Decodable { let parts: [Part] }
    private struct Part: Decodable { let text: String }
}
