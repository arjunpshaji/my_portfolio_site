# Design System: Arjun P Shaji — Obsidian Gallery (Editorial Brutalism)
**Project ID:** `projects/3833081134346712678`
**Reference:** `https://gojett.framer.website/`

## 1. Visual Theme & Atmosphere
Cinema-grade editorial brutalism meeting Swiss contact-sheet discipline. Deep obsidian gallery ground (`#0E0E0E`), warm bone ink (`#EDEAE3`), razor-sharp `0px` architectural geometry, `1px` hairline structural grids, monumental edge-to-edge ultra-condensed display typography, and an abrupt full-width polarity inversion to Warm Bone (`#EDEAE3`) for the Experience section slicing diagonally back into the dark `LET'S TALK` footer.

## 2. Color Palette & Roles
- **Obsidian Ground** (`#0E0E0E`) — Primary dark gallery canvas
- **Elevated Slab** (`#151514`) — Subtle media frames and cell hover states
- **Warm Bone** (`#EDEAE3`) — Primary display ink, active tab/button fills, Experience polarity-flip surface
- **Muted Gray** (`#8A8A85`) — Monospace dates, indices, secondary metadata
- **Hairline on Dark** (`rgba(237, 234, 227, 0.14)`) — 1px cell dividers and slab frames
- **Hairline on Bone** (`rgba(14, 14, 14, 0.16)`) — 1px row dividers in the Experience section
- **Cinema Vermilion** (`#D9381E`) — Hero duotone portrait grading and micro square availability marker (no purple, violet, cyan, or neon glows)

## 3. Typography Rules
- **Display:** `Sofia Sans Extra Condensed` (variable weight `900`, uppercase, tight `0.84–0.94` line-height) — Monumental edge-to-edge masthead (`ARJUN P SHAJI`), section titles (`SELECTED WORK`, `EXPERIENCE`, `LET'S TALK`), continuous marquee ticker, and project/role headlines.
- **Body & Metadata:** `Martian Mono` (variable weight `400–500`, tabular figures) — Prose (`11.5–12px`, `1.6` leading), uppercase tracked nav links, dates, bracketed section labels (`[ INTRO ]`, `[ TOOLKIT ▪ CORE STACK ]`).

## 4. Component Stylings
- **Navbar:** `64px` sticky architectural bar with `1px` bottom & vertical cell dividers, featured `Latest work` thumbnail box, uppercase mono nav links, and `MENU` sheet trigger on compact widths.
- **Buttons:** Sharp `0px`-radius rectangular hairline buttons (`BrutalistButton`). The **only** circular UI elements on the entire page are the outlined `40px` `↗` arrow buttons in the Warm Bone Experience rows.
- **Work Slabs:** Tightly-butted `1px`-bordered asymmetric gallery slabs with crisp framed screenshots (zero dark gradient overlays covering the work) and a full-width `VIEW GITHUB ARCHIVE ↗` bar.
- **Toolkit Matrix:** Continuous edge-to-edge display marquee above sharp bordered filter tabs and a `4×3` / `3×4` / `2×6` contact-sheet hairline matrix with warm-bone monochrome logos that reveal color on hover.
- **Polarity Flip:** Full-width `#EDEAE3` Experience section with `#0E0E0E` ink, expandable rows, and a sharp diagonal wedge cut transitioning back into `#0E0E0E`.

## 5. Anti-Patterns (Banned)
- No purple/violet/cyan neon gradients, glassmorphism, glow orbs, or drop shadows
- No rounded cards or pill badges (`0px` corners everywhere except Experience circular `↗` triggers)
- No custom trailing mouse cursors or emojis
- No invented companies, fake metrics, or AI copywriting clichés
