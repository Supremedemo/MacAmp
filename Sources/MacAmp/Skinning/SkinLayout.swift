import Foundation

/// Pixel geometry of the classic Winamp main-window skin sprite sheets.
/// These coordinates are part of the public, de-facto Winamp skin file
/// format (documented across many open-source skin tools) — interoperability
/// data, not the copyrighted bitmap art itself. Actual .wsz bitmaps are
/// supplied by the user, never bundled with MacAmp.
enum SkinLayout {
    struct Rect { let x: Int, y: Int, w: Int, h: Int }

    // MARK: main.bmp
    static let mainBackground = Rect(x: 0, y: 0, w: 275, h: 116)

    // MARK: cbuttons.bmp (previous, play, pause, stop, next, eject) — each button has normal/pressed pair
    static let btnPrevious = Rect(x: 0, y: 0, w: 23, h: 18)
    static let btnPlay = Rect(x: 23, y: 0, w: 23, h: 18)
    static let btnPause = Rect(x: 46, y: 0, w: 23, h: 18)
    static let btnStop = Rect(x: 69, y: 0, w: 23, h: 18)
    static let btnNext = Rect(x: 92, y: 0, w: 22, h: 18)
    static let btnEject = Rect(x: 114, y: 0, w: 22, h: 16)

    // MARK: titlebar.bmp
    static let titlebarActive = Rect(x: 27, y: 0, w: 275, h: 14)
    static let titlebarInactive = Rect(x: 27, y: 15, w: 275, h: 14)

    // MARK: numbers.bmp — digits 0-9 (each 9x13) then a blank + minus
    static func digit(_ n: Int) -> Rect { Rect(x: (n % 10) * 9, y: 0, w: 9, h: 13) }

    // MARK: posbar.bmp (seek bar) & volume.bmp / balance.bmp thumb positions
    static let posBarBackground = Rect(x: 0, y: 0, w: 248, h: 10)
    static let posBarThumb = Rect(x: 248, y: 0, w: 29, h: 10)
    static let volumeBackground = Rect(x: 0, y: 0, w: 68, h: 13)
    static let volumeThumb = Rect(x: 15, y: 422, w: 14, h: 11)
    static let balanceBackground = Rect(x: 9, y: 0, w: 38, h: 13)
    static let balanceThumb = Rect(x: 15, y: 422, w: 14, h: 11)
}
