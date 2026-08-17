import SwiftUI

/// Original, non-derivative color palette for MacAmp's built-in skin.
/// Goes for the classic brushed-steel-blue "hi-fi component" look —
/// cool blue-gray gradients, chrome bevels, glass LCD — without
/// reproducing any actual Winamp artwork.
enum DefaultTheme {
    // Overall chassis: cool steel-blue brushed-metal gradient.
    static let chassisStops = Gradient(stops: [
        .init(color: Color(red: 0.55, green: 0.63, blue: 0.74), location: 0.0),
        .init(color: Color(red: 0.38, green: 0.46, blue: 0.58), location: 0.08),
        .init(color: Color(red: 0.24, green: 0.30, blue: 0.40), location: 0.5),
        .init(color: Color(red: 0.14, green: 0.18, blue: 0.25), location: 1.0),
    ])
    static let chassisEdge = Color(red: 0.75, green: 0.82, blue: 0.92).opacity(0.6)

    static let bevelLight = Color(white: 0.85)
    static let bevelDark = Color.black.opacity(0.75)

    // LCD "glass": near-black green well with a bright glowing digit color.
    static let lcdBackground = Color(red: 0.02, green: 0.045, blue: 0.03)
    static let lcdBackgroundBottom = Color(red: 0.035, green: 0.07, blue: 0.045)
    static let lcdText = Color(red: 0.42, green: 1.0, blue: 0.48)
    static let lcdTextDim = Color(red: 0.22, green: 0.55, blue: 0.27)

    static let accent = Color(red: 0.35, green: 0.68, blue: 1.0)
    static let accentGlow = Color(red: 0.35, green: 0.68, blue: 1.0).opacity(0.5)
    static let iconDark = Color(red: 0.10, green: 0.13, blue: 0.19)

    static let titlebarStops = Gradient(colors: [
        Color(red: 0.62, green: 0.72, blue: 0.85),
        Color(red: 0.32, green: 0.42, blue: 0.58),
        Color(red: 0.14, green: 0.19, blue: 0.28),
    ])

    // Glossy chrome buttons: bright specular top, blue-steel base.
    static let buttonTop = Color(red: 0.72, green: 0.78, blue: 0.86)
    static let buttonBottom = Color(red: 0.32, green: 0.38, blue: 0.48)
    static let buttonPressedTop = Color(red: 0.22, green: 0.26, blue: 0.33)
    static let buttonPressedBottom = Color(red: 0.14, green: 0.17, blue: 0.22)

    static let sliderTrackTop = Color(red: 0.05, green: 0.06, blue: 0.08)
    static let sliderTrackBottom = Color(red: 0.16, green: 0.19, blue: 0.24)
    static let sliderThumbTop = Color(red: 0.88, green: 0.91, blue: 0.95)
    static let sliderThumbBottom = Color(red: 0.55, green: 0.60, blue: 0.68)
}
