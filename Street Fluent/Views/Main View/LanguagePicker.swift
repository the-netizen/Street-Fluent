import SwiftUI

struct LanguagePickerButton: View {
    var settings: AppSettings

    var body: some View {
        Menu {
            ForEach(TargetLanguage.allCases) { language in
                Button {
                    settings.selectedLanguage = language
                } label: {
                    // In iOS menus, Label's systemImage appears on the trailing (right) side
                    if language == settings.selectedLanguage {
                        Label("\(language.flag) \(AppStrings.languageName(language))", systemImage: "checkmark")
                    } else {
                        Text("\(language.flag) \(AppStrings.languageName(language))")
                    }
                }
            }
        } label: {
            HStack(spacing: 8) {
                Text(settings.selectedLanguage.flag).font(.title3)
                Image(systemName: "chevron.down")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(minWidth: 79, minHeight: 42)
            .background(Color.cardFront, in: .capsule)
            .overlay(Capsule().stroke(Color.gray.opacity(0.6), lineWidth: 1))
            .shadow(color: .black.opacity(0.1), radius: 2, y: 3)
        }
        .accessibilityLabel("\(AppStrings.language): \(AppStrings.languageName(settings.selectedLanguage))")
    }
}

#Preview {
    LanguagePickerButton(settings: AppSettings.shared)
}
