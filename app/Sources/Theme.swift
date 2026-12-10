import Cocoa

// MARK: - colors

extension NSColor {
    convenience init(rgb: UInt32, alpha: CGFloat = 1) {
        self.init(srgbRed: CGFloat((rgb >> 16) & 0xFF) / 255.0,
                  green: CGFloat((rgb >> 8) & 0xFF) / 255.0,
                  blue: CGFloat(rgb & 0xFF) / 255.0,
                  alpha: alpha)
    }
}

enum Motif { case checker, heart }

struct Palette {
    let key: String
    let label: String
    let bg: NSColor
    let surface: NSColor
    let line: NSColor
    let lineHi: NSColor
    let ink: NSColor
    let inkSoft: NSColor
    let inkMuted: NSColor
    let inkStrong: NSColor
    let accent: NSColor
    let accent2: NSColor
    let bad: NSColor
    var motif: Motif = .checker
    /// Draw a soft bloom around 1px borders (neon themes only).
    var glow: Bool = false
    /// Extra text colours: 0 H1, 1 H2, 2 H3, 3 inline code.
    var colors: [NSColor] = []

    func c(_ i: Int) -> NSColor {
        if i < colors.count { return colors[i] }
        return i % 2 == 0 ? accent : accent2
    }

    var accentSoft: NSColor { accent.withAlphaComponent(0.12) }
    var selection: NSColor { accent.withAlphaComponent(0.18) }
}

enum Theme {
    static let all: [Palette] = [
        Palette(key: "paper", label: "Paper",
                bg: NSColor(rgb: 0xE8E3D5), surface: NSColor(rgb: 0xF4EFE2),
                line: NSColor(rgb: 0xB9B19C), lineHi: NSColor(rgb: 0x9A9179),
                ink: NSColor(rgb: 0x2B2721), inkSoft: NSColor(rgb: 0x4A443A),
                inkMuted: NSColor(rgb: 0x7D7466), inkStrong: NSColor(rgb: 0x14110D),
                accent: NSColor(rgb: 0xB8323F), accent2: NSColor(rgb: 0x7D1F28), bad: NSColor(rgb: 0xB8323F)),
        Palette(key: "sakura", label: "Sakura",
                bg: NSColor(rgb: 0xFFFCFD), surface: NSColor(rgb: 0xFFF2F7),
                line: NSColor(rgb: 0xF0D6E1), lineHi: NSColor(rgb: 0xDCA8BF),
                ink: NSColor(rgb: 0x3B2A31), inkSoft: NSColor(rgb: 0x6A5560),
                inkMuted: NSColor(rgb: 0xA08C96), inkStrong: NSColor(rgb: 0x1F1218),
                accent: NSColor(rgb: 0xE23E86), accent2: NSColor(rgb: 0x8E5BC8), bad: NSColor(rgb: 0xC42A4E),
                motif: .heart,
                colors: [NSColor(rgb: 0xE23E86), NSColor(rgb: 0x8E5BC8),
                         NSColor(rgb: 0xC2457A), NSColor(rgb: 0x6D4AA8)]),
        Palette(key: "nintendo", label: "Nintendo",
                bg: NSColor(rgb: 0xFFFFFF), surface: NSColor(rgb: 0xF4F4F4),
                line: NSColor(rgb: 0xE2E2E2), lineHi: NSColor(rgb: 0xC6C6C6),
                ink: NSColor(rgb: 0x1A1A1A), inkSoft: NSColor(rgb: 0x4A4A4A),
                inkMuted: NSColor(rgb: 0x8A8A8A), inkStrong: NSColor(rgb: 0x000000),
                accent: NSColor(rgb: 0xE60012), accent2: NSColor(rgb: 0x0B6ED6), bad: NSColor(rgb: 0xD32F2F),
                colors: [NSColor(rgb: 0xE60012), NSColor(rgb: 0x0B6ED6),
                         NSColor(rgb: 0x6A3FA0), NSColor(rgb: 0x0A7A3D)]),
        Palette(key: "imessage", label: "iMessage",
                bg: NSColor(rgb: 0xF2F2F7), surface: NSColor(rgb: 0xFFFFFF),
                line: NSColor(rgb: 0xD8D8DE), lineHi: NSColor(rgb: 0xB9B9C2),
                ink: NSColor(rgb: 0x1C1C1E), inkSoft: NSColor(rgb: 0x48484A),
                inkMuted: NSColor(rgb: 0x8E8E93), inkStrong: NSColor(rgb: 0x000000),
                accent: NSColor(rgb: 0x007AFF), accent2: NSColor(rgb: 0x8E44C8), bad: NSColor(rgb: 0xFF3B30),
                colors: [NSColor(rgb: 0x0B6BD6), NSColor(rgb: 0x8E44C8),
                         NSColor(rgb: 0x1E8E3E), NSColor(rgb: 0xC25E00)]),
        Palette(key: "miner", label: "Miner",
                bg: NSColor(rgb: 0x000000), surface: NSColor(rgb: 0x1B1B1B),
                line: NSColor(rgb: 0x383432), lineHi: NSColor(rgb: 0x594B47),
                ink: NSColor(rgb: 0xD3C8B9), inkSoft: NSColor(rgb: 0xA99F91),
                inkMuted: NSColor(rgb: 0x7E7568), inkStrong: NSColor(rgb: 0xECE5DD),
                accent: NSColor(rgb: 0xFFC982), accent2: NSColor(rgb: 0xA7804C), bad: NSColor(rgb: 0xE0614F)),
        Palette(key: "byzantine", label: "Byzantine",
                bg: NSColor(rgb: 0x170612), surface: NSColor(rgb: 0x241021),
                line: NSColor(rgb: 0x4C2144), lineHi: NSColor(rgb: 0x6E3264),
                ink: NSColor(rgb: 0xE6D8B8), inkSoft: NSColor(rgb: 0xC9B48F),
                inkMuted: NSColor(rgb: 0x957D8C), inkStrong: NSColor(rgb: 0xF8EFD9),
                accent: NSColor(rgb: 0xF2C75C), accent2: NSColor(rgb: 0xA9853A), bad: NSColor(rgb: 0xE8505B)),
        Palette(key: "gameboy", label: "GameBoy",
                bg: NSColor(rgb: 0x181818), surface: NSColor(rgb: 0x23261C),
                line: NSColor(rgb: 0x4A5138), lineHi: NSColor(rgb: 0x6A7350),
                ink: NSColor(rgb: 0xC5CAA4), inkSoft: NSColor(rgb: 0xA8AD8A),
                inkMuted: NSColor(rgb: 0x8C926B), inkStrong: NSColor(rgb: 0xE6EBC6),
                accent: NSColor(rgb: 0xDCFF7D), accent2: NSColor(rgb: 0x8C926B), bad: NSColor(rgb: 0xE0705C)),
        Palette(key: "neon", label: "Neon",
                bg: NSColor(rgb: 0x0B0518), surface: NSColor(rgb: 0x140A26),
                line: NSColor(rgb: 0x35114D), lineHi: NSColor(rgb: 0xFF2BD6),
                ink: NSColor(rgb: 0xE6DBFF), inkSoft: NSColor(rgb: 0xB9A3E8),
                inkMuted: NSColor(rgb: 0x7E66B0), inkStrong: NSColor(rgb: 0xFFFFFF),
                accent: NSColor(rgb: 0xFF2BD6), accent2: NSColor(rgb: 0x22D3EE), bad: NSColor(rgb: 0xFF3B5C),
                glow: true,
                colors: [NSColor(rgb: 0xFF2BD6), NSColor(rgb: 0x22D3EE),
                         NSColor(rgb: 0xFFCC33), NSColor(rgb: 0xA78BFA)]),
    ]

