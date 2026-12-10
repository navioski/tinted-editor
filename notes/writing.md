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
