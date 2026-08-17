import SwiftUI
import AppKit

/// Playlist section embedded directly in the main chassis window (classic
/// Winamp "docked" feel) rather than a separate floating window.
struct PlaylistPanel: View {
    @EnvironmentObject var player: PlayerCoordinator
    var height: CGFloat = 190

    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(DefaultTheme.bevelDark).frame(height: 1)
            sectionHeader
            List {
                ForEach(Array(player.playlist.tracks.enumerated()), id: \.element.id) { index, track in
                    row(index: index, track: track)
                }
                .onMove { source, destination in
                    player.playlist.move(from: source, to: destination)
                }
                .onDelete { offsets in
                    player.playlist.remove(at: offsets)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(DefaultTheme.lcdBackground)
            .frame(height: height)
            .onDrop(of: [.fileURL], isTargeted: nil) { providers in
                handleDrop(providers)
                return true
            }
            controls
        }
    }

    private var sectionHeader: some View {
        ZStack {
            LinearGradient(gradient: DefaultTheme.titlebarStops, startPoint: .top, endPoint: .bottom)
            LinearGradient(colors: [.white.opacity(0.3), .clear], startPoint: .top, endPoint: .center)
            Text("PLAYLIST")
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .tracking(2)
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.6), radius: 2, y: 1)
            Rectangle().fill(DefaultTheme.bevelDark).frame(height: 1).frame(maxHeight: .infinity, alignment: .bottom)
        }
        .frame(height: 20)
    }

    private func row(index: Int, track: Track) -> some View {
        HStack {
            Text("\(index + 1).")
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(DefaultTheme.lcdTextDim)
                .frame(width: 26, alignment: .trailing)
            Text(track.displayTitle)
                .font(.system(size: 12, design: .monospaced))
                .foregroundStyle(index == player.playlist.currentIndex ? DefaultTheme.accent : DefaultTheme.lcdText)
                .lineLimit(1)
            Spacer()
            if let duration = track.duration {
                Text(formatted(duration))
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(DefaultTheme.lcdTextDim)
            }
        }
        .listRowBackground(index == player.playlist.currentIndex ? DefaultTheme.accent.opacity(0.15) : Color.clear)
        .contentShape(Rectangle())
        .onTapGesture(count: 2) {
            player.playTrack(at: index)
        }
    }

    private var controls: some View {
        HStack(spacing: 8) {
            ChassisButton(systemImage: "plus", size: CGSize(width: 32, height: 24)) { addFiles() }
            ChassisButton(systemImage: "minus", size: CGSize(width: 32, height: 24)) { removeSelected() }
            ChassisButton(systemImage: "trash", size: CGSize(width: 32, height: 24)) { player.playlist.clear() }
            Spacer()
            Text("\(player.playlist.tracks.count) TRACKS")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.white.opacity(0.55))
        }
        .padding(10)
    }

    private func addFiles() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        if panel.runModal() == .OK {
            player.playlist.addFiles(panel.urls)
        }
    }

    private func removeSelected() {
        guard let index = player.playlist.currentIndex else { return }
        player.playlist.remove(at: IndexSet(integer: index))
    }

    private func handleDrop(_ providers: [NSItemProvider]) {
        for provider in providers {
            _ = provider.loadObject(ofClass: URL.self) { url, _ in
                guard let url else { return }
                DispatchQueue.main.async {
                    player.playlist.addFiles([url])
                }
            }
        }
    }

    private func formatted(_ duration: TimeInterval) -> String {
        let total = Int(duration.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
