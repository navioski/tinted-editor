import Cocoa

class PixelView: NSView {
    override var isFlipped: Bool { true }
    var p: Palette { Theme.palette }

    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        needsDisplay = true
    }
}

// MARK: - button

final class PButton: PixelView {
    enum Kind { case normal, primary, danger, ghost }

    var title: String = "" { didSet { needsDisplay = true } }
    var hint: String? { didSet { needsDisplay = true } }
    var kind: Kind = .normal { didSet { needsDisplay = true } }
    var onClick: (() -> Void)?
    var isEnabled: Bool = true { didSet { needsDisplay = true } }

    private var hovering = false
    private var pressing = false
    private var step = 0
    private var timer: Timer?

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = false
    }
    required init?(coder: NSCoder) { fatalError() }

    func fittingWidth() -> CGFloat {
        var w: CGFloat = 20
        w += Draw.textSize(title).width
        if let h = hint { w += 6 + Draw.textSize(h).width }
        return max(40, ceil(w))
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: bounds,
                                       options: [.mouseEnteredAndExited, .activeInKeyWindow, .inVisibleRect],
                                       owner: self, userInfo: nil))
    }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: isEnabled ? .pointingHand : .arrow)
    }

    private func animate(to target: Int) {
        timer?.invalidate()
        let t = Timer(timeInterval: 0.083, repeats: true) { [weak self] tm in
            guard let self else { tm.invalidate(); return }
            if self.step == target { tm.invalidate(); self.timer = nil; return }
            self.step += self.step < target ? 1 : -1
            self.needsDisplay = true
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    override func mouseEntered(with event: NSEvent) {
        hovering = true
        animate(to: 4)
    }

    override func mouseExited(with event: NSEvent) {
        hovering = false
        animate(to: 0)
    }

    override func mouseDown(with event: NSEvent) {
        guard isEnabled else { return }
        pressing = true
        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        let inside = bounds.contains(convert(event.locationInWindow, from: nil))
        pressing = false
        needsDisplay = true
        if inside, isEnabled { onClick?() }
    }

    override func draw(_ dirtyRect: NSRect) {
        let r = bounds.insetBy(dx: 0.5, dy: 0.5)
        var edge = p.line
        var fill = p.surface

        switch kind {
        case .normal: break
        case .primary:
            fill = p.accent
            edge = p.accent
        case .danger:
            edge = p.bad
        case .ghost:
            fill = NSColor.clear
            edge = NSColor.clear
        }

        if isEnabled, step > 0, kind != .ghost {
            edge = Draw.dither(p.accent, level: step)
        }
        if !isEnabled { edge = p.line; fill = p.surface }

        if pressing, isEnabled { fill = Draw.dither(p.accent, level: 2) }
        Draw.box(r, edge: edge, fill: fill, glow: (kind == .primary) ? p.accent : nil)

        let dy: CGFloat = pressing ? 1 : 0
        let textColor: NSColor = {
            if !isEnabled { return p.inkMuted }
            switch kind {
            case .primary: return p.bg
            case .danger: return p.bad
            default: return (hovering ? p.inkStrong : p.ink)
            }
        }()

        if let hint {
            let tw = Draw.textSize(title).width
            let hw = Draw.textSize(hint).width
            let startX = r.midX - (tw + 6 + hw) / 2
            Draw.textCentered(title, in: NSRect(x: startX, y: r.minY + dy, width: tw, height: r.height),
                              color: textColor)
            Draw.textCentered(hint, in: NSRect(x: startX + tw + 6, y: r.minY + dy, width: hw, height: r.height),
                              color: p.inkMuted)
        } else {
            Draw.textCentered(title, in: NSRect(x: r.minX, y: r.minY + dy, width: r.width, height: r.height),
                              color: textColor, align: .center)
        }
    }
}

// MARK: - panel

final class PPanel: PixelView {
    var title: String? { didSet { needsDisplay = true } }
    var subtitle: String? { didSet { needsDisplay = true } }
    var right: String? { didSet { needsDisplay = true } }
    var rightColor: NSColor? { didSet { needsDisplay = true } }
    var fill: NSColor?

    var contentFrame: NSRect {
        let top: CGFloat = title == nil ? 9 : 34
        return NSRect(x: 9, y: top, width: bounds.width - 18, height: bounds.height - top - 9)
    }

    override func draw(_ dirtyRect: NSRect) {
        Draw.box(bounds.insetBy(dx: 0.5, dy: 0.5), edge: p.line, fill: fill ?? p.bg,
                 glow: p.glow ? p.lineHi : nil)
        guard let title else { return }
        let y: CGFloat = 8
        Draw.fillRect(NSRect(x: 9, y: y + 2, width: 3, height: 14), p.accent)
        let w = Draw.textSize(title).width
        Draw.text(title, NSPoint(x: 16, y: y + 3), color: p.inkStrong)
        var x = 16 + w + 6
        if let subtitle {
            let sw = Draw.textSize(subtitle).width
            Draw.text(subtitle, NSPoint(x: x, y: y + 3), color: p.accent2)
            x += sw + 10
        }
        var rightWidth: CGFloat = 8
        if let right {
            rightWidth = Draw.textSize(right).width + 8
            Draw.text(right, NSPoint(x: bounds.width - 9 - rightWidth + 4, y: y + 3),
                      color: rightColor ?? p.accent)
        }
        let spineRect = NSRect(x: x, y: y, width: max(0, bounds.width - 9 - rightWidth - x), height: 18)
        Draw.spine(in: spineRect, color: p.lineHi)
    }
}

// MARK: - tabs

final class PTabs: PixelView {
    struct Tab { var title: String; var hint: String? }
    var tabs: [Tab] = [] { didSet { needsDisplay = true } }
    var selected = 0 { didSet { needsDisplay = true } }
    var onSelect: ((Int) -> Void)?

    private var frames: [NSRect] = []

    override func draw(_ dirtyRect: NSRect) {
        Draw.hline(0, bounds.height - 1, bounds.width, p.line)
        frames.removeAll()
        var x: CGFloat = 0
        for (i, tab) in tabs.enumerated() {
            let tw = Draw.textSize(tab.title).width
            let hw = tab.hint.map { Draw.textSize($0).width + 6 } ?? 0
            let w = tw + hw + 24
            let fr = NSRect(x: x, y: 0, width: w, height: bounds.height - 1)
            frames.append(fr)
            let col = i == selected ? p.accent : p.inkMuted
            Draw.textCentered(tab.title, in: NSRect(x: x + 12, y: 0, width: tw, height: bounds.height - 2),
                              color: col)
            if let hint = tab.hint {
                Draw.textCentered(hint, in: NSRect(x: x + 12 + tw + 6, y: 0, width: hw, height: bounds.height - 2),
                                  color: i == selected ? p.accent2 : p.inkMuted)
            }
            if i == selected {
                Draw.fillRect(NSRect(x: x + 12, y: bounds.height - 4, width: tw + hw, height: 3), p.accent)
                Draw.fillRect(NSRect(x: x + 12, y: bounds.height - 4, width: tw + hw, height: 1), p.inkStrong)
            }
            x += w
        }
    }

    override func mouseDown(with event: NSEvent) {
        let pt = convert(event.locationInWindow, from: nil)
        for (i, f) in frames.enumerated() where f.contains(pt) {
            selected = i
            onSelect?(i)
        }
    }
}

// MARK: - list rows

final class PRowList: PixelView {
    struct Row {
        var title: String
        var detail: String?
        var indent: CGFloat = 0
    }
    var rows: [Row] = [] { didSet { needsDisplay = true } }
    var selected = -1 { didSet { needsDisplay = true } }
    var onSelect: ((Int) -> Void)?
    var rowHeight: CGFloat = 24
    var marker = true

    private var hover = -1
    private var tracking: NSTrackingArea?

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let tracking { removeTrackingArea(tracking) }
        let t = NSTrackingArea(rect: bounds, options: [.mouseMoved, .mouseEnteredAndExited, .activeInKeyWindow, .inVisibleRect],
                               owner: self, userInfo: nil)
        addTrackingArea(t)
        tracking = t
    }

    override func draw(_ dirtyRect: NSRect) {
        for (i, row) in rows.enumerated() {
            let y = CGFloat(i) * rowHeight
            guard y < bounds.height else { break }
            let fr = NSRect(x: 0, y: y, width: bounds.width, height: rowHeight)
            if i == selected {
                Draw.fillRect(fr, p.selection)
            } else if i == hover {
                Draw.fillRect(fr, p.surface)
            }
            if marker, i == selected {
                if p.motif == .heart {
                    let rows = ["#.#.#", "#####", "#####", ".###.", "..#.."]
                    let hx: CGFloat = 3, hy = y + 4
                    for (j, row) in rows.enumerated() {
                        for (k, ch) in row.enumerated() where ch == "#" {
                            Draw.fillRect(NSRect(x: hx + CGFloat(k), y: hy + CGFloat(j), width: 1, height: 1), p.accent)
                        }
                    }
                } else {
                    Draw.text(">", NSPoint(x: 4, y: y + 3), color: p.accent)
                }
            }
            let textColor = i == selected ? p.inkStrong : p.ink
            Draw.textCentered(row.title,
                              in: NSRect(x: 16 + row.indent, y: y, width: fr.width - 60, height: rowHeight),
                              color: textColor)
            if let detail = row.detail {
                let w = Draw.textSize(detail).width
                Draw.textCentered(detail, in: NSRect(x: fr.width - w - 8, y: y, width: w, height: rowHeight),
                                  color: p.inkMuted)
            }
        }
    }

    override func mouseMoved(with event: NSEvent) {
        let pt = convert(event.locationInWindow, from: nil)
        let i = Int(floor(pt.y / rowHeight))
        let next = (i >= 0 && i < rows.count) ? i : -1
        if next != hover { hover = next; needsDisplay = true }
    }

    override func mouseExited(with event: NSEvent) {
        hover = -1
        needsDisplay = true
    }

    override func mouseDown(with event: NSEvent) {
        let pt = convert(event.locationInWindow, from: nil)
        let i = Int(floor(pt.y / rowHeight))
        guard i >= 0, i < rows.count else { return }
        selected = i
        onSelect?(i)
    }
}

