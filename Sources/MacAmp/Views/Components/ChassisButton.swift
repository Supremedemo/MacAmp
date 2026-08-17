import SwiftUI

/// Glossy pill-shaped transport button: bright specular top, dark base,
/// crisp bevel ring, subtle drop shadow so it reads as a raised control.
struct ChassisButton: View {
    var systemImage: String
    var size: CGSize = CGSize(width: 34, height: 26)
    var action: () -> Void

    @State private var pressed = false

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 5)
                    .fill(
                        LinearGradient(
                            colors: pressed
                                ? [DefaultTheme.buttonPressedTop, DefaultTheme.buttonPressedBottom]
                                : [DefaultTheme.buttonTop, DefaultTheme.buttonBottom],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 5)
                            .strokeBorder(DefaultTheme.bevelDark, lineWidth: 1)
                    )
                    .overlay(
                        // specular highlight sliver along the top edge
                        RoundedRectangle(cornerRadius: 5)
                            .inset(by: 1.2)
                            .stroke(Color.white.opacity(pressed ? 0.05 : 0.35), lineWidth: 1)
                            .blendMode(.plusLighter)
                            .mask(LinearGradient(colors: [.white, .clear], startPoint: .top, endPoint: .bottom))
                    )
                Image(systemName: systemImage)
                    .font(.system(size: size.height * 0.42, weight: .bold))
                    .foregroundStyle(DefaultTheme.iconDark)
                    .shadow(color: .white.opacity(pressed ? 0 : 0.3), radius: 0, y: 1)
                    .offset(y: pressed ? 0 : -0.5)
            }
            .shadow(color: .black.opacity(pressed ? 0.1 : 0.45), radius: pressed ? 1 : 3, y: pressed ? 0 : 2)
        }
        .buttonStyle(.plain)
        .frame(width: size.width, height: size.height)
        .scaleEffect(pressed ? 0.96 : 1.0)
        .animation(.easeOut(duration: 0.06), value: pressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in pressed = true }
                .onEnded { _ in pressed = false }
        )
    }
}

/// Toggle-style glossy button (EQ/PL shortcuts, shuffle/repeat).
struct ChassisToggle: View {
    var label: String
    @Binding var isOn: Bool
    var size: CGSize = CGSize(width: 34, height: 20)

    var body: some View {
        Button {
            isOn.toggle()
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 4)
                    .fill(
                        LinearGradient(
                            colors: isOn
                                ? [DefaultTheme.accent.opacity(0.55), DefaultTheme.accent.opacity(0.22)]
                                : [DefaultTheme.buttonTop, DefaultTheme.buttonBottom],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .strokeBorder(isOn ? DefaultTheme.accent : DefaultTheme.bevelDark, lineWidth: 1)
                    )
                Text(label)
                    .font(.system(size: size.height * 0.5, weight: .heavy))
                    .foregroundStyle(isOn ? .white : Color.white.opacity(0.75))
                    .shadow(color: isOn ? DefaultTheme.accentGlow : .clear, radius: 3)
            }
            .shadow(color: .black.opacity(0.35), radius: 2, y: 1)
        }
        .buttonStyle(.plain)
        .frame(width: size.width, height: size.height)
    }
}
