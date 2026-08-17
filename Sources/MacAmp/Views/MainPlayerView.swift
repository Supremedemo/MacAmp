import SwiftUI
import AppKit

struct MainPlayerView: View {
    @EnvironmentObject var player: PlayerCoordinator
    @EnvironmentObject var skinManager: SkinManager

    @State private var isEditingSeek = false
    @State private var seekDragValue: Double = 0

    static let windowWidth: CGFloat = 420

    var body: some View {
        VStack(spacing: 0) {
            TitleBarView(title: "MACAMP")
            VStack(spacing: 10) {
                sourceSwitcher
                readoutSection
                seekSection
                HStack(spacing: 14) {
                    transportSection
                    Spacer()
                    volumeBalanceSection
                }
                HStack(spacing: 8) {
                    ChassisToggle(label: "EQ", isOn: Binding(
                        get: { player.isEQVisible },
                        set: { player.isEQVisible = $0 }
                    ), size: CGSize(width: 38, height: 20))
                    ChassisToggle(label: "PL", isOn: Binding(
                        get: { player.isPlaylistVisible },
                        set: { player.isPlaylistVisible = $0 }
                    ), size: CGSize(width: 38, height: 20))
                    Spacer()
                    shuffleRepeatSection
                }
            }
            .padding(EdgeInsets(top: 12, leading: 14, bottom: 14, trailing: 14))

            if player.isEQVisible {
                EqualizerPanel()
            }
            if player.isPlaylistVisible {
                PlaylistPanel()
            }
        }
        .frame(width: Self.windowWidth)
        .fixedSize(horizontal: false, vertical: true)
        .background(
            ZStack {
                LinearGradient(gradient: DefaultTheme.chassisStops, startPoint: .top, endPoint: .bottom)
                LinearGradient(colors: [.white.opacity(0.06), .clear], startPoint: .top, endPoint: .init(x: 0.5, y: 0.15))
            }
        )
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(DefaultTheme.chassisEdge, lineWidth: 1))
        .overlay(RoundedRectangle(cornerRadius: 12).inset(by: 1).strokeBorder(Color.black.opacity(0.5), lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.6), radius: 20, y: 10)
        .animation(.easeInOut(duration: 0.18), value: player.isEQVisible)
        .animation(.easeInOut(duration: 0.18), value: player.isPlaylistVisible)
        .chromelessWindow()
    }

    private var sourceSwitcher: some View {
        HStack(spacing: 6) {
            ForEach(SourceKind.allCases) { kind in
                Button {
                    player.selectSource(kind)
                } label: {
                    Text(kind.rawValue.uppercased())
                        .font(.system(size: 10, weight: .heavy, design: .rounded))
                        .tracking(1)
                        .foregroundStyle(player.source == kind ? .white : .white.opacity(0.45))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 4)
                                .fill(player.source == kind ? DefaultTheme.accent.opacity(0.85) : Color.black.opacity(0.25))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .strokeBorder(player.source == kind ? DefaultTheme.accent : DefaultTheme.bevelDark, lineWidth: 1)
                        )
                        .shadow(color: player.source == kind ? DefaultTheme.accentGlow : .clear, radius: 4)
                }
                .buttonStyle(.plain)
            }
            Spacer()
            if player.source == .spotify && !player.spotify.isSpotifyRunning {
                Text("SPOTIFY NOT RUNNING")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.orange)
            }
        }
    }

    private var readoutSection: some View {
        LCDPanel {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    LCDText(text: timeString, size: 28)
                    if player.source == .local {
                        LCDText(text: "\(player.local.bitrateKbps) KBPS  \(player.local.sampleRateKHz) KHZ", size: 8, color: DefaultTheme.lcdTextDim)
                    } else {
                        LCDText(text: "SPOTIFY", size: 8, color: DefaultTheme.lcdTextDim)
                    }
                }
                .frame(width: 110, alignment: .leading)
                Rectangle().fill(DefaultTheme.lcdTextDim.opacity(0.4)).frame(width: 1)
                VStack(alignment: .leading, spacing: 4) {
                    MarqueeText(text: player.title.isEmpty ? "MacAmp \u{2013} no track loaded" : player.title)
                        .frame(height: 16)
                    HStack(spacing: 8) {
                        LCDText(text: player.artist ?? "", size: 11, color: DefaultTheme.lcdTextDim)
                        Spacer()
                        if player.source == .local {
                            LCDText(text: player.local.channelCount >= 2 ? "STEREO" : "MONO", size: 9, color: DefaultTheme.lcdTextDim)
                        }
                        statusBadge
                    }
                }
            }
        }
    }

    private var statusBadge: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(player.state == .playing ? DefaultTheme.lcdText : DefaultTheme.lcdTextDim)
                .frame(width: 6, height: 6)
                .shadow(color: player.state == .playing ? DefaultTheme.lcdText : .clear, radius: 4)
            LCDText(text: player.state == .playing ? "PLAYING" : (player.state == .paused ? "PAUSED" : "STOPPED"), size: 10, color: DefaultTheme.lcdTextDim)
        }
    }

    private var timeString: String {
        let t = isEditingSeek ? seekDragValue * player.duration : player.currentTime
        let total = Int(t.rounded())
        return String(format: "%02d:%02d", total / 60, total % 60)
    }

    private var seekSection: some View {
        ChassisSlider(
            value: Binding(
                get: {
                    if isEditingSeek { return seekDragValue }
                    guard player.duration > 0 else { return 0 }
                    return player.currentTime / player.duration
                },
                set: { newValue in
                    seekDragValue = newValue
                }
            ),
            accentFill: true,
            onEditingChanged: { editing in
                isEditingSeek = editing
                if !editing {
                    player.seek(to: seekDragValue * player.duration)
                }
            }
        )
        .frame(height: 16)
    }

    private var transportSection: some View {
        HStack(spacing: 6) {
            ChassisButton(systemImage: "backward.end.fill") { player.retreat() }
            ChassisButton(systemImage: player.state == .playing ? "pause.fill" : "play.fill", size: CGSize(width: 40, height: 30)) { player.togglePlayPause() }
            ChassisButton(systemImage: "stop.fill") { player.stop() }
            ChassisButton(systemImage: "forward.end.fill") { player.advance() }
            ChassisButton(systemImage: "tray.and.arrow.down.fill") { openFilePicker() }
        }
    }

    private var volumeBalanceSection: some View {
        VStack(alignment: .trailing, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "speaker.wave.2.fill").font(.system(size: 10)).foregroundStyle(.white.opacity(0.55))
                ChassisSlider(value: Binding(
                    get: { Double(player.volume) },
                    set: { player.volume = Float($0) }
                ), accentFill: true)
                .frame(width: 90, height: 14)
            }
            HStack(spacing: 6) {
                Text("L / R").font(.system(size: 9, weight: .bold)).foregroundStyle(.white.opacity(0.55))
                ChassisSlider(value: Binding(
                    get: { Double((player.balance + 1) / 2) },
                    set: { player.balance = Float($0 * 2 - 1) }
                ))
                .frame(width: 90, height: 14)
                .opacity(player.source == .local ? 1.0 : 0.4)
                .allowsHitTesting(player.source == .local)
                .help(player.source == .local ? "" : "Balance only applies to local file playback")
            }
        }
    }

    private var shuffleRepeatSection: some View {
        HStack(spacing: 6) {
            ChassisToggle(label: "S", isOn: Binding(
                get: { player.playlist.shuffle },
                set: { player.playlist.shuffle = $0 }
            ), size: CGSize(width: 24, height: 20))
            ChassisToggle(label: "R", isOn: Binding(
                get: { player.playlist.repeatMode != .off },
                set: { player.playlist.repeatMode = $0 ? .all : .off }
            ), size: CGSize(width: 24, height: 20))
        }
    }

    private func openFilePicker() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = []
        if panel.runModal() == .OK {
            player.playlist.addFiles(panel.urls)
            if player.playlist.currentIndex == nil {
                player.playlist.select(index: 0)
            }
        }
    }
}
