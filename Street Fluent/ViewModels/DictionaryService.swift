import Foundation

/// Looks up words via Wiktionary's free REST API.
/// Returns definitions, part of speech, and pronunciation when available.
@Observable
final class DictionaryService {
    static let shared = DictionaryService()
    private init() {}

    private var cache: [String: [DictionaryResult]] = [:]

    struct DictionaryResult: Identifiable {
        let id = UUID()
        let word: String
        let partOfSpeech: String
        let definitions: [String]
        let pronunciation: String
        let language: String
    }

    /// Search Wiktionary for a word in the given language.
    /// Returns parsed results or an empty array.
    func lookup(_ word: String, language: String) async -> [DictionaryResult] {
        let key = "\(language)_\(word)"
        if let cached = cache[key] { return cached }

        let encoded = word.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? word
        let langCode = wiktionaryLanguageCode(for: language)
        let urlString = "https://en.wiktionary.org/api/rest_v1/page/definition/\(encoded)"

        guard let url = URL(string: urlString) else { return [] }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                return []
            }
            let parsed = try JSONDecoder().decode(WiktionaryResponse.self, from: data)
            let results = extractResults(from: parsed, word: word, targetLang: langCode)
            cache[key] = results
            return results
        } catch {
            return []
        }
    }

    private func extractResults(from response: WiktionaryResponse,
                                word: String, targetLang: String) -> [DictionaryResult] {
        var results: [DictionaryResult] = []

        for langEntry in response.entries where langEntry.language.lowercased() == targetLang.lowercased() {
            for defBlock in langEntry.definitions {
                let defs = defBlock.definitions.compactMap { def -> String? in
                    stripHTML(def.definition)
                }
                guard !defs.isEmpty else { continue }

                results.append(DictionaryResult(
                    word: word,
                    partOfSpeech: defBlock.partOfSpeech,
                    definitions: defs,
                    pronunciation: "",
                    language: langEntry.language
                ))
            }
        }

        // Fallback: if target language not found, return first available
        if results.isEmpty, let first = response.entries.first {
            for defBlock in first.definitions {
                let defs = defBlock.definitions.compactMap { def -> String? in
                    stripHTML(def.definition)
                }
                guard !defs.isEmpty else { continue }
                results.append(DictionaryResult(
                    word: word,
                    partOfSpeech: defBlock.partOfSpeech,
                    definitions: defs,
                    pronunciation: "",
                    language: first.language
                ))
            }
        }

        return results
    }

    private func stripHTML(_ html: String) -> String? {
        let stripped = html.replacingOccurrences(
            of: "<[^>]+>", with: "", options: .regularExpression
        ).trimmingCharacters(in: .whitespacesAndNewlines)
        return stripped.isEmpty ? nil : stripped
    }

    private func wiktionaryLanguageCode(for appCode: String) -> String {
        switch appCode {
        case "zh": return "Chinese"
        case "en": return "English"
        case "ar": return "Arabic"
        default:   return appCode
        }
    }
}

// MARK: - Wiktionary JSON models

private struct WiktionaryResponse: Decodable {
    // The top-level keys are language codes; we decode them generically
    let entries: [WiktionaryLanguageEntry]

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode([String: [WiktionaryDefinitionBlock]].self)
        entries = raw.map { WiktionaryLanguageEntry(language: $0.key, definitions: $0.value) }
    }
}

private struct WiktionaryLanguageEntry {
    let language: String
    let definitions: [WiktionaryDefinitionBlock]
}

private struct WiktionaryDefinitionBlock: Codable {
    let partOfSpeech: String
    let language: String
    let definitions: [WiktionaryDefinitionItem]
}

private struct WiktionaryDefinitionItem: Codable {
    let definition: String
    let parsedExamples: [WiktionaryExample]?
}

private struct WiktionaryExample: Codable {
    let example: String?
}
