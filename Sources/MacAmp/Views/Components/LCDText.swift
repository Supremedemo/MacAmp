import SwiftUI

/// Monospace "LCD" style readout used for the time display and status text.
struct LCDText: View {
    var text: String
    var size: CGFloat = 12
    var color: Color = DefaultTheme.lcdText

    var body: some View {
        Text(text)
            .font(.system(size: size, weight: .bold, design: .monospaced))
            .foregroundStyle(color)
            .shadow(color: color.opacity(0.6), radius: 2)
    }
}

/// Scrolling marquee for the now-playing title, classic Winamp style.
struct MarqueeText: View {
    var text: String
    var speed: Double = 30 // points per second
    @State private var offset: CGFloat = 0
    @State private var textWidth: CGFloat = 0
    @State private var containerWidth: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                LCDText(text: paddedText, size: 11)
                    .fixedSize()
                    .background(
                        GeometryReader { textGeo in
                            Color.clear.onAppear {
                                textWidth = textGeo.size.width
                                containerWidth = geo.size.width
                                startScrolling()
                            }
                        }
                    )
                    .offset(x: offset)
            }
            .frame(width: geo.size.width, alignment: .leading)
            .clipped()
            .onChange(of: text) { _, _ in
                offset = 0
                DispatchQueue.main.async { startScrolling() }
            }
        }
    }

    private var paddedText: String {
        text.isEmpty ? " " : text + "     "
    }

    private func startScrolling() {
        guard textWidth > containerWidth, containerWidth > 0 else { offset = 0; return }
        let distance = textWidth
        let duration = distance / speed
        withAnimation(.linear(duration: duration).repeatForever(autoreverses: false)) {
            offset = -distance
        }
    }
}

/// Inset "glass" readout panel — dark well with a soft green backlight
/// gradient and a bevelled rim, used behind all LCD text.
struct LCDPanel<Content: View>: View {
    var cornerRadius: CGFloat = 4
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(8)
            .background(
                ZStack {
                    LinearGradient(colors: [DefaultTheme.lcdBackground, DefaultTheme.lcdBackgroundBottom], startPoint: .top, endPoint: .bottom)
                    RadialGradient(colors: [DefaultTheme.lcdText.opacity(0.08), .clear], center: .center, startRadius: 1, endRadius: 140)
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(DefaultTheme.bevelDark, lineWidth: 1.5)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .inset(by: 1.5)
                    .stroke(Color.black.opacity(0.6), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.6), radius: 3, y: 2)
    }
}
