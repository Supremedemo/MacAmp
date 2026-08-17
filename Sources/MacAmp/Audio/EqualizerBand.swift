import Foundation

/// Classic Winamp 10-band EQ center frequencies (Hz).
let winampEQFrequencies: [Float] = [60, 170, 310, 600, 1000, 3000, 6000, 12000, 14000, 16000]

struct EQPreset: Identifiable, Codable, Equatable {
    var id: String { name }
    var name: String
    var preamp: Float
    var bands: [Float] // -12...12 dB, matches winampEQFrequencies order

    static let flat = EQPreset(name: "Flat", preamp: 0, bands: Array(repeating: 0, count: 10))
    static let rock = EQPreset(name: "Rock", preamp: 2, bands: [4, 3, -2, -4, -2, 2, 5, 6, 6, 6])
    static let pop = EQPreset(name: "Pop", preamp: 1, bands: [-1, 2, 4, 4, 2, -1, -2, -2, -1, -1])
    static let jazz = EQPreset(name: "Jazz", preamp: 1, bands: [3, 2, 1, 2, -2, -2, 0, 2, 3, 4])
    static let bassBoost = EQPreset(name: "Bass Boost", preamp: 3, bands: [8, 6, 4, 2, 0, 0, 0, 0, 0, 0])

    static let builtIns: [EQPreset] = [.flat, .rock, .pop, .jazz, .bassBoost]
}
