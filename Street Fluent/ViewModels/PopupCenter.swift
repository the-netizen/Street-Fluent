import SwiftUI

/// What a confirmation popup should say and do.
struct ConfirmationRequest {
    let title: String
    let message: String
    let confirmTitle: String
    let cancelTitle: String
    let onConfirm: () -> Void
}

/// App-wide place to ask "are you sure?". Any view calls `confirm(...)`;
/// RootTabView draws the popup above everything (including the tab bar).
/// Same shared-singleton pattern as AppSettings and WordSpeaker.
@Observable
final class PopupCenter {
    static let shared = PopupCenter()
    private init() {}

    private(set) var confirmation: ConfirmationRequest?

    func confirm(_ request: ConfirmationRequest) {
        withAnimation(.easeOut(duration: 0.2)) { confirmation = request }
    }

    func dismiss() {
        withAnimation(.easeOut(duration: 0.2)) { confirmation = nil }
    }
}
