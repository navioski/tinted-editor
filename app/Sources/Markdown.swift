import Cocoa

enum Md {
    // MARK: model

    struct Heading {
        let level: Int
        let text: String
        let location: Int
    }

    struct Stats {
        var chars = 0
        var charsNoSpace = 0
        var words = 0
        var lines = 0
        var minutes = 1
    }

    // MARK: outline

    static func headings(_ s: String) -> [Heading] {
        var out: [Heading] = []
        let ns = s as NSString
        var loc = 0
        while loc < ns.length {
            var lineEnd = 0
            var contentsEnd = 0
            ns.getLineStart(nil, end: &lineEnd, contentsEnd: &contentsEnd, for: NSRange(location: loc, length: 0))
            let line = ns.substring(with: NSRange(location: loc, length: contentsEnd - loc))
            if let m = line.range(of: "^(#{1,6})\\s+(.+)$", options: .regularExpression) {
                let raw = String(line[m])
                let hashes = raw.prefix { $0 == "#" }.count
                var title = raw.dropFirst(hashes).trimmingCharacters(in: .whitespaces)
                if title.hasSuffix("#") { title = title.trimmingCharacters(in: CharacterSet(charactersIn: "# ")) }
                out.append(Heading(level: hashes, text: title, location: loc))
            }
            loc = lineEnd
            if lineEnd == 0 { break }
        }
        return out
    }

    // MARK: stats

    static func stats(_ s: String) -> Stats {
        var st = Stats()
        st.chars = s.count
        st.charsNoSpace = s.filter { !$0.isWhitespace }.count
        st.lines = s.isEmpty ? 0 : s.components(separatedBy: "\n").count

        var latin = 0
        var cjk = 0
        var inWord = false
        for ch in s.unicodeScalars {
            let v = ch.value
            let isCJK = (0x4E00...0x9FFF).contains(v) || (0x3400...0x4DBF).contains(v)
                || (0x3040...0x30FF).contains(v) || (0xAC00...0xD7AF).contains(v)
            if isCJK {
                cjk += 1
                inWord = false
            } else if CharacterSet.alphanumerics.contains(ch) {
                if !inWord { latin += 1; inWord = true }
            } else {
                inWord = false
            }
        }
        st.words = cjk + latin
        st.minutes = max(1, Int(ceil(Double(cjk) / 300.0 + Double(latin) / 220.0)))
        return st
    }

    // MARK: inline formatting for the preview

    private static func inline(_ s: String, base: NSColor, accent: NSColor, accent2: NSColor,
                               strong: NSColor, muted: NSColor) -> NSAttributedString {
        let out = NSMutableAttributedString(string: s, attributes: Draw.attributes(color: base))
        let patterns: [(String, NSColor, Bool)] = [
            ("`([^`]+)`", accent2, true),
            ("\\*\\*([^*]+)\\*\\*", accent, false),
            ("(?<!\\*)\\*([^*]+)\\*(?!\\*)", muted, false),
            ("\\[([^\\]]+)\\]\\(([^)]+)\\)", accent, false),
        ]
        for (pat, color, mono) in patterns {
            guard let re = try? NSRegularExpression(pattern: pat) else { continue }
            let ns = out.string as NSString
            for m in re.matches(in: out.string, range: NSRange(location: 0, length: ns.length)).reversed() {
                let full = m.range
                let inner = m.numberOfRanges > 1 ? m.range(at: 1) : full
                let text = ns.substring(with: inner)
                var attrs = Draw.attributes(size: 12, color: color)
                if mono { attrs[.backgroundColor] = accent2.withAlphaComponent(0.12) }
                let replacement = NSMutableAttributedString(string: text, attributes: attrs)
                out.replaceCharacters(in: full, with: replacement)
                _ = muted
            }
        }
        return out
    }

    // MARK: preview rendering

