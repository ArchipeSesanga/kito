# Kito logo – quick guide

## The idea
**The Gate.** A rounded doorway with a child (the orange dot) safe inside. It only opens at
the bottom, for the right person. It tells Kito's story – safe pickup at the gate.

## Folders
| Folder | What's inside |
|---|---|
| `colour/` | Main logo in brand colours: symbol, horizontal, stacked, plus `reversed` versions for dark backgrounds |
| `one-colour/` | Black and white versions (for printing, stamps, single-colour use) |
| `app-and-web/` | App icon (1024/512/192), Android maskable icon, favicon (`.ico`, `.svg`, PNGs) |

Use `kito-symbol-color-small.svg` below 32 px – its frame is thicker so the gap stays open.

## Colours
| Name | HEX | RGB | Use |
|---|---|---|---|
| Gate Purple | `#5C3E94` | 92, 62, 148 | The gate on light backgrounds, buttons, headers |
| Deep Purple | `#412B6B` | 65, 43, 107 | App icon background, dark sections |
| Spark Orange | `#F25912` | 242, 89, 18 | The child dot, small highlights, badges |
| Night | `#211832` | 33, 24, 50 | The name "kito", body text, dark backgrounds |
| White | `#FFFFFF` | 255, 255, 255 | Backgrounds, logo on purple/night |

**Readability:** white on Gate Purple, Deep Purple or Night is easy to read. **Spark Orange is
for shapes and highlights, not for normal text on white** (too low contrast) – use Night or
Gate Purple for text.

## Rules
- **Clear space:** keep empty space around the logo at least the width of the gate's frame.
- **Minimum size:** symbol 16 px (small version below 32 px); horizontal logo 96 px wide.
- **The dot is always orange** in the colour version (or the same colour as the gate in one-colour versions).
- **Don't:** stretch, rotate, add shadows or gradients, move the dot, close the gap,
  or swap the colours (orange gate / purple dot).

## Fonts
The name "kito" is drawn as shapes (no font file needed). For app text, a rounded or
geometric sans such as Inter or Nunito matches it well.

## Flutter
- App icon: put `app-and-web/kito-app-icon-1024.png` into Android Studio's *Image Asset* tool;
  use `kito-maskable.png` for the adaptive icon foreground/background.
- Theme: `ColorScheme.fromSeed(seedColor: Color(0xFF5C3E94))`, with `Color(0xFFF25912)` as the accent.

## Notes
- I can't check trademarks. Do a trademark search before using Kito publicly.
