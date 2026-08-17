import SwiftUI
import AppKit

/// Custom draggable "titlebar" strip drawn to match the classic look,
/// since the window itself is chromeless (.hiddenTitleBar).
struct TitleBarView: View {
    var title: String
    var onClose: (() -> Void)? = nil

    var body: some View {
        ZStack {
            LinearGradient(gradient: DefaultTheme.titlebarStops, startPoint: .top, endPoint: .bottom)
            LinearGradient(colors: [.white.opacity(0.35), .clear], startPoint: .top, endPoint: .center)
            Rectangle()
                .fill(DefaultTheme.bevelDark)
                .frame(height: 1)
                .frame(maxHeight: .infinity, alignment: .bottom)
            HStack {
                titleButton(systemImage: "xmark") { onClose?() ?? NSApp.keyWindow?.close() }
                Spacer()
                Text(title)
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .tracking(2)
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.6), radius: 2, y: 1)
                Spacer()
                titleButton(systemImage: "minus") { NSApp.keyWindow?.miniaturize(nil) }
            }
            .padding(.horizontal, 6)
        }
        .frame(height: 26)
        .contentShape(Rectangle())
        .modifier(WindowDraggable())
    }

    private func titleButton(systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(.white.opacity(0.85))
                .frame(width: 18, height: 18)
                .background(
                    Circle().fill(
                        LinearGradient(colors: [Color.white.opacity(0.18), Color.black.opacity(0.25)], startPoint: .top, endPoint: .bottom)
                    )
                )
                .overlay(Circle().strokeBorder(Color.white.opacity(0.25), lineWidth: 0.75))
        }
        .buttonStyle(.plain)
    }
}

/// Lets a click-drag anywhere on this view move the containing NSWindow,
/// since we have no system title bar to drag by default.
private struct WindowDraggable: ViewModifier {
    @State private var initialFrameOrigin: CGPoint?

    func body(content: Content) -> some View {
        content.gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .global)
                .onChanged { value in
                    guard let window = NSApp.keyWindow else { return }
                    if initialFrameOrigin == nil {
                        initialFrameOrigin = window.frame.origin
                    }
                    guard let origin = initialFrameOrigin else { return }
                    let deltaX = value.location.x - value.startLocation.x
                    let deltaY = value.location.y - value.startLocation.y
                    window.setFrameOrigin(CGPoint(x: origin.x + deltaX, y: origin.y - deltaY))
                }
                .onEnded { _ in
                    initialFrameOrigin = nil
                }
        )
    }
}