    static func render(_ source: String, palette p: Palette) -> NSAttributedString {
        let out = NSMutableAttributedString()
        let lines = source.components(separatedBy: "\n")
        var inCode = false
        var codeBuffer: [String] = []

        func append(_ a: NSAttributedString) { out.append(a) }

        func blankLine(_ h: CGFloat = 6) {
            append(NSAttributedString(string: "\n", attributes: Draw.attributes(color: p.ink, line: h)))
        }

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("```") {
                if inCode {
                    let text = codeBuffer.map { "  " + $0 }.joined(separator: "\n")
                    var attrs = Draw.attributes(color: p.c(3), line: 18)
                    attrs[.backgroundColor] = p.surface
                    let pp = NSMutableParagraphStyle()
                    pp.minimumLineHeight = 18
                    pp.maximumLineHeight = 18
                    pp.paragraphSpacingBefore = 6
                    pp.paragraphSpacing = 6
                    attrs[.paragraphStyle] = pp
                    append(NSAttributedString(string: text + "\n", attributes: attrs))
                    codeBuffer.removeAll()
                }
                inCode.toggle()
                continue
            }
            if inCode { codeBuffer.append(line); continue }

            if trimmed.isEmpty {
                blankLine()
                continue
            }
            if let m = line.range(of: "^(#{1,6})\\s+(.*)$", options: .regularExpression) {
                let raw = String(line[m])
                let level = raw.prefix { $0 == "#" }.count
                let title = raw.dropFirst(level).trimmingCharacters(in: .whitespaces)
                if level == 1 {
                    var attrs = Draw.attributes(size: 24, color: p.c(0), line: 30)
                    let pp = Typo.paragraph(line: 30)
                    pp.paragraphSpacingBefore = 10
                    pp.paragraphSpacing = 4
                    attrs[.paragraphStyle] = pp
                    append(NSAttributedString(string: title + "\n", attributes: attrs))
                } else if level == 2 {
                    var attrs = Draw.attributes(size: 12, color: p.c(1), line: 20)
                    let pp = Typo.paragraph(line: 20)
                    pp.paragraphSpacingBefore = 12
                    attrs[.paragraphStyle] = pp
                    append(NSAttributedString(string: title + "\n", attributes: attrs))
                    append(NSAttributedString(string: String(repeating: "─", count: 48) + "\n",
                                              attributes: Draw.attributes(color: p.line)))
                } else {
                    var attrs = Draw.attributes(size: 12, color: p.c(2), line: 20)
                    let pp = Typo.paragraph(line: 20)
                    pp.paragraphSpacingBefore = 10
                    attrs[.paragraphStyle] = pp
                    append(NSAttributedString(string: title + "\n", attributes: attrs))
                }
                continue
            }
            if trimmed == "---" || trimmed == "***" {
                append(NSAttributedString(string: String(repeating: "-", count: 32) + "\n",
                                          attributes: Draw.attributes(color: p.lineHi)))
                continue
            }
            if trimmed.hasPrefix(">") {
                let text = String(trimmed.dropFirst()).trimmingCharacters(in: .whitespaces)
                var attrs = Draw.attributes(color: p.inkSoft)
                let pp = NSMutableParagraphStyle()
                pp.minimumLineHeight = 18
                pp.maximumLineHeight = 18
                pp.headIndent = 14
                attrs[.paragraphStyle] = pp
                append(NSAttributedString(string: "│ " + text + "\n", attributes: attrs))
                continue
            }
            if let m = line.range(of: "^(\\s*)([-*+]|\\d+\\.)\\s+", options: .regularExpression) {
                let raw = String(line[m])
                let prefix = raw.contains(".") ? raw : "· "
                let body = String(line[m.upperBound...])
                let marker = NSAttributedString(string: prefix, attributes: Draw.attributes(color: p.c(1)))
                let rest = NSMutableAttributedString(attributedString:
                    inline(body, base: p.ink, accent: p.c(1), accent2: p.c(3),
                           strong: p.inkStrong, muted: p.inkMuted))
                let pp = NSMutableParagraphStyle()
                pp.minimumLineHeight = 18
                pp.maximumLineHeight = 18
                pp.headIndent = 14
                rest.addAttribute(.paragraphStyle, value: pp,
                                  range: NSRange(location: 0, length: rest.length))
                append(marker)
                append(rest)
                append(NSAttributedString(string: "\n", attributes: Draw.attributes(color: p.ink)))
                continue
            }
            append(inline(line, base: p.ink, accent: p.c(1), accent2: p.c(3),
                          strong: p.inkStrong, muted: p.inkMuted))
            append(NSAttributedString(string: "\n", attributes: Draw.attributes(color: p.ink)))
        }
        if inCode, !codeBuffer.isEmpty {
            var attrs = Draw.attributes(color: p.c(3), line: 18)
            attrs[.backgroundColor] = p.surface
            append(NSAttributedString(string: codeBuffer.joined(separator: "\n"), attributes: attrs))
        }
        return out
    }
}
