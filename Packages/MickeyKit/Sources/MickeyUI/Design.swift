import SwiftUI

/// Design tokens of the settings window and the popover: spacing on a 4 pt grid, corner radii, type and
/// secondary colors. A view asks for a role, never for a number.
enum Design {
    /// Spacing on a 4 pt grid, with a 2 pt step for hairlines.
    enum Space {
        static let hairline: CGFloat = 2
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 24
    }

    /// Radius scale: chip < row < card.
    enum Radius {
        /// Keycaps and other small chips.
        static let chip: CGFloat = 5
        /// Rows, search field, banners and previews.
        static let row: CGFloat = 8
        /// Cards.
        static let card: CGFloat = 12
        /// A tile's corner is this share of its side.
        static let tileRatio: CGFloat = 0.28
    }

    /// Type scale.
    enum Text {
        /// Text of a keycap.
        static let keycap = Font.system(size: 11, weight: .medium, design: .rounded)
    }

    /// Hairline around a card.
    static let hairlineWidth: CGFloat = 0.5
    static let hairline = Color(nsColor: .separatorColor).opacity(0.6)

    /// Width of the label column of every settings row, wide enough for the longer translations.
    static let labelWidth: CGFloat = 190
    /// Width of the value shown at the end of a slider row.
    static let valueWidth: CGFloat = 56
}
