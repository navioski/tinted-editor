# Tinted Editor

A native macOS markdown editor. AppKit + CoreText, with no WebView, no Electron and no front-end framework.

![Editor](refs/app-editor.png)

## Build and run

```bash
cd app
./build.sh                      # → build/TintedEditor.app
open build/TintedEditor.app
```

The Xcode command line tools are required. `build.sh` locates the compiler with `xcrun --find swiftc` and the SDK with `xcrun --sdk macosx --show-sdk-path`, keeps its module cache in `build/ModuleCache`, and produces a signed `.app` bundle.

You can also run the binary directly:

```bash
./build/TintedEditor.app/Contents/MacOS/TintedEditor --file ../notes/writing.md
```

## Features

- The left column lists `.md` / `.markdown` / `.txt` files in one folder; click to open, `⌘O` to pick a folder
- Two tabs in the centre, **Edit** and **Preview**; toggle with `⌘P` or `[1]` / `[2]`
- Editing happens in an `NSTextView` with live markdown tinting: markers fade back, headings take the accent colour, code blocks get a surface, links take the second colour
- The right column shows word / character / line counts and reading time, a per-paragraph density histogram, an outline you can click, document facts, and the theme grid
- Eight themes: Miner, Neon, Byzantine, GameBoy, Paper, Sakura, Nintendo, iMessage
- `⌘S` save, `⇧⌘S` save as, `⌘N` new, `⌘Q` quit
- Switching files or starting a new document while dirty raises a hand-drawn pixel confirmation sheet, not an `NSAlert`
- Menus live in the system menu bar: File, Edit, Format, View, Help

![Nintendo theme](refs/app-nintendo.png)

![Preview](refs/app-preview.png)

![Confirmation sheet](refs/app-confirm.png)

## Source layout

| File | Responsibility |
|---|---|
| `Sources/Theme.swift` | Eight palettes, font registration, size and line-height helpers |
| `Sources/PixelDraw.swift` | Pixel drawing: stepped borders, 1px lines, 2x2 dithers, dotted spines, neon bloom |
| `Sources/Widgets.swift` | Controls: buttons, panels, tabs, lists, histogram, status bar, confirmation overlay |
| `Sources/Markdown.swift` | Heading parsing, word counting (CJK and Latin separately), preview rendering |
| `Sources/Editor.swift` | `NSTextView` subclass, highlighter, preview view |
| `Sources/MainWindow.swift` | Three-column layout, file I/O, theme switching, status bar, snapshot export |
| `Sources/main.swift` | App delegate, menu tree, command-line arguments |
| `build.sh` | Compile, bundle, sign |

## Design rules

The same rules as the web kit (`ui/UI-SPEC.md`), applied to AppKit:

1. **One pixel.** Every border is 1px, drawn with `NSBezierPath` as a 3px stepped corner. No rounded rectangles.
2. **Grid of eight.** Panel padding is 9px (8 + 1px line), body line height 18px, spacing 4 / 8 / 12 / 16 / 24.
3. **Discrete time.** Hover swaps a 2x2 dither pattern in 83ms steps; pressed buttons sink 1px; nothing interpolates.
4. **Type.** Fusion Pixel at 12px (SIL OFL), used only at 12 and 24px so it never lands on a fractional scale.
5. **Header bars.** `title + dotted spine + right-aligned value`, the spine made of 48px dashes and 8x5 ticks.
6. **Keys.** Buttons carry `[S]`, `[Esc]`, `[↵]` hints instead of icons.

Neon adds a bloom: panels and the window frame cast a shadow in the line colour, so the chrome reads as lit rather than printed.

## Command-line arguments

```
--file PATH        open a file at launch
--theme KEY        miner | neon | byzantine | gameboy | paper | sakura | nintendo | imessage
--preview          start on the preview tab
--snapshot PATH    render the window to a PNG and exit (screenshots, regressions)
--confirm-demo     show the confirmation sheet (screenshots)
```

## Known limitations

- Task list items (`- [ ]`) still render as bullets in preview
- The pixel font has no true bold; emphasis is signalled with colour
- Only UTF-8 is handled, and highlighting is not incremental for files over 1MB
- Folder selection uses the system `NSOpenPanel`, which is not pixel-styled

## Licence

Code: MIT (see `LICENSE`). Font: Fusion Pixel, SIL OFL 1.1 (see `Resources/OFL.txt`).
The visual language is inspired by MEK.txt; no assets from that project are redistributed.
