# Cadence

## What it is
Native macOS typing test and speed studio inspired by Monkeytype, built in Swift 6 / SwiftUI / AppKit / `AVAudioEngine` with Liquid Glass & Swiss Horology visuals, a 60fps Ghost Pace Caret, and real-time procedural mechanical keyboard switch sound synthesis.

## Where it runs
- Mac only: `/Applications/Cadence.app` (bundle id `com.cadence.studio.mac`).
- Local persistence: `~/Library/Application Support/Cadence/{history,preferences}.json`.
- Zero network calls; 100% offline.

## Stack
- Swift 6, SwiftUI, AppKit (`NSEvent` local key monitor, `NSVisualEffectView`), `AVAudioEngine` (`AVAudioSourceNode` stereo procedural DSP), CoreGraphics (pure Swift `.icns` icon generator).
- macOS 14+, arm64, ad-hoc signed. Zero third-party SwiftPM dependencies.

## Layout
- `Package.swift`: SwiftPM manifest (`Cadence` executable target).
- `Scripts/build_app.sh`: Release build + icon generation + `.app` bundle assembly + ad-hoc codesign.
- `Scripts/generate_icon.swift`: Pure CoreGraphics Retina `AppIcon.icns` generator.
- `Sources/Cadence/CadenceApp.swift`: WindowGroup (`960×660`, min `860×600`), hidden titlebar, keyboard shortcuts.
- `Sources/Cadence/Audio/MechanicalSoundEngine.swift`: 16-voice lock-free stereo mechanical switch DSP (`Thock`, `Creamy`, `Clicky`, `Typewriter`, `Silent`) + finish chime.
- `Sources/Cadence/Models/{Theme,TypingModels,WordBank}.swift`: 6 themes, test modes/results/preferences models, curated English/Extended/Code word banks & quotes.
- `Sources/Cadence/State/TypingViewModel.swift`: Zero-latency typing state machine, per-second WPM/Raw/Errors sampler, PB tracking, Ghost Pace WPM computation.
- `Sources/Cadence/Views/`: `MainView`, `TypingStageView`, `ResultsView`, `HistoryView`, `SettingsView`, `LiquidGlassStyle`, `ScreenshotExporter`.

## Run & test
- Build Release app: `./Scripts/build_app.sh`
- Verify signature: `codesign --verify --deep --strict build/Cadence.app`
- Export headless Retina screenshots: `build/Cadence.app/Contents/MacOS/Cadence --export-screenshots /tmp/cadence-shots`
- Install to `/Applications`: `rm -rf /Applications/Cadence.app && cp -R build/Cadence.app /Applications/Cadence.app && open /Applications/Cadence.app`

## Deploy
- Local Mac install (`/Applications/Cadence.app`).
- Git primary on Umbrel Forgejo (`ssh://git@100.79.4.107:2223/atelier-astra/cadence.git`, remote `forgejo`), synced by `aa-sync.sh`.

## Conventions
- Keep audio render callback allocation-free and lock-safe (`OSAllocatedUnfairLock.withLockUnchecked`).
- Preserve deterministic monospaced word layout in `TypingStageView` so both the active smooth caret and 60fps Ghost Pace Caret align to sub-pixel glyph positions.
- Keep `CadencePreferences` decoding backward-compatible with `decodeIfPresent` defaults.

## Gotchas
- `Scripts/build_app.sh` sets `CLANG_MODULE_CACHE_PATH=/tmp/cadence-module-cache` and `--disable-sandbox` so builds work cleanly in restricted agent shells.
- `NSEvent.addLocalMonitorForEvents(matching: .keyDown)` intentionally ignores events when `firstResponder is NSTextView` and when `⌘` is held so menu shortcuts and text inputs work normally.

## Current state (2026-11-27)
- v1.0 built, strict-codesigned, installed at `/Applications/Cadence.app`, and moved into `~/Projects/cadence`.
- Includes borderless floating typing stage over 60fps living Liquid Glass aurora, 60fps Ghost Pace Caret (`PB · Avg · Custom · Off`), 5 procedural switch profiles, interactive WPM/Raw/Errors results chart, Personal Best matrix, and 6 themes.
