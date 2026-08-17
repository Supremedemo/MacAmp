import SwiftUI

/// Equalizer section embedded directly in the main chassis window.
struct EqualizerPanel: View {
    @EnvironmentObject var player: PlayerCoordinator

    private var isEnabled: Bool { player.source == .local }

    var body: some View {
        VStack(spacing: 12) {
            Rectangle().fill(DefaultTheme.bevelDark).frame(height: 1)
            HStack {
                Text("EQUALIZER")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .tracking(2)
                    .foregroundStyle(.white.opacity(0.8))
                if !isEnabled {
                    Text("— LOCAL FILES ONLY")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.orange)
                }
                Spacer()
                ChassisToggle(label: "ON", isOn: Binding(
                    get: { player.local.eqEnabled },
                    set: { player.local.eqEnabled = $0 }
                ), size: CGSize(width: 44, height: 22))
                Menu {
                    ForEach(EQPreset.builtIns) { preset in
                        Button(preset.name) { apply(preset) }
                    }
                } label: {
                    Text("PRESETS")
                        .font(.system(size: 10, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                }
                .menuStyle(.borderlessButton)
                .frame(width: 90)
            }

            HStack(alignment: .top, spacing: 0) {
                dbScale
                bandColumn(label: "PRE", gain: player.local.preampDB) { newGain in
                    player.local.preampDB = newGain
                }
                Rectangle().fill(DefaultTheme.bevelDark).frame(width: 1, height: 100).padding(.horizontal, 10)
                HStack(spacing: 10) {
                    ForEach(winampEQFrequencies.indices, id: \.self) { i in
                        bandColumn(label: frequencyLabel(winampEQFrequencies[i]), gain: player.local.bandGains[i]) { newGain in
                            player.local.setEQBand(i, gain: newGain)
                        }
                    }
                }
            }
        }
        .padding(EdgeInsets(top: 4, leading: 14, bottom: 14, trailing: 14))
        .opacity(isEnabled ? 1.0 : 0.45)
        .allowsHitTesting(isEnabled)
    }

    private var dbScale: some View {
        VStack {
            Text("+12").font(.system(size: 8, weight: .bold)).foregroundStyle(.white.opacity(0.4))
            Spacer()
            Text("0").font(.system(size: 8, weight: .bold)).foregroundStyle(.white.opacity(0.4))
            Spacer()
            Text("-12").font(.system(size: 8, weight: .bold)).foregroundStyle(.white.opacity(0.4))
        }
        .frame(height: 100)
        .padding(.trailing, 6)
        .offset(y: -12)
    }

    private func bandColumn(label: String, gain: Float, onChange: @escaping (Float) -> Void) -> some View {
        VStack(spacing: 6) {
            ChassisVerticalSlider(value: Binding(
                get: { Double(gain) / 24 + 0.5 },
                set: { newVal in onChange(Float((newVal - 0.5) * 24)) }
            ))
            .frame(width: 18, height: 100)
            Text(label)
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(.white.opacity(0.6))
        }
    }

    private func frequencyLabel(_ hz: Float) -> String {
        hz >= 1000 ? "\(Int(hz / 1000))K" : "\(Int(hz))"
    }

    private func apply(_ preset: EQPreset) {
        player.local.applyPreset(preset)
    }
}
