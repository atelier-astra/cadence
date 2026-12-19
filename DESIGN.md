# Cadence — Design & Architecture Specification

> *Calm things, carefully made.* — Atelier Astra

Cadence v2.0.0 is built natively on the canonical [**Atelier Astra Design System**](https://github.com/atelier-astra/design-system).

---

## 1. Physical Surfaces & Materiality

Cadence ships with two first-class physical surfaces and zero decorative dark-only neon themes:

- **Archival Drafting Paper (Light):** Warm uncoated cotton canvas (`#F7F4ED`), linen navigation rail (`#EFECE3`), elevated crisp sheets (`#FCFBF7`), charcoal ink (`#1A1917`), warm stone secondary ink (`#6B655C`), and mineral accents (Drafting Ochre `#B4822A`, Forest Sage `#446E51`, Vermilion Clay `#C25236`, Drafting Slate `#4D6B7D`).
- **Matte Blackboard (Dark):** Mineral chalkboard slate canvas (`#171A19`), deeper rail (`#121514`), elevated sheets (`#1E2220`), warm chalk ink (`#F0ECE3`), chalk dust secondary ink (`#9B9F97`), and pastel chalk accents (Chalk Ochre `#E5B567`, Sage Chalk `#86B891`, Terracotta Chalk `#DF7A63`, Slate Chalk `#87ABC2`).

### Defaults & Translucency
- Fresh installs default to **Match macOS** (`.system`) with **100% Frosted** behind-window translucency (`NSVisualEffectView`, `.underWindowBackground` + `.sidebar`) and deterministic one-shot procedural grain (`StudioGrainOverlay`).
- Translucency intensity is continuously adjustable from `0% MATTE` to `100% FROSTED` via `StudioDraftingSlider`.
- Instant surface flip between Paper and Blackboard anytime via `⌥⌘T` or the rail footer control.

---

## 2. Shell, Rail & Chrome Craft

- **Window Geometry:** `1000 × 700pt` default launch size, `960 × 640pt` minimum, `.windowStyle(.hiddenTitleBar)`, transparent titlebar, movable by window background.
- **Collapsible Navigation Rail (`74pt` ↔ `204pt`):** Defaults collapsed (`74pt` icon rail centered strictly at `x = 37pt` below the traffic lights) and expands smoothly via `⌘\` or the sidebar toggle. Active rows use a crisp `2.5pt` vertical ink/chalk edge bar.
- **Focus Mode:** When typing begins, the sidebar rail, mode controls, and footer fade softly out of the way and restore immediately on pointer movement or session completion.
- **Mandatory macOS Chrome Rules:**
  - `ScrollView(showsIndicators: false)` everywhere (no legacy external-mouse scrollbar gutters).
  - `.focusEffectDisabled()` on every plain text field and focusable control.
  - Flat `0.75–1.0pt` hairline-ruled ledgers and joined horizontal index strips instead of nested card stacks.
- **Global Patterns:** `⌘K` Command Palette, 3-step upgrade-safe skippable Welcome Onboarding, and bottom `surfaceElevated` toast with reversible **`⌘Z` Undo** when clearing session history.

---

## 3. Motion & `0%` Idle CPU Contract

- **Zero Idle CPU:** No background aurora loops, no floating dust particles, and no continuously pulsing resting animations.
- **Active-Only Timelines:** The 60fps Ghost Pace Caret `TimelineView` mounts strictly while `phase == .running && effectivePaceWPM != nil && !reduceMotion`, and unmounts completely at rest or on completion.
- **Reduce Motion & Subtle Motion:** Both macOS `Reduce Motion` and the in-app `Subtle Studio Motion` toggle are honored everywhere.

---

## 4. M2 Minimal Brand Mark

Cadence's mark follows the Atelier Astra M2 spec across `AppIcon.icns`, in-app `StudioCadenceMark`, and inline web SVG:
- Matte mineral squircle (`#202423 → #181B1A → #121514`) with subtle deterministic chalk grain.
- Open rounded-square keycap outline and centered vertical typing caret in warm chalk (`#F1EDE4`).
- Single warm ochre (`#E5B567`) cadence beat dot nestled in the upper-right opening.

---

## 5. Audio & Typing Architecture

- **`CadenceCore` (Swift 6 Library):** Zero-dependency core models, curated English / Extended / Code word banks & quotes, pure typing metrics & char breakdown calculator, capture-isolated atomic JSON persistence, and lock-free 16-voice stereo `AVAudioEngine` procedural mechanical switch DSP (`Thock`, `Creamy`, `Clicky`, `Typewriter`, `Silent` + finish chime).
- **Capture Isolation:** `--export-screenshots <dir>` renders deterministic 2× Retina (`2000 × 1400`) Paper & Blackboard views with all `UserDefaults`, `preferences.json`, and `history.json` writes disabled.
