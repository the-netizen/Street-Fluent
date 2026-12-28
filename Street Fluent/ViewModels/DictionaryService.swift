import Foundation

/// Looks up words with Wiktionary's free REST API.
@Observable
final class DictionaryService {
    static let shared = DictionaryService()
    private init() {}

    struct Entry {
        let partOfSpeech: String
        let definitions: [String]
    }

    private var cache: [String: Entry] = [:]

    func lookup(_ word: String, language: TargetLanguage) async -> Entry? {
        let key = "\(language.rawValue)_\(word)"
        if let cached = cache[key] { return cached }

        var entry = await fetch(word, language: language)

        // Simplified Chinese pages often only point to the traditional one
        if language == .chinese, entry == nil || entry?.definitions.first?.contains("see ") == true,
           let traditional = word.applyingTransform(StringTransform("Hans-Hant"), reverse: false),
           traditional != word {
            entry = await fetch(traditional, language: language) ?? entry
        }

        cache[key] = entry
        return entry
    }

    private func fetch(_ word: String, language: TargetLanguage) async -> Entry? {
        guard let encoded = word.lowercased().addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "https://en.wiktionary.org/api/rest_v1/page/definition/\(encoded)")
        else { return nil }

        var request = URLRequest(url: url)
        request.setValue("LanguageLearningApp/1.0", forHTTPHeaderField: "User-Agent")

        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200,
              let page = try? JSONDecoder().decode([String: [Block]].self, from: data)
        else { return nil }

        // one page holds many languages; keep only the one being learnt
        for block in page.values.joined() where block.language == language.displayName {
            let definitions = block.definitions
                .map { stripHTML($0.definition) }
                .filter { !$0.isEmpty }
            if !definitions.isEmpty {
                return Entry(partOfSpeech: block.partOfSpeech,
                             definitions: Array(definitions.prefix(3)))
            }
        }
        return nil
    }

    private func stripHTML(_ html: String) -> String {
        html.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // shape of Wiktionary's JSON
    private struct Block: Decodable {
        let partOfSpeech: String
        let language: String
        let definitions: [Item]
    }

    private struct Item: Decodable {
        let definition: String
    }
}
