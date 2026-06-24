import SwiftUI

struct LanguagePickerButton: View {
    var settings: AppSettings
    
    var body: some View {
        Menu {
            ForEach(TargetLanguage.allCases){ language in
            
            // only chinese for now
//            ForEach(TargetLanguage.allCases.filter { $0 == .chinese }) { language in
                Button {
                    settings.selectedLanguage = language
                } label: {
                    HStack {
                        Text(language.flag)
                        if settings.selectedLanguage == language {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }//language selection
            
        } label: {
            // Flag
            HStack(spacing: 2) {
                Text(settings.selectedLanguage.flag)
                    .font(.title2)
                Image(systemName: "chevron.down")
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
        }
    }
}

#Preview {
    LanguagePickerButton(settings: AppSettings.shared)
}