// MARK: - meter

final class PMeter: PixelView {
    var value: CGFloat = 0.62
    var label: String?

    override func draw(_ dirtyRect: NSRect) {
        let track = NSRect(x: 0, y: 0, width: bounds.width, height: 8)
        Draw.box(track.insetBy(dx: 0.5, dy: 0.5), edge: p.line, fill: nil)
        let w = floor((track.width - 4) * max(0, min(1, value)))
        if w > 0 {
            Draw.fillRect(NSRect(x: 2, y: 2, width: w, height: 4), p.accent)
        }
        if let label {
            let lw = Draw.textSize(label).width
            Draw.text(label, NSPoint(x: bounds.width - lw, y: 10), color: p.inkMuted)
        }
    }
}

final class PDimLabel: PixelView {
    var text = "" { didSet { needsDisplay = true } }
    override func draw(_ dirtyRect: NSRect) {
        Draw.textCentered(text, in: bounds, color: p.inkMuted)
    }
}

// MARK: - divider

final class PRule: PixelView {
    var dashed = false
    override func draw(_ dirtyRect: NSRect) {
        if dashed {
            var x: CGFloat = 0
            while x < bounds.width {
                Draw.fillRect(NSRect(x: x, y: 0, width: 4, height: 1), p.line)
                x += 8
            }
        } else {
            Draw.hline(0, 0, bounds.width, p.line)
        }
    }
}

