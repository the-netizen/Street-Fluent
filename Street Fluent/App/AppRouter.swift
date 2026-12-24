import SwiftUI

/// The three top-level sections of the app.
/// `CaseIterable` lets us loop over every tab if we ever need to.
enum AppTab: Hashable, CaseIterable {
    case home
    case videos
    case vocabulary
}

/// Holds app-wide navigation state, starting with which tab is selected.
///
/// Why a separate object instead of a plain @State inside the TabView?
/// Screens deep inside a tab sometimes need to switch tabs —
/// e.g. the ScoreCard's "Review new words" button jumps to Vocabulary,
/// and closing the ScoreCard goes back to Home (redesign point 7).
/// Putting the selection here, in the environment, lets ANY view change it
/// without passing bindings down through every layer.
@Observable
class AppRouter {
    var selectedTab: AppTab = .home
}
