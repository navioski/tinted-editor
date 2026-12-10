import Cocoa

enum Draw {

    // MARK: geometry

    /// A rectangle with 3-step pixel corners (like the CSS clip-path).
    static func stepped(_ r: NSRect, corner: CGFloat = 3) -> NSBezierPath {
        let x = r.minX, y = r.minY, w = r.width, h = r.height
        let c = corner
        let p = NSBezierPath()
        p.move(to: NSPoint(x: x + c, y: y))
        p.line(to: NSPoint(x: x + w - c, y: y))
        p.line(to: NSPoint(x: x + w - c, y: y + 1))
        p.line(to: NSPoint(x: x + w - 2, y: y + 1))
        p.line(to: NSPoint(x: x + w - 2, y: y + 2))
        p.line(to: NSPoint(x: x + w - 1, y: y + 2))
        p.line(to: NSPoint(x: x + w - 1, y: y + c))
        p.line(to: NSPoint(x: x + w, y: y + c))
        p.line(to: NSPoint(x: x + w, y: y + h - c))
        p.line(to: NSPoint(x: x + w - 1, y: y + h - c))
        p.line(to: NSPoint(x: x + w - 1, y: y + h - 2))
        p.line(to: NSPoint(x: x + w - 2, y: y + h - 2))
        p.line(to: NSPoint(x: x + w - 2, y: y + h - 1))
        p.line(to: NSPoint(x: x + w - c, y: y + h - 1))
        p.line(to: NSPoint(x: x + w - c, y: y + h))
        p.line(to: NSPoint(x: x + c, y: y + h))
        p.line(to: NSPoint(x: x + c, y: y + h - 1))
        p.line(to: NSPoint(x: x + 2, y: y + h - 1))
        p.line(to: NSPoint(x: x + 2, y: y + h - 2))
        p.line(to: NSPoint(x: x + 1, y: y + h - 2))
        p.line(to: NSPoint(x: x + 1, y: y + h - c))
        p.line(to: NSPoint(x: x, y: y + h - c))
        p.line(to: NSPoint(x: x, y: y + c))
        p.line(to: NSPoint(x: x + 1, y: y + c))
        p.line(to: NSPoint(x: x + 1, y: y + 2))
        p.line(to: NSPoint(x: x + 2, y: y + 2))
        p.line(to: NSPoint(x: x + 2, y: y + 1))
        p.line(to: NSPoint(x: x + c, y: y + 1))
        p.close()
        return p
    }

    /// 1px edge + optional fill, both with pixel corners.
    static func box(_ r: NSRect, edge: NSColor, fill: NSColor? = nil, width: CGFloat = 1, glow: NSColor? = nil) {
        let ctx = NSGraphicsContext.current
        let old = ctx?.shouldAntialias ?? true
        ctx?.shouldAntialias = false
        if let glow {
            let shadow = NSShadow()
            shadow.shadowBlurRadius = 5
            shadow.shadowColor = glow.withAlphaComponent(0.38)
            shadow.shadowOffset = .zero
            shadow.set()
        }

        if let fill {
            fill.setFill()
            stepped(r.insetBy(dx: 0, dy: 0)).fill()
        }
        if r.width > 1, r.height > 1, width > 0 {
            let ring = stepped(r)
            ring.append(stepped(r.insetBy(dx: width, dy: width)))
            ring.windingRule = .evenOdd
            edge.setFill()
            ring.fill()
        }
        ctx?.shouldAntialias = old
    }

    static func hline(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ color: NSColor) {
        fillRect(NSRect(x: x, y: y, width: w, height: 1), color)
    }

    static func vline(_ x: CGFloat, _ y: CGFloat, _ h: CGFloat, _ color: NSColor) {
        fillRect(NSRect(x: x, y: y, width: 1, height: h), color)
    }

    static func fillRect(_ r: NSRect, _ color: NSColor) {
        guard r.width > 0, r.height > 0 else { return }
        let ctx = NSGraphicsContext.current
        let old = ctx?.shouldAntialias ?? true
        ctx?.shouldAntialias = false
        color.setFill()
        r.fill()
        ctx?.shouldAntialias = old
    }

    // MARK: dither

    private static var ditherCache: [String: NSColor] = [:]

    /// 2x2 ordered dither as a tiling pattern. level 1..4 = 25/50/75/100 %.
    static func dither(_ color: NSColor, level: Int) -> NSColor {
        let lv = max(1, min(4, level))
        if lv == 4 { return color }
        let key = "\(color.hashValue)-\(lv)"
        if let c = ditherCache[key] { return c }

        let img = NSImage(size: NSSize(width: 2, height: 2))
        img.lockFocus()
        NSColor.clear.setFill()
        NSRect(x: 0, y: 0, width: 2, height: 2).fill()
        color.setFill()
        switch lv {
        case 1: NSRect(x: 0, y: 0, width: 1, height: 1).fill()
        case 2:
            NSRect(x: 0, y: 0, width: 1, height: 1).fill()
            NSRect(x: 1, y: 1, width: 1, height: 1).fill()
        default:
            NSRect(x: 0, y: 0, width: 1, height: 1).fill()
            NSRect(x: 1, y: 1, width: 1, height: 1).fill()
            NSRect(x: 1, y: 0, width: 1, height: 1).fill()
        }
        img.unlockFocus()
        let c = NSColor(patternImage: img)
        ditherCache[key] = c
        return c
    }

    // MARK: type

    static func attributes(size: CGFloat = 12,
                           color: NSColor,
                           line: CGFloat = 18,
                           align: NSTextAlignment = .left) -> [NSAttributedString.Key: Any] {
        let p = NSMutableParagraphStyle()
        p.minimumLineHeight = line
        p.maximumLineHeight = line
        p.alignment = align
        return [
            .font: Typo.font(size),
            .foregroundColor: color,
            .paragraphStyle: p,
            .kern: 0,
        ]
    }

    static func text(_ s: String, _ p: NSPoint, font: NSFont = Typo.body,
                     color: NSColor, line: CGFloat = 18) {
        let attrs = attributes(size: font.pointSize, color: color, line: line)
        (s as NSString).draw(at: p, withAttributes: attrs)
    }

    static func textSize(_ s: String, font: NSFont = Typo.body) -> NSSize {
        (s as NSString).size(withAttributes: [.font: font])
    }

    /// Vertically centred single line inside a rect.
    static func textCentered(_ s: String, in r: NSRect, font: NSFont = Typo.body,
                             color: NSColor, align: NSTextAlignment = .left,
                             inset: CGFloat = 0) {
        let h = textSize(s, font: font).height
        let y = r.minY + floor((r.height - h) / 2)
        let attrs = attributes(size: font.pointSize, color: color, line: max(12, h), align: align)
        let rect = NSRect(x: r.minX + inset, y: y, width: max(0, r.width - inset * 2), height: h)
        (s as NSString).draw(in: rect, withAttributes: attrs)
    }

    /// 48px dotted lead-in + an 8x5 tick, repeating every 56px.
    static func spine(in r: NSRect, color: NSColor) {
        guard r.width > 8 else { return }
        let mid = floor(r.midY)
        var x = r.minX
        while x < r.maxX - 2 {
            var i: CGFloat = 0
            while i < 48 && x + i < r.maxX - 8 {
                fillRect(NSRect(x: x + i, y: mid, width: 1, height: 1), color)
                i += 2
            }
            let tickX = x + 48
            if tickX + 8 <= r.maxX {
                fillRect(NSRect(x: tickX, y: mid - 2, width: 8, height: 5), color)
            }
            x += 56
        }
    }
}
