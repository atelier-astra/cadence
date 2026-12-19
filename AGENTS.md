# Cadence

## What it is
Native macOS typing studio built on the **Atelier Astra Design System** (Archival Drafting Paper & Matte Blackboard), with a zero-latency Monkeytype-inspired typing engine, 60fps active-only Ghost Pace Caret, 16-voice stereo procedural mechanical switch DSP, `⌘K` Command Palette, and strict `0%` idle CPU motion.

## Where it runs
- Mac only: `/Applications/Cadence.app` (bundle id `com.atelierastra.cadence`, Universal `arm64` + `x86_64`, macOS 14.0+).
- Local persistence: `~/Library/Application Support/Cadence/{history,preferences}.json`.
- Zero network calls; 100% offline.

## Stack
- Swift 6 (`swiftLanguageModes: [.v6]`), SwiftUI, AppKit (`NSEvent` local key monitor, `NSVisualEffectView`), `AVAudioEngine` (`AVAudioSourceNode` stereo procedural DSP), CoreGraphics (pure Swift M2 `.icns` icon generator).
- Zero third-party SwiftPM dependencies.

## Layout
- `Package.swift`: SwiftPM manifest (`CadenceCore` library, `Cadence` executable, `CadenceCoreTests`).
- `Scripts/build_app.sh`: Release build (`--universal`, `install`) + M2 icon generation + `.app` assembly + strict ad-hoc/identity codesign.
- `Scripts/package_dmg.sh`: Universal compressed UDZO `.dmg` packager + `SHA256SUMS.txt`.
- `Scripts/generate_icon.swift`: Pure CoreGraphics M2 Retina `AppIcon.iconset` generator.
- `Sources/CadenceCore/`: Pure Swift 6 models (`TypingModels`), `WordBank`, `TypingMetrics`, capture-isolated `CadencePersistence`, and 16-voice `MechanicalSoundEngine`.
- `Sources/Cadence/`: `CadenceApp`, `State/TypingViewModel`, and Paper & Blackboard `Views/` (`StudioPalette`, `StudioMotion`, `MainView`, `TypingStageView`, `ResultsView`, `HistoryView`, `SettingsView`, `CommandPaletteView`, `OnboardingOverlayView`, `ScreenshotExporter`).
- `Tests/CadenceCoreTests/`: Core metrics, translucency formulas, upgrade-safe decoding, word bank, and capture-isolation tests.
- `docs/`: Light-first Archival Paper GitHub Pages website (`index.html`, `site.css`, `site.js`, 2× Retina screenshots).

## Run & test
- Release unit tests: `swift test -c release --disable-sandbox`
- Build & install local app: `./Scripts/build_app.sh install`
- Package Universal DMG: `./Scripts/package_dmg.sh --universal`
- Export headless 2× Retina screenshots: `build/Cadence.app/Contents/MacOS/Cadence --export-screenshots docs/screenshots`

## Deploy
- GitHub: `git@github.com:atelier-astra/cadence.git` (remote `origin`), GitHub Pages on `main /docs`.
- Homebrew Cask: `atelier-astra/homebrew-tap` (`Casks/cadence.rb`).
- Umbrel Forgejo mirror: `ssh://git@100.79.4.107:2223/atelier-astra/cadence.git` (remote `forgejo`).

## Conventions
- Honor `/Users/astra/projects/design-system` tokens, `0%` idle CPU contract, hidden scrollbar gutters, `.focusEffectDisabled()`, and upgrade-safe `CadencePreferences` decoding.
- Keep `MechanicalSoundEngine` audio render callback allocation-free and lock-safe (`OSAllocatedUnfairLock.withLockUnchecked`).
- Keep `--export-screenshots` strictly capture-isolated (never mutates `UserDefaults`, `preferences.json`, or `history.json`).
