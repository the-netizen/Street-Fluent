import SwiftUI

struct MainView: View {
    @State var selectedDate: Date = Date()
    private var settings = AppSettings.shared //shared app settings to store user pref

    var body: some View {
        NavigationStack{
            ScrollView{
                VStack(spacing: 15){
                    Spacer()
                    
                    //WeeklyCalenderView
                    WeeklyCalendarView(selectedDate: $selectedDate)
                    
                    //history per day
                    DailyHistoryView(selectedDate: selectedDate)
                    //Vocabulary flashcards
                    FlashcardView()
                    
                    // FeaturedVideos
//                    FeaturedVideos()
                    VideoBrowsing()
                    
                    Spacer()
                }
            }
            .background(Color(.bg).opacity(0.5))
            .task {
                // Fetches when app's main screen first appears
                await VideoRepository.shared.fetchVideos()
            }
            .toolbar{
                ToolbarItem(placement: .topBarLeading) {
                    LanguagePickerButton(settings: settings)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    ProfileButton()
                }
            }
        }
    }
}

#Preview {
    MainView()
}
