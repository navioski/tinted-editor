import Cocoa
import UniformTypeIdentifiers

// MARK: - chrome views

final class PTitleBar: PixelView {
    var file = "Untitled.md"
    var dirty = false
    var meta = "v0.1 · 12PX"

    override func draw(_ dirtyRect: NSRect) {
        Draw.fillRect(bounds, p.bg)
        Draw.hline(0, bounds.height - 1, bounds.width, p.line)

        // mark: checker grid, or a pixel heart for the cute theme
        let x: CGFloat = 14, y: CGFloat = 8
        if p.motif == .heart {
            let rows = [".##.##.", "#######", "#######", ".#####.", "..###..", "...#..."]
            let s: CGFloat = 2
            for (j, row) in rows.enumerated() {
                for (i, ch) in row.enumerated() where ch == "#" {
                    Draw.fillRect(NSRect(x: x + CGFloat(i) * s, y: y + CGFloat(j) * s, width: s, height: s), p.accent)
                }
            }
        } else {
            for i in 0..<3 {
                for j in 0..<3 {
                    let on = (i + j) % 2 == 0
                    Draw.fillRect(NSRect(x: x + CGFloat(i) * 3, y: y + CGFloat(j) * 3, width: 3, height: 3),
                                  on ? p.accent : p.accent2)
                }
            }
        }

        Draw.textCentered("TINTED EDITOR", in: NSRect(x: x + 18, y: 0, width: 120, height: bounds.height),
                          color: p.accent)
        var cx = x + 18 + Draw.textSize("TINTED EDITOR").width + 10
        Draw.textCentered("▸", in: NSRect(x: cx, y: 0, width: 12, height: bounds.height), color: p.inkMuted)
        cx += 14
        if dirty {
            Draw.fillRect(NSRect(x: cx, y: bounds.midY - 2, width: 4, height: 4), p.bad)
            cx += 9
        }
        Draw.textCentered(file, in: NSRect(x: cx, y: 0, width: bounds.width - cx - 210, height: bounds.height),
                          color: p.ink)

        // right: bracketed chips
        var rx = bounds.width - 12
        let chips = [meta, Theme.palette.label]
        for text in chips.reversed() {
            let tw = Draw.textSize(text).width
            let w = tw + 12
            let chip = NSRect(x: rx - w, y: 7, width: w, height: 14)
            Draw.box(chip, edge: p.line)
            Draw.textCentered(text, in: chip, color: p.inkMuted)
            rx -= w + 6
        }
    }

    override func mouseDown(with event: NSEvent) {
        window?.performDrag(with: event)
    }
}

final class PCaption: PixelView {
    var title = ""
    var sub: String?
    var right: String?
    var rightColor: NSColor?

    override func draw(_ dirtyRect: NSRect) {
        Draw.textCentered(title, in: NSRect(x: 0, y: 0, width: bounds.width, height: bounds.height),
                          color: p.ink)
        var x = Draw.textSize(title).width + 6
        if let sub {
            Draw.textCentered(sub, in: NSRect(x: x, y: 0, width: bounds.width - x, height: bounds.height),
                              color: p.inkMuted)
            x += Draw.textSize(sub).width + 8
        }
        var rightW: CGFloat = 0
        if let right {
            rightW = Draw.textSize(right).width
            Draw.textCentered(right, in: NSRect(x: bounds.width - rightW, y: 0, width: rightW, height: bounds.height),
                              color: rightColor ?? p.accent)
            rightW += 8
        }
        Draw.spine(in: NSRect(x: x, y: 0, width: max(0, bounds.width - rightW - x), height: bounds.height),
                   color: p.lineHi)
    }
}

final class PStatusBar: PixelView {
    var left = "Ready"
    var items: [String] = []
    var keys: [String] = []
    var themeName = "MINER"

