# Changelog

All notable changes to **Cadence** are documented here.

## [2.0.0] — 2026-12-19

### Redesigned on the Atelier Astra Design System
- **Dual Physical Surfaces:** Replaced legacy dark-only neon themes with **Archival Drafting Paper (Light)** and **Matte Blackboard (Dark)**, defaulting to **Match macOS** (`.system`) with **100% Frosted** adjustable translucency (`StudioDraftingSlider`, `0% MATTE → 100% FROSTED`) and instant `⌥⌘T` toggling.
- **Collapsible Navigation Rail (`74pt` ↔ `204pt`):** Defaults to a compact `74pt` centered icon rail (`⌘\` expands to `204pt`) with crisp `2.5pt` left-edge active indicator bars and distraction-free dimming while typing.
- **Flat Hairline-Ruled Ledgers & Drafting Instruments:** Redesigned Typing Stage, Results Curve, History & Personal Bests, and split Preferences with `DraftingRulerMeter`, `StudioSegmentedControl`, `StudioDraftingSlider`, `StudioStampBadge`, and joined 4-cell metric index strips.
- **Strict `0%` Idle CPU Motion Contract:** Removed continuous 45fps background aurora loops and resting pulse timers; mounted 60fps Ghost Pace Caret and active hairline border beams strictly when active while honoring macOS `Reduce Motion` and `Subtle Studio Motion`.
- **Keyboard-First Studio Workflows:** Added `⌘K` Command Palette, 3-step upgrade-safe skippable Welcome Onboarding, click-to-inspect History session curves, and reversible **`⌘Z` Undo** when clearing history.
- **M2 Minimal Brand Mark:** New matte mineral squircle icon with open warm-chalk keycap, centered vertical typing caret, and warm ochre cadence beat across `AppIcon.icns`, in-app `StudioCadenceMark`, and web SVG.
- **Architecture & Distribution:** Extracted testable Swift 6 `CadenceCore` library with unit tests (`swift test -c release`), added Universal (`arm64` + `x86_64`) `.dmg` packaging, automated 2× Retina Paper & Blackboard screenshot export, Archival Paper web landing page, and Homebrew 7 Cask distribution under `atelier-astra/tap`.

## [1.0.0] — 2026-11-27

- Initial native macOS typing studio with Time / Words / Quote / Zen modes, 60fps Ghost Pace Caret, 16-voice stereo procedural mechanical switch DSP (`Thock`, `Creamy`, `Clicky`, `Typewriter`, `Silent`), Capital Letters toggle, Personal Best matrix, and local JSON persistence.
