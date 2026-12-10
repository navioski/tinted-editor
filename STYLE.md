# MEK.txt — Art Style Dossier

> Subject: Michael Alexander / **MEK.txt** (@michaelmicasso, Indonesia, b. 1990)
> Portfolio: mektxt.com ｜ Games: dos-age.com ｜ Studio: SANROK Studio
> This file is a style breakdown, intended for making original work in this workspace; it is not a template for copying his work.

---

## 1. In One Sentence

**DOS-era 1-bit / limited-colour pixels, painting Byzantine icons, martyrs, and old-master-print landscapes; text is both typography and image.**

MEK.txt's practice sits at the intersection of three lines: **pixel art (a daily piece since 2022)** + **type design (since 2013, MEK.type, much of it CC0)** + **DOS-style web / roguelike games (DOS-AGE)**.

## 2. Palette (Sampled Precisely)

| Role | Hex | Use |
|---|---|---|
| Black field | `#000000` | Default ground, 50%+ of the picture |
| Pure red | `#FF0000` | Foreground / "light" / flesh, the lead colour of chromostereopsis |
| Pure blue | `#0000FF` | Background / robes / depth, set against the red |
| Paper white | `#FDFFFF` / `#FFFFFF` | Highlights, crosses, text |
| Archive mint | `#BDD9D8` | Paper ground of the *Their Eyes…* series |
| Slate blue | `#5A72DF` | Water and sky in landscapes |
| Deep ink | `#081323` | Landscape shadows (instead of pure black) |
| Silver grey | `#A8B8C7` | Clouds, stone, midtones |
| Ochre brown | `#684C4D` | Earth, tree trunks, woodcut feel |
| Pale blue-white | `#D6E3F9` | Cool highlights |
| Site accent | `#3737FF` | Web interaction colour (token `--accent`) |

Rule: **no more than 4–6 solid colours per image**; greys are "mixed" with dithering, not with new colours. Red and blue appear together only in icon / Passion themes; everything else uses EGA-style earth tones plus blue.

## 3. Core Techniques

1. **1-bit or ≤16 colours + ordered dithering (Bayer 4×4 / 8×8)** for every gradient; edges are never anti-aliased; upscaling is integer-factor nearest-neighbour.
2. **Chromostereopsis**: pure `#FF0000` foreground over pure `#0000FF` background, with a 1px black outline at the red-blue boundary plus checkerboard / dither-dot transitions. The eye cannot focus, producing an illusion of "glowing, vibrating, receding" — this is his signature language (series *She Casted Red and Blue Shadows*, *Chromostereopsis Explorations*).
3. **Shape with planes, not outlines**: form is built from 2–3 steps of value plus dithered transitions; contour appears as 1px only at structural breaks.
4. **The pixel grid is the layout grid**: every element sits on the same pixel raster; borders, crosses, and halos are all 1px hard lines.
5. **Text as image / textmode**: self-made bitmap fonts "typeset" building facades, wall surfaces, and panels (the cathedral in *Chapter00.txt* = a character grid); text carries texture, structure, and narrative at once.
6. **Archive-plate layout**: small monospace type, captions, numbering (fig.1–fig.4), dates (1934–1982 / AD 174), two columns, marginal notes, cold clinical statistics (3 litres of blood lost, body temperature 104°F). The typography reads like a museum object label / a martyrology.
7. **Hand-drawn pixel art**: drawn pixel by pixel on a Wacom, taking cues from **Shin-Hanga** (Hiroshige-like composition, clouds, water) and **Romantic copperplate engraving**; not "retro game assets" — paintings.

## 4. Motif Library

- Byzantine / Orthodox icons: frontal, halo rings, cross-patterned robes, gold ground
- Martyrs and saints: eyes of innocence & piety (*Their Eyes are Often the Same*)
- Monastery columns, church facades, tombs, reliquaries (*Stylites*, *SEA•EO*)
- Repaintings of old-master oils (Rembrandt-like chiaroscuro, icon painting)
- Shin-Hanga / Romantic landscape: dead trees, sea, distant mountains, ruins
- Woodcut prints, medieval manuscripts, illuminated initials
- DOS UI / roguelike tiles / terminals, floppy disks, CRTs
- Deadpan humour: sacred imagery × internet meme ("doggo dog", "MY MOM IS SO AWESOME", GACHAMEK)

## 5. Composition

- **Frontal, centred, symmetrical**, icon-like; large black fields of empty space, a single highly saturated block as the "light source".
- One visual centre + a ring of geometric order (halo, radiating lines, arches, grid).
- High detail density but unified order: a graphic at a distance, pixels up close.
- Text as a second layer: set along the edges, tiny size, tight leading, all caps or monospace.

## 6. Type

Self-made pixel fonts are half the style: `MEKZANTINE` (serif pixel display, used for site headings), `MEKsans`, `MEKmode`, `Dosage Humanist` (a pixel humanist built for reading long text), `GROUT`, `MonoMEK`, `DINASTI`.
Traits: tall lowercase x-height, open counters, serifs as 1px steps, tight tracking; hard edges even at display sizes.

## 7. Web / Interaction Language (mektxt.com)

The whole site is a **DOS TUI**: `px-box` 1px pixel borders, notched / dithered corners, `[1][2][3]` keyboard navigation, `[S]` sidebar, `ESC` to switch between game and site, scanlines, dithered dissolve transitions, 8-bit sound effects, a pixel "Powered by" badge in the footer. Navigation is game UI.

## 8. Do / Don't

**Do**: limited colour, Bayer dithering, hard edges, 1px grid, working pixel by pixel by hand, archive-style typography, sacred and absurd side by side, type as graphic.

**Don't**: anti-aliasing, smooth gradients / blur, modern rounded cards, multicolour palettes, a 3D-rendered look, casual smooth AI illustration.

## 9. References (in this directory's `refs/`)

- `contact-sheet-40-works.png` — overview of 40 works
- `red-blue-icon.webp` — red-blue icon (the chromostereopsis signature)
- `martyr-plate.webp` — martyr archive plate (typography + 1-bit)
- `landscape.webp` — hand-drawn pixel landscape (Shin-Hanga influence)
- `textmode-cathedral.webp` — character-grid architecture + terminal narrative
- `x-banner.jpg` — X header: red icon + blue geometric rays