    override func draw(_ dirtyRect: NSRect) {
        Draw.fillRect(bounds, p.bg)
        Draw.hline(0, 0, bounds.width, p.line)

        Draw.fillRect(NSRect(x: 9, y: 10, width: 5, height: 5), p.accent)
        Draw.textCentered(left, in: NSRect(x: 20, y: 0, width: 200, height: bounds.height),
                          color: p.inkSoft)
        var x: CGFloat = 20 + Draw.textSize(left).width + 10
        for item in items {
            Draw.textCentered("│", in: NSRect(x: x, y: 0, width: 10, height: bounds.height), color: p.line)
            x += 10
            let w = Draw.textSize(item).width
            Draw.textCentered(item, in: NSRect(x: x, y: 0, width: w + 6, height: bounds.height), color: p.inkMuted)
            x += w + 10
        }

        var rx = bounds.width - 9
        let chip = themeName
        let cw = Draw.textSize(chip).width + 12
        Draw.box(NSRect(x: rx - cw, y: 5, width: cw, height: 14), edge: p.accent)
        Draw.textCentered(chip, in: NSRect(x: rx - cw, y: 5, width: cw, height: 14), color: p.accent)
        rx -= cw + 12
        for s in keys.reversed() {
            let w = Draw.textSize(s).width
            rx -= w
            Draw.textCentered(s, in: NSRect(x: rx, y: 0, width: w, height: bounds.height), color: p.inkMuted)
            rx -= 10
            Draw.textCentered("│", in: NSRect(x: rx, y: 0, width: 10, height: bounds.height), color: p.line)
            rx -= 8
        }
    }
}

// MARK: - root view

final class RootView: PixelView {
    var titleBar: PTitleBar?
    var left: PPanel?
    var center: PPanel?
    var right: PPanel?
    var status: PStatusBar?
    var onLayout: (() -> Void)?

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        needsLayout = true
    }

    override func draw(_ dirtyRect: NSRect) {
        Draw.fillRect(bounds, p.bg)
        guard p.glow else { return }
        Draw.box(bounds.insetBy(dx: 2.5, dy: 2.5), edge: p.accent, fill: nil, glow: p.accent)
        let t: CGFloat = 7
        for (cx, cy) in [(2.0, 2.0), (bounds.width - 3, 2.0), (2.0, bounds.height - 3), (bounds.width - 3, bounds.height - 3)] {
            Draw.fillRect(NSRect(x: cx, y: cy, width: t, height: 1), p.accent)
            Draw.fillRect(NSRect(x: cx, y: cy, width: 1, height: t), p.accent)
        }
    }

    override func layout() {
        super.layout()
        let w = bounds.width, h = bounds.height
        titleBar?.frame = NSRect(x: 0, y: 0, width: w, height: 28)
        status?.frame = NSRect(x: 0, y: h - 24, width: w, height: 24)

        let top: CGFloat = 28 + 8
        let bottom = h - 24 - 8
        let leftW: CGFloat = 196
        let rightW: CGFloat = 252
        left?.frame = NSRect(x: 8, y: top, width: leftW, height: bottom - top)
        right?.frame = NSRect(x: w - 8 - rightW, y: top, width: rightW, height: bottom - top)
        center?.frame = NSRect(x: 8 + leftW + 8, y: top,
                               width: w - 8 - leftW - 8 - rightW - 16,
                               height: bottom - top)
        onLayout?()
    }
}

// MARK: - window controller

final class MainWindowController: NSWindowController, NSWindowDelegate {

    let root = RootView()
    let titleBar = PTitleBar()
    let leftPanel = PPanel()
    let centerPanel = PPanel()
    let rightPanel = PPanel()
    let status = PStatusBar()

    let fileList = PRowList()
    let outlineList = PRowList()
    let statsList = PRowList()
    let tabs = PTabs()
    let editor = EditorController()
    let preview = PreviewController()

    let filesCaption = PCaption()
    let filesFooter = PDimLabel()
    let statsCaption = PCaption()
    let histCaption = PCaption()
    let histogram = PHistogram()
    let outlineCaption = PCaption()
    let colorCaption = PCaption()
    let docCaption = PCaption()
    let docList = PRowList()
    let themeBar = NSView()
    var themeButtons: [PButton] = []