    static let changed = Notification.Name("PixelWriterThemeChanged")

    static var currentKey: String {
        get { UserDefaults.standard.string(forKey: "pixelwriter.theme") ?? "paper" }
        set { UserDefaults.standard.set(newValue, forKey: "pixelwriter.theme") }
    }

    static var palette: Palette {
        all.first { $0.key == currentKey } ?? all[0]
    }

    static func select(_ key: String) {
        guard currentKey != key else { return }
        currentKey = key
        NotificationCenter.default.post(name: changed, object: nil)
    }
}

// MARK: - font

enum Typo {
    static let psName = "Fusion-Pixel-12px-Prop-zh-Hans-Regular"
    static let lineHeight: CGFloat = 18

    private static var registered = false

    static func registerFont() {
        guard !registered else { return }
        registered = true
        guard let url = Bundle.main.url(forResource: "fusion-pixel-12px-proportional-zh_hans",
                                        withExtension: "ttf") else { return }
        var error: Unmanaged<CFError>?
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)
    }

    static func font(_ size: CGFloat) -> NSFont {
        registerFont()
        return NSFont(name: psName, size: size) ?? NSFont.monospacedSystemFont(ofSize: size, weight: .regular)
    }

    static let body = font(12)
    static let title = font(24)

    static func paragraph(line: CGFloat = 18) -> NSMutableParagraphStyle {
        let p = NSMutableParagraphStyle()
        p.minimumLineHeight = line
        p.maximumLineHeight = line
        p.lineBreakMode = .byWordWrapping
        return p
    }
}
