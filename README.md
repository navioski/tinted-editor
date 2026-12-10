# TINTED EDITOR

A native macOS markdown editor where colour carries meaning: headings, inline code and links are tinted by the syntax, and the interface itself is drawn on a 1px pixel grid.

It started as a study of MEK.txt's visual language; it is now software you can write in.

![Tinted Editor](refs/app-editor.png)

## What is in this repository

- `app/` — **Tinted Editor**, the native editor (AppKit + CoreText, no WebView, no Electron)
- `ui/` — a pixel UI kit in plain CSS/JS, the web counterpart of the same design language
- `STYLE.md` — a breakdown of the pixel-art language that inspired both
- `refs/` — reference material and screenshots

## Run the app

```bash
cd app
./build.sh
open build/TintedEditor.app
```

Requires the Xcode command line tools.

## Run the web kit

```bash
cd ui
python3 -m http.server 8765
# http://127.0.0.1:8765/index.html
```

## The three rules

1. **One pixel.** Borders, underlines and dividers are 1px. Corners are three-step stairs, never rounded.
2. **Grid of eight.** Spacing is 4 / 8 / 12 / 16 / 24. Layout never lands between grid lines.
3. **Discrete time.** Animation jumps in `steps()`, 83 / 167 / 333ms. Hover swaps a dither pattern, not a colour.

## Themes

Miner (default dark), Neon, Byzantine, GameBoy, Paper, Sakura, Nintendo, iMessage. Switch with `⌥⌘1–5` or the grid in the right-hand panel.

![Nintendo theme](refs/app-nintendo.png)

![Paper theme](refs/app-paper.png)

## Licence

Code: MIT. Bundled font: Fusion Pixel, SIL OFL 1.1.
The visual language is inspired by MEK.txt; no assets from that project are redistributed.
