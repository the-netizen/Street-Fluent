import SwiftUI

struct MainView: View {
    @State var selectedDate: Date = Date()
    private var settings = AppSettings.shared //shared app settings to store user pref

    var body: some View {
        // No NavigationStack here anymore — RootTabView gives each tab its own.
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
                    // VideoBrowsing moved to its own Videos tab (RootTabView)
                    
                    Spacer()
                }
            }
            .background(Color(.bg).opacity(0.5))
            // video fetch moved to RootTabView so every tab gets the data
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

#Preview {
    NavigationStack { MainView() }
}
