import SwiftUI

// Keeps content readable on a 13" iPad without stretching lines of text
// across the whole screen.

enum Adaptive {
    /// Widest a column of content should ever get.
    static let contentWidth: CGFloat = 700

    static var isPad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }

    /// Grid column count for the current size class.
    static func columns(_ compact: Int, _ regular: Int, isRegular: Bool) -> Int {
        isRegular ? regular : compact
    }

    /// A grid of `n` flexible columns.
    static func grid(_ n: Int, spacing: CGFloat = 12) -> [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: spacing), count: max(1, n))
    }
}

extension View {
    /// Centres a scrolling column and caps its width on iPad.
    func adaptiveColumn() -> some View {
        self
            .frame(maxWidth: Adaptive.contentWidth)
            .frame(maxWidth: .infinity)
    }
}
