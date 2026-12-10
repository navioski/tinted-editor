# PIXEL DESK — Pixel Software Interface Specification

> A set of **reusable, runnable** software UI rules distilled from the interface language of MEK.txt (mektxt.com).
> The code and tokens here are original to this workspace: no CSS, fonts, or assets were copied from mektxt.com.
> The original design system's source headers state "not licensed for reuse", so this is research and reconstruction at the **language level** only.

---

## 0. In one sentence

**Treat the screen as a 1990 machine: 1px lines, 12px type, 2px dither, animation that ticks frame by frame.**

Three axioms; break any one and it instantly stops looking right:

| Axiom | Meaning | Counter-example |
|---|---|---|
| **One pixel** | Every line is 1px, every stroke sits on a whole pixel; no 1.5px, no blurred box-shadow | Rounded cards, soft glows, gradient buttons |
| **Grid of eight** | Spacing uses only 4/8/12/16/24/32; layouts land on multiples of 8 | A 13px gap, 17px padding |
| **Discrete time** | Motion uses `steps()` only, never ease; durations are multiples of a frame | A silky `ease-in-out 250ms` transition |

---

## 1. Units and beat

```css
--u: 1px;      /* one design pixel: every border, corner, and dither cell uses it */
--fz: 12px;    /* base font size */
--lh: 18px;    /* line height */
```

- Spacing ladder: `4 / 8 / 12 / 16 / 24 / 32` (recorded as `--s1..--s8` in the kit).
- Dither cell: **2×2 pixels**. Every dot pattern, checkerboard, and halftone sits on a 2px grid.
- Frame rate: 12fps is the baseline, so one frame ≈ **83ms**.

| token | value | use |
|---|---|---|
| `--dur-tick` | 83ms | Instant feedback for a control state |
| `--dur-beat` | 167ms | Menu/dialog pop-up (2 frames) |
| `--dur-bar` | 333ms | Hover dissolve, panel transition (4 frames) |
| `--ease-frames` | `steps(4, jump-start)` | The only easing function |

> Principle: animation is not a "transition", it is **frame swapping**. It should look like a program redrawing frame by frame, not CSS interpolating.

---

## 2. Color

Color is a **role**, not a hex number. A theme only swaps role values; components never hard-code colors.

```
--bg        screen base         --ink        body text
--surface   raised surface      --ink-soft   secondary text
--line      default line        --ink-muted  captions / keycaps
--line-hi   hover line          --ink-strong emphasized text
--accent    accent (selection, focus)
--accent-2  shadow side of the accent
--good / --warn / --bad  status
```

Five built-in themes (`html[data-theme="…"]`):

| Theme | Base | Line | Text | Accent |
|---|---|---|---|---|
| `miner` Miner (default) | `#000000` | `#383432` | `#d3c8b9` | `#ffc982` |
| `byzantine` Byzantine | `#170612` | `#4c2144` | `#e6d8b8` | `#f2c75c` |
| `gameboy` Gameboy | `#181818` | `#4a5138` | `#c5caa4` | `#dcff7d` |
| `spectrum` Spectrum | `#000000` | `#0000d7` | `#d7d7d7` | `#ffff00` |
| `paper` Paper | `#e8e3d5` | `#b9b19c` | `#2b2721` | `#b8323f` |

**Red–blue** is the relic of this language, but do not overuse it: `#FF0000` foreground + `#0000FF` background + a 1px black outline is reserved for "icon/plate" content (see `refs/red-blue-icon.webp`). In software UI it can serve as an alternative accent, but never together with a third saturated color.

---

## 3. Container: px-box

A box has only two layers: no border, no box-shadow:

```
::before  →  the 1px line (masked into a ring)
::after   →  the fill (inset by 1u)
both are clipped by clip-path into 3-step pixel corners
```

Key implementation (`mek-ui.css` section 4):

```css
.px::before {
  inset: 0; padding: var(--u);
  mask: linear-gradient(#000 0 0) content-box, linear-gradient(#000 0 0);
  mask-composite: exclude;          /* keep only the 1px ring */
  background-image: conic-gradient(...);  /* 4 stops: the line's dissolve */
  clip-path: polygon(...);          /* stepped corner, 3u on the outside */
}
.px::after {
  inset: var(--u);
  background-image: conic-gradient(...);  /* the fill's dissolve */
  clip-path: polygon(...);          /* stepped corner, 4u on the inside */
}
```

Usage:

```html
<section class="px panel">…</section>
<button class="btn px dx primary">Save</button>
<label class="px field dx"><span class="flabel">Title</span><input></label>
```

- `.px` draws only the shell; `.dx` adds the hover dissolve; `.on` / `.accent` / `.solid` change state.
- Buttons have an extra **2px foot** (`::after` inset 2u at the bottom): pressing sinks the face by 1px while the frame stays put.
- Corners are always stepped, never rounded. `border-radius` does not exist in this language.

---

## 4. Dissolve (`--dz`)

Hover is not a color change: **the line color and the fill color are both replaced by a 2×2 dot pattern**, over 4 frames:

```
dz 0    →  pure --edge / --fill
dz .25  →  1/4 of the cells swapped to --edge-to
dz .5   →  half
dz .75  →  3/4
dz 1    →  all swapped
```

The implementation is a 4-stop `conic-gradient` plus a `color-mix` threshold, registered as `@property --dz` so it can transition:

```css
--m1: clamp(0%, calc(var(--dz) * 100%), 100%);
--m2: clamp(0%, calc((var(--dz) - .25) * 100%), 100%);
…
transition: --dz 333ms steps(4, jump-start);
```

> These thresholds come from watching the original's interaction (on hover the border "burns" into the highlight color as a dot pattern); the code is rewritten from scratch.

