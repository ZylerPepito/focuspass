import SwiftUI

/// Central design constants for Phase 0; expand with typography scales and spacing ramps later.
enum DesignTokens {
    /// Phase 0 accent until `AccentColor` exists in Asset Catalog.
    static let resolvedAccent = Color(red: 0.25, green: 0.52, blue: 0.95)
    static let screenBackground = Color(red: 0.96, green: 0.97, blue: 0.98)
    static let inputBackground = Color(red: 0.93, green: 0.94, blue: 0.96)

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
    }

    enum Radius {
        static let card: CGFloat = 16
        static let chip: CGFloat = 20
    }

    enum Typography {
        static let title = Font.system(.title, design: .rounded).weight(.bold)
        static let headline = Font.system(.headline, design: .rounded).weight(.semibold)
        static let body = Font.system(.body, design: .default)
        static let caption = Font.system(.caption, design: .default)
    }
}