    private var text = ""
    private var url: URL?
    private var dirty = false
    private var folder: URL?
    private var previewing = false
    private var files: [URL] = []

    var menus: [String: NSMenu] = [:]

    convenience init() {
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1180, height: 760),
                              styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                              backing: .buffered, defer: false)
        window.title = "TINTED EDITOR"
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isMovableByWindowBackground = false
        window.minSize = NSSize(width: 880, height: 520)
        window.backgroundColor = NSColor.black
        self.init(window: window)
        window.delegate = self
        build()
        applyAppearance()
    }

    private func build() {
        let content = RootView(frame: NSRect(x: 0, y: 0, width: 1180, height: 760))
        root.frame = content.bounds
        window?.contentView = content

        content.titleBar = titleBar
        content.left = leftPanel
        content.center = centerPanel
        content.right = rightPanel
        content.status = status
        content.onLayout = { [weak self] in self?.layoutPanels() }

        [titleBar, leftPanel, centerPanel, rightPanel, status].forEach { content.addSubview($0) }

        // left: files
        leftPanel.title = "File"
        leftPanel.subtitle = ""
        leftPanel.right = "[O]"
        leftPanel.addSubview(filesCaption)
        leftPanel.addSubview(fileList)
        leftPanel.addSubview(filesFooter)
        filesCaption.title = "Folder"
        filesCaption.sub = ""
        fileList.marker = true
        fileList.onSelect = { [weak self] i in
            guard let self else { return }
            if self.folder == nil { self.chooseFolder(); return }
            guard i < self.files.count else { return }
            self.open(url: self.files[i])
        }

        // center: tabs + editor + preview
        centerPanel.title = nil
        centerPanel.addSubview(tabs)
        tabs.tabs = [.init(title: "Edit", hint: "[1]"), .init(title: "Preview", hint: "[2]")]
        tabs.selected = 0
        tabs.onSelect = { [weak self] i in self?.setPreview(i == 1) }
        centerPanel.addSubview(editor.scroll)
        centerPanel.addSubview(preview.scroll)
        preview.scroll.isHidden = true

        // right: stats + outline + theme
        rightPanel.title = "Inspect"
        rightPanel.subtitle = ""
        rightPanel.addSubview(statsCaption)
        rightPanel.addSubview(statsList)
        rightPanel.addSubview(histCaption)
        rightPanel.addSubview(histogram)
        rightPanel.addSubview(outlineCaption)
        rightPanel.addSubview(outlineList)
        rightPanel.addSubview(colorCaption)
        rightPanel.addSubview(themeBar)
        rightPanel.addSubview(docCaption)
        rightPanel.addSubview(docList)

        statsCaption.title = "Stats"
        statsCaption.sub = ""
        statsList.marker = false
        statsList.rowHeight = 20
        statsList.rows = [
            .init(title: "Words", detail: "0"),
            .init(title: "Chars", detail: "0"),
            .init(title: "Lines", detail: "0"),
            .init(title: "Read", detail: "1 min"),
        ]

        histCaption.title = "Paragraphs"
        histCaption.sub = ""
        histCaption.right = "0"
        histCaption.rightColor = Theme.palette.accent2
        outlineCaption.title = "Outline"
        outlineCaption.sub = ""
        outlineCaption.right = "0"
        outlineList.marker = true
        outlineList.rowHeight = 22
        outlineList.onSelect = { [weak self] i in self?.jumpToHeading(i) }

        docCaption.title = "Document"
        docCaption.sub = ""
        docList.marker = false
        docList.rowHeight = 20
        docList.rows = [
            .init(title: "Path", detail: "—"),
            .init(title: "Modified", detail: "—"),
            .init(title: "Words", detail: "0"),
        ]
        colorCaption.title = "Theme"
        colorCaption.sub = ""

        for p in Theme.all {
            let b = PButton(frame: .zero)
            b.title = p.label
            b.kind = .normal
            b.onClick = { [weak self] in self?.selectTheme(p.key) }
            themeButtons.append(b)
            themeBar.addSubview(b)
        }

        editor.onChange = { [weak self] s in self?.textChanged(s) }
        loadSample()
        reloadFolder()
        updateStatus()
        status.keys = ["[S] Save", "[⌘P] Preview", "[F1] Help"]
        applyThemeToViews()
    }

    // MARK: layout of panel content

    func layoutPanelsPublic() { layoutPanels() }

    private func layoutPanels() {
        guard let window else { return }
        let c = root.bounds
        _ = c

        let lf = leftPanel.contentFrame
        filesCaption.frame = NSRect(x: lf.minX, y: lf.minY, width: lf.width, height: 18)
        fileList.frame = NSRect(x: lf.minX, y: lf.minY + 22, width: lf.width, height: max(0, lf.height - 40))
        filesFooter.frame = NSRect(x: lf.minX, y: lf.maxY - 16, width: lf.width, height: 16)

        let cf = centerPanel.contentFrame
        tabs.frame = NSRect(x: cf.minX, y: cf.minY, width: cf.width, height: 26)
        let editorRect = NSRect(x: cf.minX, y: cf.minY + 30, width: cf.width, height: max(0, cf.height - 30))
        editor.scroll.frame = editorRect
        preview.scroll.frame = editorRect
        editor.textView.frame = NSRect(x: 0, y: 0, width: editorRect.width, height: editorRect.height)

        let rf = rightPanel.contentFrame
        var y = rf.minY
        statsCaption.frame = NSRect(x: rf.minX, y: y, width: rf.width, height: 18)
        y += 22
        statsList.frame = NSRect(x: rf.minX, y: y, width: rf.width, height: 84)
        y += 88
        histCaption.frame = NSRect(x: rf.minX, y: y, width: rf.width, height: 18)
        y += 22
        histogram.frame = NSRect(x: rf.minX, y: y, width: rf.width, height: 46)
        y += 54
        outlineCaption.frame = NSRect(x: rf.minX, y: y, width: rf.width, height: 18)
        y += 22
        let rows = Int(ceil(Double(Theme.all.count) / 4.0))
        let themeH: CGFloat = 20 + CGFloat(rows) * 26 - 4
        let docH: CGFloat = 84
        outlineList.frame = NSRect(x: rf.minX, y: y, width: rf.width, height: max(0, rf.maxY - themeH - docH - 24 - y))
        let dy = rf.maxY - themeH - docH - 4
        docCaption.frame = NSRect(x: rf.minX, y: dy, width: rf.width, height: 18)
        docList.frame = NSRect(x: rf.minX, y: dy + 20, width: rf.width, height: 62)
        let cy = rf.maxY - themeH - 6
        colorCaption.frame = NSRect(x: rf.minX, y: cy, width: rf.width, height: 18)
        themeBar.frame = NSRect(x: rf.minX, y: cy + 20, width: rf.width, height: CGFloat(rows) * 26 - 4)
        layoutThemeButtons()

        _ = window
    }

    private func layoutThemeButtons() {
        let cols = 4
        let gap: CGFloat = 4
        let w = themeBar.bounds.width
        let bw = floor((w - gap * CGFloat(cols - 1)) / CGFloat(cols))
        let rows = (themeButtons.count + cols - 1) / cols
        let h = CGFloat(rows) * 26 - 4
        for (i, b) in themeButtons.enumerated() {
            let col = i % cols, row = i / cols
            b.frame = NSRect(x: CGFloat(col) * (bw + gap),
                             y: h - 22 - CGFloat(row) * 26,
                             width: bw, height: 22)
        }
    }

    override func windowDidLoad() {
        super.windowDidLoad()
    }

    // MARK: document

    private func loadSample() {
        let sample = """
        # Tinted writing

        A markdown editor written in **native AppKit**. No WebView, no Electron.
        Every line is 1px, every corner is a three-step stair.

        ## The rules it keeps

        - One pixel: borders, underlines and dividers are all 1px
        - Grid of eight: spacing only 4 / 8 / 12 / 16 / 24
        - Discrete time: animation jumps in 83ms frames, no interpolation

        > Text is the screen of this machine, not paper.

        ### Try this

        1. Open another `.md` in the left column
        2. Press `⌘P` to switch to preview
        3. Pick a theme in the right column

        ```swift
        let corner: CGFloat = 3   // stair corner
        let unit: CGFloat = 1     // one pixel
        ```

        Bold **like this**, italic *like this*, inline code `like this`, link [tinted.dev](https://tinted.dev).
        """
        text = sample
        editor.setText(sample)
        updateStats()
    }

    private func open(url newURL: URL) {
        if dirty {
            let overlay = ConfirmOverlay(message: "This document has not been saved.",
                                         detail: "Discard changes and open \(newURL.lastPathComponent)?",
                                         ok: "Discard & Open", cancel: "Keep Editing") { [weak self] ok in
                guard ok else { return }
                self?.open(url: newURL)
            }
            mount(overlay)
            return
        }
        guard let s = try? String(contentsOf: newURL, encoding: .utf8) else {
            NSSound.beep()
            return
        }
        url = newURL
        folder = newURL.deletingLastPathComponent()
        UserDefaults.standard.set(folder?.path, forKey: "lastFolder")
        text = s
        dirty = false
        editor.setText(s)
        preview.render(s)
        reloadFolder()
        updateStats()
        updateStatus()
        window?.title = newURL.lastPathComponent
    }

    private func textChanged(_ s: String) {
        text = s
        dirty = true
        if previewing { preview.render(s) }
        updateStats()
        updateStatus()
    }

    private func updateStats() {
        let st = Md.stats(text)
        let nf = NumberFormatter()
        nf.numberStyle = .decimal
        statsList.rows = [
            .init(title: "Words", detail: nf.string(from: NSNumber(value: st.words)) ?? "\(st.words)"),
            .init(title: "Chars", detail: nf.string(from: NSNumber(value: st.chars)) ?? "\(st.chars)"),
            .init(title: "Lines", detail: "\(st.lines)"),
            .init(title: "Read", detail: "\(st.minutes) min"),
        ]
        let hs = Md.headings(text)
        outlineCaption.right = "\(hs.count)"
        outlineList.rows = hs.map { .init(title: $0.text, detail: nil, indent: CGFloat(max(0, $0.level - 1) * 8)) }
        if !previewing { preview.render(text) }
    }

    private func updateStatus() {
        let st = Md.stats(text)
        status.left = dirty ? "Unsaved" : "Ready"
        status.items = ["Words \(st.words)", "Lines \(st.lines)", "\(st.minutes) min"]
        status.themeName = Theme.palette.label.uppercased()
        let df = DateFormatter()
        df.dateFormat = "MM-dd HH:mm"
        let modified = url.flatMap { try? $0.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate } ?? Date()
        docList.rows = [
            .init(title: "Path", detail: url?.lastPathComponent ?? "Unsaved"),
            .init(title: "Modified", detail: df.string(from: modified)),
            .init(title: "Words", detail: "\(st.words)"),
        ]
        let paras = text.components(separatedBy: "\n\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let lens = paras.prefix(24).map { CGFloat($0.count) }
        let mx = max(lens.max() ?? 1, 8)
        histogram.values = lens.isEmpty ? [0.18, 0.32, 0.22] : lens.map { max(0.08, $0 / mx) }
        histCaption.right = "\(paras.count)"
        histCaption.needsDisplay = true
        docList.needsDisplay = true
        titleBar.file = url?.lastPathComponent ?? "Untitled.md"
        titleBar.dirty = dirty
        status.needsDisplay = true
        titleBar.needsDisplay = true
    }

    func chooseFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.prompt = "Choose"
        panel.message = "Pick a folder that contains markdown files"
        if panel.runModal() == .OK, let picked = panel.url {
            folder = picked
            UserDefaults.standard.set(picked.path, forKey: "lastFolder")
            reloadFolder()
        }
    }

    private func reloadFolder() {
        let dir = folder
        var found: [URL] = []
        if let dir {
            let items = (try? FileManager.default.contentsOfDirectory(at: dir,
                                                                     includingPropertiesForKeys: [.isRegularFileKey],
                                                                     options: [.skipsHiddenFiles])) ?? []
            let exts: Set<String> = ["md", "markdown", "txt"]
            found = items.filter { exts.contains($0.pathExtension.lowercased()) }
                .sorted { $0.lastPathComponent.lowercased() < $1.lastPathComponent.lowercased() }
        }
        files = found
        if dir == nil {
            fileList.rows = [.init(title: "No folder selected", detail: nil)]
            fileList.selected = -1
            filesCaption.right = "—"
            filesFooter.text = "No folder · ⌘O to open"
            fileList.needsDisplay = true
            return
        }
        fileList.rows = found.isEmpty
            ? [.init(title: "No .md files in this folder", detail: nil)]
            : found.map { .init(title: $0.lastPathComponent, detail: nil) }
        fileList.selected = found.firstIndex { $0.standardizedFileURL.path == url?.standardizedFileURL.path } ?? -1
        filesCaption.right = "\(found.count)"
        let dirName = (dir?.lastPathComponent.isEmpty == false ? dir!.lastPathComponent : "~")
        filesFooter.text = "\(dirName) · \(found.count) files"
    }

    // MARK: preview

    private func setPreview(_ on: Bool) {
        previewing = on
        preview.scroll.isHidden = !on
        editor.scroll.isHidden = on
        tabs.selected = on ? 1 : 0
        if on { preview.render(text) } else { window?.makeFirstResponder(editor.textView) }
    }

    // MARK: theme

    func selectTheme(_ key: String) {
        Theme.select(key)
        applyThemeToViews()
    }

    private func applyAppearance() {
        let light = Theme.palette.key == "paper"
        window?.appearance = NSAppearance(named: light ? .aqua : .darkAqua)
        window?.backgroundColor = Theme.palette.bg
    }

    func applyThemeToViews() {
        applyAppearance()
        func repaint(_ v: NSView) {
            v.needsDisplay = true
            v.subviews.forEach(repaint)
        }
        repaint(root)
        editor.applyTheme()
        preview.render(text)
        updateStatus()
        fileList.needsDisplay = true
        outlineList.needsDisplay = true
        statsList.needsDisplay = true
        for b in themeButtons {
            b.kind = (b.title == Theme.palette.label) ? .primary : .normal
            b.needsDisplay = true
        }
    }


    // MARK: actions

    func openFile(at url: URL) { open(url: url) }

    func setFolder(_ url: URL) { folder = url; reloadFolder() }

    func showPreview(_ on: Bool) { setPreview(on) }

    private func mount(_ overlay: ConfirmOverlay) {
        guard let host = window?.contentView else { return }
        overlay.present(in: host)
    }

    func demoConfirm() {
        let o = ConfirmOverlay(message: "This document has not been saved.",
                               detail: "Discard changes and open field-notes.md?",
                               ok: "Discard & Open", cancel: "Keep Editing") { _ in }
        mount(o)
    }

    @objc func newDocument(_ sender: Any?) {
        if dirty {
            let overlay = ConfirmOverlay(message: "This document has not been saved.",
                                         detail: "Discard changes and start a blank document?",
                                         ok: "Discard & New", cancel: "Keep Editing") { [weak self] ok in
                guard ok, let self else { return }
                self.dirty = false
                self.newDocument(nil)
            }
            mount(overlay)
            return
        }
        url = nil
        text = ""
        dirty = false
        editor.setText("")
        preview.render("")
        updateStats()
        updateStatus()
    }

    @objc func openDocument(_ sender: Any?) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        if let md = UTType(filenameExtension: "md") {
            panel.allowedContentTypes = [md, .plainText]
        }
        panel.directoryURL = folder
        if panel.runModal() == .OK, let u = panel.url {
            open(url: u)
        }
    }

    @objc func saveDocument(_ sender: Any?) {
        guard let url else { saveAs(sender); return }
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
            dirty = false
            updateStatus()
            reloadFolder()
        } catch { NSSound.beep() }
    }

    @objc func saveAs(_ sender: Any?) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = url?.lastPathComponent ?? "Untitled.md"
        if let md = UTType(filenameExtension: "md") {
            panel.allowedContentTypes = [md]
        }
        panel.directoryURL = folder
        if panel.runModal() == .OK, let u = panel.url {
            url = u
            folder = u.deletingLastPathComponent()
            saveDocument(nil)
            reloadFolder()
        }
    }

    @objc func togglePreview(_ sender: Any?) {
        setPreview(!previewing)
    }

    @objc func themeMenuAction(_ sender: NSMenuItem) {
        if let key = sender.representedObject as? String { selectTheme(key) }
    }

    @objc func jumpToHeadingAction(_ sender: NSMenuItem) {
        jumpToHeading(sender.tag)
    }

    private func jumpToHeading(_ i: Int) {
        let hs = Md.headings(text)
        guard i >= 0, i < hs.count else { return }
        let r = NSRange(location: hs[i].location, length: 0)
        setPreview(false)
        editor.textView.setSelectedRange(r)
        editor.textView.scrollRangeToVisible(r)
        window?.makeFirstResponder(editor.textView)
    }

    @objc func insertBold(_ sender: Any?) { wrap("**", "**") }
    @objc func insertItalic(_ sender: Any?) { wrap("*", "*") }
    @objc func insertCode(_ sender: Any?) { wrap("`", "`") }

    @objc func insertLink(_ sender: Any?) {
        let tv = editor.textView
        let r = tv.selectedRange()
        let s = (tv.string as NSString).substring(with: r)
        if s.isEmpty {
            tv.insertText("[](https://)", replacementRange: r)
        } else {
            tv.insertText("[\(s)](https://)", replacementRange: r)
        }
    }

    @objc func insertHeading(_ sender: Any?) {
        let level = (sender as? NSMenuItem)?.tag ?? 1
        let tv = editor.textView
        let lineRange = (tv.string as NSString).lineRange(for: tv.selectedRange())
        tv.insertText(String(repeating: "#", count: level) + " ",
                      replacementRange: NSRange(location: lineRange.location, length: 0))
    }

    @objc func insertQuote(_ sender: Any?) {
        let tv = editor.textView
        let lineRange = (tv.string as NSString).lineRange(for: tv.selectedRange())
        tv.insertText("> ", replacementRange: NSRange(location: lineRange.location, length: 0))
    }

    @objc func insertList(_ sender: Any?) {
        let tv = editor.textView
        let lineRange = (tv.string as NSString).lineRange(for: tv.selectedRange())
        tv.insertText("- ", replacementRange: NSRange(location: lineRange.location, length: 0))
    }

    private func wrap(_ a: String, _ b: String) {
        let tv = editor.textView
        let r = tv.selectedRange()
        let s = (tv.string as NSString).substring(with: r)
        tv.insertText(a + s + b, replacementRange: r)
    }

    @objc func showHelp(_ sender: Any?) {
        let alert = NSAlert()
        alert.messageText = "Shortcuts"
        alert.informativeText = """
        ⌘N New    ⌘O Open    ⌘S Save    ⇧⌘S Save As
        ⌘P Edit / Preview    ⌥⌘1–5 Theme
        ⌘B Bold   ⌘I Italic   ⌘E Inline Code   ⌘K Link
        """
        alert.runModal()
    }

    // MARK: window

    func windowDidResize(_ notification: Notification) {
        layoutPanels()
    }

    func windowDidBecomeKey(_ notification: Notification) {
        layoutPanels()
    }

    /// Renders the window content to a PNG (used by --snapshot).
    func snapshot(to path: String) {
        guard let window, let view = window.contentView else { return }
        view.layoutSubtreeIfNeeded()
        root.layout()
        guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
        view.cacheDisplay(in: view.bounds, to: rep)
        guard let data = rep.representation(using: .png, properties: [:]) else { return }
        try? data.write(to: URL(fileURLWithPath: path))
    }
}
