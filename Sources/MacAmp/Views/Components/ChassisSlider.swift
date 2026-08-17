import SwiftUI

/// Horizontal groove-and-thumb slider used for seek/volume/balance.
/// Track is an inset chrome groove; thumb is a small raised chrome cap.
struct ChassisSlider: View {
    @Binding var value: Double // 0...1
    var thumbWidth: CGFloat = 14
    var accentFill: Bool = false
    var onEditingChanged: ((Bool) -> Void)? = nil

    var body: some View {
        GeometryReader { geo in
            let trackWidth = geo.size.width
            let usableWidth = max(1, trackWidth - thumbWidth)
            let thumbX = CGFloat(value) * usableWidth
            let grooveHeight = max(4, geo.size.height * 0.34)

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: grooveHeight / 2)
                    .fill(LinearGradient(colors: [DefaultTheme.sliderTrackTop, DefaultTheme.sliderTrackBottom], startPoint: .top, endPoint: .bottom))
                    .overlay(
                        RoundedRectangle(cornerRadius: grooveHeight / 2)
                            .strokeBorder(DefaultTheme.bevelDark, lineWidth: 1)
                    )
                    .frame(height: grooveHeight)
                    .frame(maxHeight: .infinity, alignment: .center)

                if accentFill {
                    RoundedRectangle(cornerRadius: grooveHeight / 2)
                        .fill(DefaultTheme.accent.opacity(0.75))
                        .frame(width: max(grooveHeight, thumbX + thumbWidth / 2), height: grooveHeight)
                        .frame(maxHeight: .infinity, alignment: .center)
                        .shadow(color: DefaultTheme.accentGlow, radius: 3)
                }

                Circle()
                    .fill(LinearGradient(colors: [DefaultTheme.sliderThumbTop, DefaultTheme.sliderThumbBottom], startPoint: .top, endPoint: .bottom))
                    .overlay(Circle().strokeBorder(DefaultTheme.bevelDark, lineWidth: 1))
                    .overlay(Circle().inset(by: 1.5).stroke(Color.white.opacity(0.5), lineWidth: 0.75).mask(LinearGradient(colors: [.white, .clear], startPoint: .top, endPoint: .center)))
                    .frame(width: thumbWidth, height: thumbWidth)
                    .shadow(color: .black.opacity(0.5), radius: 2, y: 1)
                    .offset(x: thumbX)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        let clampedX = min(max(0, drag.location.x - thumbWidth / 2), usableWidth)
                        value = Double(clampedX / usableWidth)
                        onEditingChanged?(true)
                    }
                    .onEnded { _ in onEditingChanged?(false) }
            )
        }
    }
}

/// Vertical slider used for EQ bands.
struct ChassisVerticalSlider: View {
    @Binding var value: Double // 0...1, 0.5 = center/flat
    var onEditingChanged: ((Bool) -> Void)? = nil

    var body: some View {
        GeometryReader { geo in
            let trackHeight = geo.size.height
            let thumbHeight: CGFloat = 12
            let usableHeight = max(1, trackHeight - thumbHeight)
            let thumbY = CGFloat(1 - value) * usableHeight
            let grooveWidth = max(4, geo.size.width * 0.4)

            ZStack(alignment: .top) {
                RoundedRectangle(cornerRadius: grooveWidth / 2)
                    .fill(LinearGradient(colors: [DefaultTheme.sliderTrackTop, DefaultTheme.sliderTrackBottom], startPoint: .leading, endPoint: .trailing))
                    .overlay(
                        RoundedRectangle(cornerRadius: grooveWidth / 2)
                            .strokeBorder(DefaultTheme.bevelDark, lineWidth: 1)
                    )
                    .frame(width: grooveWidth)
                    .frame(maxWidth: .infinity, alignment: .center)

                // center detent mark (0 dB)
                Rectangle()
                    .fill(DefaultTheme.accent.opacity(0.6))
                    .frame(width: geo.size.width * 0.7, height: 1.5)
                    .offset(y: usableHeight / 2 + thumbHeight / 2)

                RoundedRectangle(cornerRadius: 3)
                    .fill(LinearGradient(colors: [DefaultTheme.sliderThumbTop, DefaultTheme.sliderThumbBottom], startPoint: .top, endPoint: .bottom))
                    .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(DefaultTheme.bevelDark, lineWidth: 1))
                    .frame(width: geo.size.width, height: thumbHeight)
                    .shadow(color: .black.opacity(0.5), radius: 2, y: 1)
                    .offset(y: thumbY)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        let clampedY = min(max(0, drag.location.y - thumbHeight / 2), usableHeight)
                        value = 1 - Double(clampedY / usableHeight)
                        onEditingChanged?(true)
                    }
                    .onEnded { _ in onEditingChanged?(false) }
            )
        }
    }
}
