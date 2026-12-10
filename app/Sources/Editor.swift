import Cocoa

/// NSTextView that draws glyphs with antialiasing off, so the pixel font stays hard edged.
final class EditorTextView: NSTextView {
    override func draw(_ dirtyRect: NSRect) {
        NSGraphicsContext.current?.shouldAntialias = false
        super.draw(dirtyRect)
    }

    /// Always paste plain text: the document's colours come from the highlighter.
    override func paste(_ sender: Any?) {
        guard let s = NSPasteboard.general.string(forType: .string) else { return }
        insertText(s, replacementRange: selectedRange())
    }
}

final class EditorController: NSObject, NSTextViewDelegate {
    let scroll = NSScrollView()
    let textView = EditorTextView()
    var onChange: ((String) -> Void)?

    private var highlighting = false

    override init() {
        super.init()
        configure()
    }

    private func configure() {
        let p = Theme.palette

        scroll.drawsBackground = false
        scroll.borderType = .noBorder
        scroll.hasVerticalScroller = true
        scroll.hasHorizontalScroller = false
        scroll.autohidesScrollers = true
        scroll.scrollerStyle = .overlay
        scroll.verticalScrollElasticity = .allowed

        textView.isRichText = true
        textView.importsGraphics = false
        textView.allowsUndo = true
        textView.isEditable = true
        textView.isSelectable = true
        textView.drawsBackground = false
        textView.backgroundColor = .clear
        textView.insertionPointColor = p.accent
        textView.selectedTextAttributes = [.backgroundColor: p.selection as NSColor]
        textView.textContainerInset = NSSize(width: 10, height: 10)
        textView.textContainer?.lineFragmentPadding = 0
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.containerSize = NSSize(width: 0, height: CGFloat.greatestFiniteMagnitude)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.font = Typo.body
        textView.usesFindBar = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.isContinuousSpellCheckingEnabled = false
        textView.isGrammarCheckingEnabled = false
        textView.smartInsertDeleteEnabled = false
        textView.usesAdaptiveColorMappingForDarkAppearance = false
        textView.delegate = self

        scroll.documentView = textView
    }

    func setText(_ s: String) {
        textView.string = s
        highlight()
        textView.setSelectedRange(NSRange(location: 0, length: 0))
        textView.scrollToBeginningOfDocument(nil)
    }

    func textDidChange(_ notification: Notification) {
        guard !highlighting else { return }
        highlight()
        onChange?(textView.string)
    }

    func applyTheme() {
        let p = Theme.palette
        textView.insertionPointColor = p.accent
        textView.selectedTextAttributes = [.backgroundColor: p.selection]
        highlight()
    }

    // MARK: markdown highlighting

    func highlight() {
        guard let ts = textView.textStorage else { return }
        let p = Theme.palette
        let ns = ts.string as NSString
        highlighting = true
        textView.undoManager?.disableUndoRegistration()

        ts.beginEditing()
        let full = NSRange(location: 0, length: ns.length)
        ts.setAttributes([.font: Typo.body,
                          .foregroundColor: p.ink,
                          .paragraphStyle: Typo.paragraph()], range: full)

        var loc = 0
        var inCode = false
        let dim = p.inkMuted

        while loc < ns.length {
            var lineEnd = 0
            var contentsEnd = 0
            ns.getLineStart(nil, end: &lineEnd, contentsEnd: &contentsEnd,
                            for: NSRange(location: loc, length: 0))
            let lineRange = NSRange(location: loc, length: max(0, contentsEnd - loc))
            let line = ns.substring(with: lineRange)
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            if trimmed.hasPrefix("```") {
                inCode.toggle()
                ts.addAttribute(.foregroundColor, value: dim, range: lineRange)
                loc = lineEnd
                if lineEnd == 0 { break }
                continue
            }
            if inCode {
                ts.addAttribute(.foregroundColor, value: p.c(3), range: lineRange)
                ts.addAttribute(.backgroundColor, value: p.surface, range: lineRange)
                loc = lineEnd
                if lineEnd == 0 { break }
                continue
            }

            // headings
            if let m = line.range(of: "^(#{1,6})(\\s+)(.*)$", options: .regularExpression) {
                let raw = String(line[m])
                let hashes = raw.prefix { $0 == "#" }.count
                let isH1 = hashes == 1
                var attrs: [NSAttributedString.Key: Any] = [:]
                attrs[.foregroundColor] = p.c(min(hashes - 1, 2))
                if isH1 {
                    attrs[.font] = Typo.font(24)
                    attrs[.paragraphStyle] = Typo.paragraph(line: 30)
                }
                if !attrs.isEmpty {
                    ts.addAttributes(attrs, range: lineRange)
                }
                if let hashRange = line.range(of: "^#{1,6}\\s+", options: .regularExpression) {
                    let hr = NSRange(hashRange, in: line)
                    ts.addAttribute(.foregroundColor, value: dim,
                                    range: NSRange(location: loc + hr.location, length: hr.length))
                }
            } else if trimmed == "---" || trimmed == "***" || trimmed == "___" {
                ts.addAttribute(.foregroundColor, value: dim, range: lineRange)
            } else if trimmed.hasPrefix(">") {
                ts.addAttribute(.foregroundColor, value: p.inkSoft, range: lineRange)
                ts.addAttribute(.foregroundColor, value: dim,
                                range: NSRange(location: loc, length: 1))
            } else if let lm = line.range(of: "^\\s*([-*+]|\\d+\\.)\\s", options: .regularExpression) {
                let lr = NSRange(lm, in: line)
                ts.addAttribute(.foregroundColor, value: p.c(3),
                                range: NSRange(location: loc + lr.location, length: lr.length))
            }

            applyInline(in: ts, line: line, lineStart: loc, palette: p)
            loc = lineEnd
            if lineEnd == 0 { break }
        }

        ts.endEditing()
        textView.undoManager?.enableUndoRegistration()
        highlighting = false
    }