// MARK: - confirm overlay

/// A modal card drawn in the same pixel language as the rest of the window.
/// Used instead of NSAlert so the app never shows a stock Aqua dialog.
final class ConfirmOverlay: NSView {
    private let card = PPanel()
    private let cancelBtn = PButton()
    private let okBtn = PButton()
    private let body1 = NSTextField(labelWithString: "")
    private let body2 = NSTextField(labelWithString: "")
    private var onResult: ((Bool) -> Void)?

    static let cardSize = NSSize(width: 460, height: 164)

    init(message: String, detail: String, ok: String, cancel: String, onResult: @escaping (Bool) -> Void) {
        super.init(frame: .zero)
        self.onResult = onResult

        card.title = "未保存的更改"
        card.subtitle = "UNSAVED"
        card.right = "[Esc]"
        card.fill = Theme.palette.surface
        card.frame = NSRect(x: 0, y: 0, width: Self.cardSize.width, height: Self.cardSize.height)
        addSubview(card)

        for (i, s) in [message, detail].enumerated() {
            let l = i == 0 ? body1 : body2
            l.stringValue = s
            l.font = Typo.font(12)
            l.textColor = i == 0 ? Theme.palette.ink : Theme.palette.inkSoft
            l.drawsBackground = false
            l.isBezeled = false
            l.isEditable = false
            l.isSelectable = false
            card.addSubview(l)
        }

        cancelBtn.title = cancel
        cancelBtn.hint = "[Esc]"
        cancelBtn.onClick = { [weak self] in self?.finish(false) }
        okBtn.title = ok
        okBtn.kind = .primary
        okBtn.hint = "[↵]"
        okBtn.onClick = { [weak self] in self?.finish(true) }
        card.addSubview(cancelBtn)
        card.addSubview(okBtn)
    }
    required init?(coder: NSCoder) { fatalError() }

