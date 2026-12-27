import SwiftUI
import UIKit

// The look both apps share: a museum, lit by day and after hours. Bone and
// lamp black for the grounds, graphite and bone for the ink, old gold for
// hairlines, saffron as a single mark. The colours are set here in code, so
// the kit carries no asset catalog and both apps read the same values.
enum Theme {
    static let ground = pair(0xF1EFE9, 0x12110F)
    static let plaque = pair(0xF8F7F3, 0x1A1917)
    static let ink = pair(0x2A2A2C, 0xECE8DF)
    static let gilt = pair(0x846630, 0xC9A55F)
    static let saffron = pair(0xC2661A, 0xE8913A)

    // What is lettered straight onto a painting, in either mode.
    static let bone = Color(uiColor: flat(0xECE8DF))
    static let lampBlack = Color(uiColor: flat(0x12110F))
    static let giltOnArt = Color(uiColor: flat(0xC9A55F))

    // A wall label: small serif capitals. The caller tracks them.
    static func label(_ style: Font.TextStyle = .footnote) -> Font {
        .system(style, design: .serif).smallCaps()
    }

    static func serif(_ style: Font.TextStyle = .body, italic: Bool = false) -> Font {
        let face = Font.system(style, design: .serif)
        return italic ? face.italic() : face
    }

    static func flat(_ hex: UInt32) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1)
    }

    private static func pair(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? flat(dark) : flat(light)
        })
    }
}

// A gilt hairline, the only rule the kit draws.
struct Hairline: View {
    var strength: Double = 0.5

    var body: some View {
        Rectangle()
            .fill(Theme.gilt.opacity(strength))
            .frame(height: 0.5)
            .accessibilityHidden(true)
    }
}

extension View {
    // Dense words sit on a small plaque: bone or lamp black, a gilt hairline
    // at its edge, no shadow. It stands by its hairline, the way a label
    // stands on a gallery wall.
    func plaque(radius: CGFloat = 14) -> some View {
        background {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(Theme.plaque.opacity(0.97))
        }
        .overlay {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(Theme.gilt.opacity(0.55), lineWidth: 0.5)
        }
    }
}

extension String {
    // A museum's long dashes, set the plain way these apps write.
    var plainDashes: String {
        replacingOccurrences(of: "\u{2013}", with: "-")
            .replacingOccurrences(of: "\u{2014}", with: ", ")
    }
}
