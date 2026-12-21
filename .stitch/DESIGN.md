# Design System: Arjun P Shaji — Editorial Portfolio
**Project ID:** `projects/3833081134346712678`

## 1. Visual Theme & Atmosphere
A restrained, gallery-airy Swiss-editorial portfolio designed around warm paper surfaces, crisp hairline structure, and deep charcoal typography. The mood is calm, confident, and engineered — like a well-typeset architectural monograph rather than a neon developer template. Density is balanced (4/10), layout variance is offset asymmetric (7/10), and motion is tactile and understated (4/10). The palette harmonizes directly with Arjun's monochrome black-and-white portrait and the deep forest-green frame of his Invoice Builder project thumbnail.

## 2. Color Palette & Roles
- **Warm Alabaster** (`#F6F4EF`) — Primary page canvas background; eliminates sterile pure white glare and neon dark-mode tropes.
- **Crisp Paper** (`#FFFFFF`) — Elevated surface for project previews, contact action card, and selected interactive states.
- **Stone Wash** (`#ECE9E2`) — Subtle secondary surface for filter track backgrounds, tag fills, and framed image mats.
- **Charcoal Ink** (`#161616`) — Primary headings, display type, wordmark, and active indicator strokes (never pure `#000000`).
- **Graphite Body** (`#4A4A46`) — Long-form prose, descriptions, and experience bullet points with comfortable reading contrast (> 8:1 on canvas).
- **Warm Ash** (`#70706B`) — Metadata, dates, section indices, and secondary captions.
- **Stone Rule** (`#DBD7CE`) — 1px hairline structural dividers, border-top section separators, and crisp card outlines.
- **Botanical Pine** (`#1E4D3B`) — Single restrained accent color (44% saturation) for primary CTAs, active navigation state, focus rings, and current-role indicator. Hover/pressed state: **Deep Pine** (`#15382B`). Soft tint wash: **Pine Mist** (`#E6EEEA`).

## 3. Typography Rules
- **Display & Headlines:** `Manrope` (700–800 weight) — Tight tracking (`-0.03em` to `-0.04em`), controlled responsive scale (52–60px desktop hero down to 34px mobile). Hierarchy is built through weight, scale contrast, and spacing — never gradient text or glowing shadows.
- **Body:** `Manrope` (400–500 weight) — Relaxed leading (`1.6`), strict `65ch` max line measure, Graphite Body color (`#4A4A46`).
- **Labels & Tabular Metadata:** `JetBrains Mono` (400–500 weight, tabular figures) — Used sparingly for experience periods, project tech indices, section numbers (`01`, `02`, `03`), and keyboard/footer timestamps.
- **Banned:** `Inter`, generic serifs (`Times New Roman`, `Georgia`), gradient-masked text, and italic glowing display text.

## 4. Component Stylings
- **Buttons:** Flat architectural surfaces with zero outer glow. Primary button uses Botanical Pine (`#1E4D3B`) fill with crisp white text and gently rounded corners (`8px`). Secondary button uses transparent fill with 1px Stone Rule (`#DBD7CE`) stroke and Charcoal Ink text. Tactile press feedback via slight scale (`0.98`) and background darkening. Minimum tap target height `44px`.
- **Navigation Bar:** Clean, sticky top bar with opaque/subtle frosted Warm Alabaster background and a 1px bottom hairline rule (`#DBD7CE`). Minimal geometric monogram + name on the left, plain text nav links on the right, single Resume link/button. Zero floating glass pill bars.
- **Cards & Lists:** Use hairline borders and generous whitespace instead of heavy shadows or dark translucent boxes. Experience entries use a border-top editorial ledger row (date on the left, role/company and bullet points on the right) rather than glowing timeline dots. Project entries use a clean 2-column asymmetric split or staggered editorial showcase with crisp framed thumbnails, no dark gradient image fades covering the work.
- **Skill Filters & Matrix:** Text-tab filter strip with a crisp 2px Charcoal Ink underline indicator (not filled purple pills). Skills presented in a structured border-grid ledger rather than glowing floating icon tiles.
- **Inputs / Interactive Controls:** Copy-email control uses crisp hairline border, clear icon + label feedback, and subtle Pine Mist confirmation wash.
- **Loaders:** Clean editorial shimmer/skeleton layout or subtle indeterminate hairline progress bar — no full-screen cartoon Lottie loaders.

## 5. Layout Principles
- **Max-Width Containment:** Centered container capped at `1160px` (`maxWidth: 1160`) with generous responsive horizontal gutters (`24px` mobile, `48px` tablet/desktop).
- **Asymmetric Split Hero:** Left column carries concise headline, role, short bio statement, single primary CTA ("View Selected Work"), and one quiet text action ("Download CV"); right column frames Arjun's monochrome portrait in a clean, softly rounded (`12px`) vertical container with zero overlapping badges or glow rings.
- **Section Rhythm:** Distinct vertical breathing room (`80px–112px` between sections on desktop, `56px` on mobile) separated by clean 1px horizontal rules (`#DBD7CE`) and restrained numbered section headers.
- **No Overlapping Elements:** Every photo, chip, badge, and headline occupies its own clean spatial zone.
- **Single-Column Collapse:** Below `768px` (and clean tablet adaptation between `768px–960px`), every multi-column layout collapses gracefully with zero horizontal overflow.

## 6. Motion & Interaction
- **Physics & Curves:** Weighted deceleration (`Curves.easeOutCubic` / cubic-bezier `(0.22, 1, 0.36, 1)`), 180–260ms micro-transitions for hover/focus/tab switches.
- **No Gimmicks:** Custom trailing mouse cursor rings, glowing hover halos, blinking/pulsing text, and ambient background orbs are completely removed.
- **Subtle Feedback:** Crisp underline glides, subtle border-color transitions on cards, gentle image scale (`1.02`) on project preview hover, and smooth scroll-to-section navigation.

## 7. Anti-Patterns (Banned)
- No dark purple/violet/cyan neon palettes (`#0B0819`, `#A855F7`, `#7C3AED`, `#06B6D4`)
- No ambient radial glow orbs or frosted "liquid glass" pill containers
- No custom cursor dots or trailing aura rings
- No gradient-masked text or drop-shadow glowing typography
- No overlapping floating badges on portraits
- No emojis in UI copy or footer
- No AI copywriting clichés ("Extraordinary", "Elevate", "Seamless", "Next-Gen", "Unleash", "Building the future of...")
- No fabricated metrics or unverified statistics beyond what is already in the repository/Supabase data
- No 3-equal-card horizontal feature rows or centered generic hero layouts
- No `LABEL // YEAR` slash typography
