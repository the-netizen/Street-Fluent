import Foundation

/// Loads and caches one JSON translation file per language.
///
/// Each language has its own file in `Data/Localization/` (e.g. `en.json`,
/// `zh.json`).  The manager loads the file that matches
/// `AppSettings.shared.selectedLanguage` and caches it so repeated lookups
/// are fast.  When the user picks a different language the cache is
/// invalidated automatically.
///
/// **Adding a new language:**
/// 1. Add a case to `TargetLanguage`.
/// 2. Drop a `<code>.json` file into `Data/Localization/`.
/// 3. That's it — the manager picks it up at runtime.
@Observable
final class LocalizationManager {

    static let shared = LocalizationManager()

    private var cachedStrings: [String: String] = [:]
    private var cachedLanguage: TargetLanguage?

    private init() {
        load(for: AppSettings.shared.selectedLanguage)
    }

    // MARK: - Public API

    /// Returns the translated value for `key`, or the key itself if missing.
    func string(for key: String) -> String {
        reloadIfNeeded()
        return cachedStrings[key] ?? key
    }

    /// Formatted string with one `Int` placeholder (`%d`).
    func string(for key: String, _ arg: Int) -> String {
        let template = string(for: key)
        return String(format: template, arg)
    }

    /// Formatted string with two `Int` placeholders.
    func string(for key: String, _ arg1: Int, _ arg2: Int) -> String {
        let template = string(for: key)
        return String(format: template, arg1, arg2)
    }

    // MARK: - Loading

    private func reloadIfNeeded() {
        let current = AppSettings.shared.selectedLanguage
        guard current != cachedLanguage else { return }
        load(for: current)
    }

    private func load(for language: TargetLanguage) {
        cachedLanguage = language

        // Xcode groups copy files flat; folder references keep the path.
        let url = Bundle.main.url(
            forResource: language.rawValue,
            withExtension: "json",
            subdirectory: "Localization"
        ) ?? Bundle.main.url(
            forResource: language.rawValue,
            withExtension: "json"
        )

        guard let url else {
            cachedStrings = [:]
            return
        }

        do {
            let data = try Data(contentsOf: url)
            cachedStrings = try JSONDecoder().decode(
                [String: String].self, from: data
            )
        } catch {
            cachedStrings = [:]
        }
    }
}
