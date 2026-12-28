import SwiftUI

extension Color {
    /// The yellow from the AccentColor asset.
    /// `Color.accentColor` follows `.tint(...)`, and RootTabView tints everything
    /// `.primary`, so buttons turned black. Reading the asset by name avoids that.
    static let appAccent = Color("AccentColor")
}