    private func applyInline(in ts: NSTextStorage, line: String, lineStart: Int, palette p: Palette) {
        guard !line.isEmpty else { return }
        let ns = line as NSString

        func add(_ pat: String, _ body: (NSRange) -> Void) {
            guard let re = try? NSRegularExpression(pattern: pat) else { return }
            for m in re.matches(in: line, range: NSRange(location: 0, length: ns.length)) {
                body(m.range)
            }
        }

        // inline code
        add("`([^`\\n]+)`") { r in
            ts.addAttribute(.foregroundColor, value: p.c(3),
                            range: NSRange(location: lineStart + r.location, length: r.length))
            ts.addAttribute(.backgroundColor, value: p.c(3).withAlphaComponent(0.14),
                            range: NSRange(location: lineStart + r.location, length: r.length))
        }
        // bold
        add("\\*\\*([^*\\n]+)\\*\\*") { r in
            let inner = NSRange(location: lineStart + r.location + 2, length: max(0, r.length - 4))
            ts.addAttribute(.foregroundColor, value: p.inkStrong, range: inner)
            for (a, b) in [(0, 2), (r.length - 2, 2)] {
                ts.addAttribute(.foregroundColor, value: p.inkMuted,
                                range: NSRange(location: lineStart + r.location + a, length: b))
            }
        }
        // italic
        add("(?<!\\*)\\*([^*\\n]+)\\*(?!\\*)") { r in
            let inner = NSRange(location: lineStart + r.location + 1, length: max(0, r.length - 2))
            ts.addAttribute(.foregroundColor, value: p.inkSoft, range: inner)
            for (a, b) in [(0, 1), (r.length - 1, 1)] {
                ts.addAttribute(.foregroundColor, value: p.inkMuted,
                                range: NSRange(location: lineStart + r.location + a, length: b))
            }
        }
        // link
        add("\\[([^\\]\\n]+)\\]\\(([^)\\n]+)\\)") { r in
            ts.addAttribute(.foregroundColor, value: p.c(1), range: NSRange(location: lineStart + r.location, length: r.length))
            ts.addAttribute(.underlineStyle, value: 0, range: NSRange(location: lineStart + r.location, length: r.length))
        }
    }
}

/// Read-only renderer used by the preview tab.
final class PreviewController {
    let scroll = NSScrollView()
    let textView = EditorTextView()

    init() {
        scroll.drawsBackground = false
        scroll.borderType = .noBorder
        scroll.hasVerticalScroller = true
        scroll.scrollerStyle = .overlay

        textView.isEditable = false
        textView.isSelectable = true
        textView.drawsBackground = false
        textView.backgroundColor = .clear
        textView.textContainerInset = NSSize(width: 10, height: 10)
        textView.textContainer?.lineFragmentPadding = 0
        textView.textContainer?.widthTracksTextView = true
        textView.isVerticallyResizable = true
        textView.autoresizingMask = [.width]
        textView.usesAdaptiveColorMappingForDarkAppearance = false
        scroll.documentView = textView
    }

    func render(_ source: String) {
        let p = Theme.palette
        textView.textStorage?.setAttributedString(Md.render(source, palette: p))
    }
}
