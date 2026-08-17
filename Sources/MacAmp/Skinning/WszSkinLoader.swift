import Foundation
import AppKit

/// A loaded, decoded .wsz skin: raw sprite sheets plus convenience crops
/// for the pieces MacAmp currently renders.
final class SkinAssets {
    private var sheets: [String: NSImage] = [:]

    init(sheets: [String: NSImage]) {
        self.sheets = sheets
    }

    func sheet(_ name: String) -> NSImage? {
        sheets[name.lowercased()]
    }

    func crop(_ name: String, _ rect: SkinLayout.Rect) -> NSImage? {
        guard let sheet = sheet(name) else { return nil }
        let cropRect = NSRect(x: rect.x, y: rect.y, width: rect.w, height: rect.h)
        guard cropRect.maxX <= sheet.size.width, cropRect.maxY <= sheet.size.height else { return nil }
        let result = NSImage(size: NSSize(width: rect.w, height: rect.h))
        result.lockFocus()
        sheet.draw(at: .zero, from: cropRect, operation: .copy, fraction: 1.0)
        result.unlockFocus()
        return result
    }
}

enum SkinLoadError: Error, LocalizedError {
    case unzipFailed(String)
    case noSpritesFound

    var errorDescription: String? {
        switch self {
        case .unzipFailed(let msg): return "Could not open skin archive: \(msg)"
        case .noSpritesFound: return "No recognizable skin bitmaps found in that archive."
        }
    }
}

/// Loads real Winamp .wsz skins (a .wsz is just a renamed .zip of BMP/PNG
/// sprite sheets + a couple of text config files). Uses the system `unzip`
/// tool so we don't need an external archive dependency.
enum WszSkinLoader {
    static let knownSheetNames = [
        "main.bmp", "cbuttons.bmp", "titlebar.bmp", "numbers.bmp", "text.bmp",
        "posbar.bmp", "volume.bmp", "balance.bmp", "monoster.bmp", "playpaus.bmp",
        "shufrep.bmp", "pledit.bmp", "eqmain.bmp", "eq_ex.bmp"
    ]

    static func load(from wszURL: URL) throws -> SkinAssets {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("MacAmpSkin-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
        process.arguments = ["-o", "-qq", wszURL.path, "-d", tempDir.path]
        let stderrPipe = Pipe()
        process.standardError = stderrPipe
        try process.run()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else {
            let msg = String(data: stderrPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? "unzip failed"
            throw SkinLoadError.unzipFailed(msg)
        }

        var sheets: [String: NSImage] = [:]
        let contents = (try? FileManager.default.contentsOfDirectory(at: tempDir, includingPropertiesForKeys: nil)) ?? []
        for fileURL in contents {
            let lowerName = fileURL.lastPathComponent.lowercased()
            guard knownSheetNames.contains(lowerName), let image = NSImage(contentsOf: fileURL) else { continue }
            sheets[lowerName] = image
        }

        guard !sheets.isEmpty else { throw SkinLoadError.noSpritesFound }
        return SkinAssets(sheets: sheets)
    }
}
