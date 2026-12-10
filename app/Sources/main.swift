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
            item("关于 TINTED EDITOR", #selector(NSApplication.orderFrontStandardAboutPanel(_:)), "", NSApp),
            NSMenuItem.separator(),
            item("隐藏 TINTED EDITOR", #selector(NSApplication.hide(_:)), "h", NSApp),
            item("退出 TINTED EDITOR", #selector(NSApplication.terminate(_:)), "q", NSApp),
        ])

        let file = menu("文件", [
            item("新建", #selector(MainWindowController.newDocument(_:)), "n", wc as AnyObject?),
            item("打开…", #selector(MainWindowController.openDocument(_:)), "o", wc as AnyObject?),
            NSMenuItem.separator(),
            item("保存", #selector(MainWindowController.saveDocument(_:)), "s", wc as AnyObject?),
            item("另存为…", #selector(MainWindowController.saveAs(_:)), "s", wc as AnyObject?, modifiers: [.command, .shift]),
            NSMenuItem.separator(),
            item("关闭窗口", #selector(NSWindow.performClose(_:)), "w"),
        ])

        let edit = menu("编辑", [
            item("撤销", Selector(("undo:")), "z"),
            item("重做", Selector(("redo:")), "z", nil, modifiers: [.command, .shift]),
            NSMenuItem.separator(),
            item("剪切", #selector(NSText.cut(_:)), "x"),
            item("复制", #selector(NSText.copy(_:)), "c"),
            item("粘贴", #selector(NSText.paste(_:)), "v"),
            item("全选", #selector(NSText.selectAll(_:)), "a"),
            NSMenuItem.separator(),
            item("查找…", #selector(NSTextView.performTextFinderAction(_:)), "f", nil, tag: 1),
        ])

        let format = menu("格式", [
            item("标题 1", #selector(MainWindowController.insertHeading(_:)), "1", wc as AnyObject?, tag: 1),
            item("标题 2", #selector(MainWindowController.insertHeading(_:)), "2", wc as AnyObject?, tag: 2),
            item("标题 3", #selector(MainWindowController.insertHeading(_:)), "3", wc as AnyObject?, tag: 3),
            NSMenuItem.separator(),
            item("粗体", #selector(MainWindowController.insertBold(_:)), "b", wc as AnyObject?),
            item("斜体", #selector(MainWindowController.insertItalic(_:)), "i", wc as AnyObject?),
            item("行内代码", #selector(MainWindowController.insertCode(_:)), "e", wc as AnyObject?),
            item("链接…", #selector(MainWindowController.insertLink(_:)), "k", wc as AnyObject?),
            NSMenuItem.separator(),
            item("引用", #selector(MainWindowController.insertQuote(_:)), "q", wc as AnyObject?, modifiers: [.command, .option]),
            item("列表", #selector(MainWindowController.insertList(_:)), "l", wc as AnyObject?, modifiers: [.command, .option]),
        ])

        let themes = NSMenu(title: "配色")
        themes.autoenablesItems = false
        for (i, p) in Theme.all.enumerated() {
            let mi = NSMenuItem(title: p.label, action: #selector(MainWindowController.themeMenuAction(_:)),
                                keyEquivalent: "\(i + 1)")
            mi.keyEquivalentModifierMask = [.command, .option]
            mi.target = wc
            mi.representedObject = p.key
            themes.addItem(mi)
        }

        let view = menu("视图", [
            item("编辑 / 预览", #selector(MainWindowController.togglePreview(_:)), "p", wc as AnyObject?),
            NSMenuItem.separator(),
            { let i = NSMenuItem(title: "配色", action: nil, keyEquivalent: ""); i.submenu = themes; return i }(),
            NSMenuItem.separator(),
            item("放大字号", nil, ""),
        ])
        view.items.last?.isEnabled = false

        let help = menu("帮助", [
            item("快捷键", #selector(MainWindowController.showHelp(_:)), "/", wc as AnyObject?, modifiers: [.command]),
        ])

        menus = ["文件": file, "编辑": edit, "格式": format, "视图": view, "帮助": help]

        let main = NSMenu(title: "Main")
        main.autoenablesItems = false
        let appItem = NSMenuItem(title: "TINTED EDITOR", action: nil, keyEquivalent: "")
        appItem.submenu = appMenu
        main.addItem(appItem)
        for key in ["文件", "编辑", "格式", "视图", "帮助"] {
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
