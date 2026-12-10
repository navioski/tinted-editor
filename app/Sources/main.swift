import Cocoa

final class AppDelegate: NSObject, NSApplicationDelegate {
    var wc: MainWindowController!
    var snapshotPath: String?
    var menus: [String: NSMenu] = [:]

    func applicationDidFinishLaunching(_ notification: Notification) {
        wc = MainWindowController()
        buildMenus()
        wc.menus = menus
        wc.showWindow(nil)
        wc.window?.center()
        wc.window?.makeKeyAndOrderFront(nil)
        wc.layoutPanelsPublic()
        if let saved = UserDefaults.standard.string(forKey: "lastFolder") {
            wc.setFolder(URL(fileURLWithPath: saved))
        }
        if let i = argv.firstIndex(of: "--file"), i + 1 < argv.count {
            wc.openFile(at: URL(fileURLWithPath: argv[i + 1]))
        }
        if argv.contains("--confirm-demo") { wc.demoConfirm() }
        if argv.contains("--preview") {
            wc.showPreview(true)
        }
        NSApp.activate(ignoringOtherApps: true)

        if let path = snapshotPath {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                self.wc.snapshot(to: path)
                NSApp.terminate(nil)
            }
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    private func item(_ title: String,
                      _ action: Selector?,
                      _ key: String = "",
                      _ target: AnyObject? = nil,
                      tag: Int = 0,
                      modifiers: NSEvent.ModifierFlags = .command) -> NSMenuItem {
        let i = NSMenuItem(title: title, action: action, keyEquivalent: key)
        i.target = target
        i.tag = tag
        i.keyEquivalentModifierMask = modifiers
        return i
    }

    private func menu(_ title: String, _ items: [NSMenuItem]) -> NSMenu {
        let m = NSMenu(title: title)
        m.autoenablesItems = false
        for i in items { m.addItem(i) }
        return m
    }

    private func buildMenus() {
        // App
        let appMenu = menu("TINTED EDITOR", [
            item("About TINTED EDITOR", #selector(NSApplication.orderFrontStandardAboutPanel(_:)), "", NSApp),
            NSMenuItem.separator(),
            item("Hide TINTED EDITOR", #selector(NSApplication.hide(_:)), "h", NSApp),
            item("Quit TINTED EDITOR", #selector(NSApplication.terminate(_:)), "q", NSApp),
        ])

        let file = menu("File", [
            item("New", #selector(MainWindowController.newDocument(_:)), "n", wc as AnyObject?),
            item("Open…", #selector(MainWindowController.openDocument(_:)), "o", wc as AnyObject?),
            NSMenuItem.separator(),
            item("Save", #selector(MainWindowController.saveDocument(_:)), "s", wc as AnyObject?),
            item("Save As…", #selector(MainWindowController.saveAs(_:)), "s", wc as AnyObject?, modifiers: [.command, .shift]),
            NSMenuItem.separator(),
            item("Close Window", #selector(NSWindow.performClose(_:)), "w"),
        ])

        let edit = menu("Edit", [
            item("Undo", Selector(("undo:")), "z"),
            item("Redo", Selector(("redo:")), "z", nil, modifiers: [.command, .shift]),
            NSMenuItem.separator(),
            item("Cut", #selector(NSText.cut(_:)), "x"),
            item("Copy", #selector(NSText.copy(_:)), "c"),
            item("Paste", #selector(NSText.paste(_:)), "v"),
            item("Select All", #selector(NSText.selectAll(_:)), "a"),
            NSMenuItem.separator(),
            item("Find…", #selector(NSTextView.performTextFinderAction(_:)), "f", nil, tag: 1),
        ])

        let format = menu("Format", [
            item("Heading 1", #selector(MainWindowController.insertHeading(_:)), "1", wc as AnyObject?, tag: 1),
            item("Heading 2", #selector(MainWindowController.insertHeading(_:)), "2", wc as AnyObject?, tag: 2),
            item("Heading 3", #selector(MainWindowController.insertHeading(_:)), "3", wc as AnyObject?, tag: 3),
            NSMenuItem.separator(),
            item("Bold", #selector(MainWindowController.insertBold(_:)), "b", wc as AnyObject?),
            item("Italic", #selector(MainWindowController.insertItalic(_:)), "i", wc as AnyObject?),
            item("Inline Code", #selector(MainWindowController.insertCode(_:)), "e", wc as AnyObject?),
            item("Link…", #selector(MainWindowController.insertLink(_:)), "k", wc as AnyObject?),
            NSMenuItem.separator(),
            item("Quote", #selector(MainWindowController.insertQuote(_:)), "q", wc as AnyObject?, modifiers: [.command, .option]),
            item("List", #selector(MainWindowController.insertList(_:)), "l", wc as AnyObject?, modifiers: [.command, .option]),
        ])

        let themes = NSMenu(title: "Theme")
        themes.autoenablesItems = false
        for (i, p) in Theme.all.enumerated() {
            let mi = NSMenuItem(title: p.label, action: #selector(MainWindowController.themeMenuAction(_:)),
                                keyEquivalent: "\(i + 1)")
            mi.keyEquivalentModifierMask = [.command, .option]
            mi.target = wc
            mi.representedObject = p.key
            themes.addItem(mi)
        }

        let view = menu("View", [
            item("Edit / Preview", #selector(MainWindowController.togglePreview(_:)), "p", wc as AnyObject?),
            NSMenuItem.separator(),
            { let i = NSMenuItem(title: "Theme", action: nil, keyEquivalent: ""); i.submenu = themes; return i }(),
            NSMenuItem.separator(),
            item("", nil, ""),
        ])
        view.items.last?.isEnabled = false

        let help = menu("Help", [
            item("Shortcuts", #selector(MainWindowController.showHelp(_:)), "/", wc as AnyObject?, modifiers: [.command]),
        ])

        menus = ["File": file, "Edit": edit, "Format": format, "View": view, "Help": help]

        let main = NSMenu(title: "Main")
        main.autoenablesItems = false
        let appItem = NSMenuItem(title: "TINTED EDITOR", action: nil, keyEquivalent: "")
        appItem.submenu = appMenu
        main.addItem(appItem)
        for key in ["File", "Edit", "Format", "View", "Help"] {
            let mi = NSMenuItem(title: key, action: nil, keyEquivalent: "")
            mi.submenu = menus[key]
            main.addItem(mi)
        }
        NSApp.mainMenu = main
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()

var argv = CommandLine.arguments
if let i = argv.firstIndex(of: "--snapshot"), i + 1 < argv.count {
    delegate.snapshotPath = argv[i + 1]
}
if let i = argv.firstIndex(of: "--theme"), i + 1 < argv.count {
    Theme.currentKey = argv[i + 1]
}

app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