---

## 5. Type and typesetting

- Font: **Fusion Pixel 12px** (SIL OFL, `ui/fonts/`), drawn on a 12px em.
- Therefore **only three sizes are used: 12 / 24 / 36**; 11px and 18px blur the glyphs. Hierarchy comes from color and letter-spacing, not from half-step sizes.
- Mixed scripts: English in all caps for labels (`ENTRY 001`), Chinese for the body; digits are tabular (`font-variant-numeric: tabular-nums`).
- Keycaps are written `[S]`, `[Esc]`, colored `--ink-muted`, and are part of the label.
- Small captions (`fig. 1–5`, `AD 174`, `62%`) are always 12px + muted, **never italic, never underlined**.

---

## 6. Components

| Class | Size | Notes |
|---|---|---|
| `.panel` > `.inner` | padding 8 | Page unit; title `.bar` + dotted `.spine` |
| `.bar` | height 18 | `title + subtitle + dotted rule + right-side actions` |
| `.spine` | height 6 | 48px dashed segment + 8×5 solid tick, 56px cycle |
| `.btn` | 28 + 2 foot | `primary` / `danger` / `ghost` / `icon` |
| `.field` | 30 | Floating label (`top:-7px`, background notched out) |
| `.check` / `.check.radio` | 11 box | The tick is a 7×7 pixel mask, not an SVG checkmark |
| `.switch` | 26×12 | 8×6 block slider |
| `.range` | 1px track | 6×10 thumb |
| `.row` | 24 | `>` + `--accent-10` background when selected |
| `.tab` | 18 + 2 | 1px bottom rule, 2px accent when selected |
| `.data` | row 24 | 1px row rules, numbers right-aligned |
| `.tag` | 18 | 1px inner stroke |
| `.meter` | 6 | 1px outer frame, fill inset 1px |
| `.rule` | 1 | solid / `.dashed` |
| `dialog.px` | 380 | pops in over 167ms, scrim is a dot pattern |
| `.toast` | — | 40px from the bottom-right, slides in over 167ms |
| `.tip[data-tip]` | — | read-only text, carries no interaction |
| `.menu` | 168+ | leading `>` appears on hover only |

Code skeleton:

```html
<div class="bar"><span>Archive</span><span class="sub">ARCHIVE</span><i class="spine"></i><a class="end">[R]</a></div>
```

---

## 7. Layout grammar (app shell)

```
┌ titlebar  28 ─────────────────────────────┐
├ menubar   26 ─────────────────────────────┤
│ ┌ 216 ┐ ┌──── 1fr ────┐ ┌ 272 ┐          │
│ │ NAV │ │  EDITOR     │ │ INSPECT │      │
│ └─────┘ └─────────────┘ └─────┘          │
├ statusbar 24 ─────────────────────────────┤
```

- Outer margin 8, gutter 8; panel padding 8 (the title takes 18 + 8).
- Column widths `216 / 1fr / 272`; below 980px it collapses to a single column and the right column is hidden.
- Form button rows use `.footbar` pinned to the bottom (`margin-top:auto`), always flush with the panel bottom.
- The status bar holds "ready / counts / key hints / theme / frame rate / time", right-aligned via `margin-left:auto`.

---

## 8. Four steps to a new page

```html
<link rel="stylesheet" href="mek-ui.css">
<html data-theme="miner">
```

1. Wrap `titlebar / menubar / workspace / statusbar` in `.app`.
2. Give each block a `.px.panel` + `.inner` + `.bar`.
3. Use only the components from this spec for content; when you need a new one, first ask "can it be built from 1px lines + pixel corners + dot patterns?"
4. Switch themes with `data-theme`, add interaction with `.dx`, tune the rhythm with `83/167/333ms`.

Smallest runnable example: `ui/starter.html`; full example: `ui/index.html`.

---

## 9. Differences from the original (honest boundaries)

| Item | Original | This kit |
|---|---|---|
| Source | 31 component CSS files, headers declare no reuse | Fully rewritten, one CSS file |
| Font | Dosage Humanist / MEKZANTINE (bespoke, not redistributable) | Fusion Pixel 12 (OFL, commercial use allowed) |
| Borders | Dotted (checkerboard edge-gap) at rest, solid only when active | Uniform 1px solid, hover dissolves into a highlight via a dot pattern |
| Sizes | Site nav buttons 35px, body 14–16px | Desktop app: 28px buttons, 12px body |
| Themes | light/miner/gameboy/zx/pico8/byzantine/amber… | miner/byzantine/gameboy/spectrum/paper |

Four things from the language are kept: **1px lines, stepped corners, dot-pattern dissolve, dotted title bars**.

---

## 10. Taboos

- ❌ `border-radius`, blurred shadows, glassmorphism
- ❌ Smooth easing (`ease`, `cubic-bezier`) — only `steps()` is allowed
- ❌ Half-step sizes such as 11/13/18px (they blur pixel type)
- ❌ Non-integer scaling (`transform: scale(1.15)`)
- ❌ Photos, smooth gradients, anti-aliased icons
- ❌ More than three saturated colors in one interface
- ✅ Build hierarchy with color + letter-spacing + 1px lines
- ✅ Use dot patterns as "grayscale"
- ✅ Replace icons with keyboard hints

---

## 11. Self-check list

- [ ] Is every box a 1px line + stepped corners?
- [ ] Are all spacings multiples of 4?
- [ ] Are the only font sizes 12 / 24 (/36)?
- [ ] Is all motion steps, with durations as multiples of 83?
- [ ] On hover, is it a dot-pattern swap rather than a flat color transition?
- [ ] After switching themes, is anything still a hard-coded color?
- [ ] With images turned off, is the interface still complete and readable?
