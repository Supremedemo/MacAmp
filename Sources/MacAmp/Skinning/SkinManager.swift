import Foundation
import Combine

@MainActor
final class SkinManager: ObservableObject {
    /// nil means "use the built-in vector default skin"
    @Published private(set) var assets: SkinAssets?
    @Published var skinName: String = "Default"
    @Published var lastError: String?

    func loadSkin(from url: URL) {
        do {
            let loaded = try WszSkinLoader.load(from: url)
            assets = loaded
            skinName = url.deletingPathExtension().lastPathComponent
            lastError = nil
        } catch {
            lastError = error.localizedDescription
        }
    }

    func resetToDefault() {
        assets = nil
        skinName = "Default"
        lastError = nil
    }
}
