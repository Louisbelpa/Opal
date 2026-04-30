import SwiftUI

enum Theme {
    enum Color {
        static let accentPrimary = SwiftUI.Color(hex: 0xFF7A59)
        static let accentSecondary = SwiftUI.Color(hex: 0x7C5CFF)
        static let surfaceBase = SwiftUI.Color("SurfaceBase")
        static let surfaceElevated = SwiftUI.Color("SurfaceElevated")
        static let textPrimary = SwiftUI.Color("TextPrimary")
        static let textSecondary = SwiftUI.Color("TextSecondary")
        static let success = SwiftUI.Color(hex: 0x3FB984)
        static let warning = SwiftUI.Color(hex: 0xF4B740)

        static let dawn = LinearGradient(
            colors: [SwiftUI.Color(hex: 0xFF7A59), SwiftUI.Color(hex: 0x7C5CFF)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )

        static let dusk = LinearGradient(
            colors: [SwiftUI.Color(hex: 0x7C5CFF), SwiftUI.Color(hex: 0x1A1430)],
            startPoint: .top, endPoint: .bottom
        )
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    enum Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let pill: CGFloat = 999
    }

    enum Font {
        static let displayXL = SwiftUI.Font.system(size: 56, weight: .bold, design: .rounded)
        static let displayL = SwiftUI.Font.system(size: 34, weight: .bold, design: .rounded)
        static let titleM = SwiftUI.Font.system(size: 22, weight: .semibold, design: .rounded)
        static let bodyM = SwiftUI.Font.system(size: 17, weight: .regular)
        static let caption = SwiftUI.Font.system(size: 13, weight: .medium)
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}
