import SwiftUI
import AppKit

/// `swift run` launches the executable directly, bypassing Launch Services,
/// so the app never gets automatically activated/foregrounded the way a
/// double-clicked .app bundle would. Force it explicitly.
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        for window in NSApp.windows {
            window.makeKeyAndOrderFront(nil)
        }
    }
}

@main
struct MacAmpApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var player = PlayerCoordinator()
    @StateObject private var skinManager = SkinManager()

    var body: some Scene {
        WindowGroup("MacAmp", id: "main") {
            MainPlayerView()
                .environmentObject(player)
                .environmentObject(skinManager)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultSize(width: 420, height: 480)
        .commands { CommandGroup(replacing: .newItem) {} }
    }
}