    override var acceptsFirstResponder: Bool { true }
    override func becomeFirstResponder() -> Bool { true }

    override func keyDown(with event: NSEvent) {
        switch event.keyCode {
        case 53: finish(false)          // esc
        case 36, 76: finish(true)       // return / enter
        default: super.keyDown(with: event)
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        Theme.palette.bg.withAlphaComponent(0.86).setFill()
        bounds.fill()
    }

    func present(in host: NSView) {
        frame = host.bounds
        autoresizingMask = [.width, .height]
        host.addSubview(self, positioned: .above, relativeTo: nil)
        layout()
        window?.makeFirstResponder(self)
    }

    override func layout() {
        super.layout()
        if let sv = superview, frame != sv.bounds { frame = sv.bounds }
        let w = Self.cardSize.width, h = Self.cardSize.height
        card.frame = NSRect(x: round((bounds.width - w) / 2), y: round((bounds.height - h) / 2), width: w, height: h)
        let cw = card.bounds.width
        body1.frame = NSRect(x: 9, y: 44, width: cw - 18, height: 18)
        body2.frame = NSRect(x: 9, y: 66, width: cw - 18, height: 18)
        let okW: CGFloat = 124, cancelW: CGFloat = 96
        okBtn.frame = NSRect(x: cw - 9 - okW, y: 124, width: okW, height: 28)
        cancelBtn.frame = NSRect(x: cw - 9 - okW - 8 - cancelW, y: 124, width: cancelW, height: 28)
        needsDisplay = true
    }

    private func finish(_ ok: Bool) {
        removeFromSuperview()
        onResult?(ok)
        onResult = nil
    }
}


// MARK: - neon histogram

final class PHistogram: PixelView {
    var values: [CGFloat] = [] { didSet { needsDisplay = true } }

    override func draw(_ dirtyRect: NSRect) {
        Draw.fillRect(bounds, p.bg)
        let base: CGFloat = 3
        let maxH = bounds.height - 6
        let n = max(values.count, 1)
        let gap: CGFloat = 2
        let bw = max(2, floor((bounds.width - CGFloat(n - 1) * gap) / CGFloat(n)))
        for (i, v) in values.enumerated() {
            let x = CGFloat(i) * (bw + gap)
            let h = max(2, floor(maxH * min(max(v, 0), 1)))
            var y: CGFloat = 0
            while y < h {
                let f = y / maxH
                let col: NSColor = f < 0.55 ? p.accent : (f < 0.82 ? p.accent2 : p.inkStrong)
                if Int(y) % 4 != 3 {
                    Draw.fillRect(NSRect(x: x, y: base + y, width: bw, height: 1), col)
                }
                y += 1
            }
        }
        Draw.hline(0, 2, bounds.width, p.line)
    }
}
