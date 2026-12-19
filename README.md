# Cadence — by Atelier Astra

*Calm things, carefully made.*

**Cadence** is a native macOS typing studio inspired by Monkeytype — built in pure Swift 6, SwiftUI, AppKit, and `AVAudioEngine` under the canonical [**Atelier Astra Design System**](https://github.com/atelier-astra/design-system) (**Archival Drafting Paper** & **Matte Blackboard**). Zero third-party dependencies, strictly **`0%` idle CPU**, 60fps active-only Ghost Pace Caret, 16-voice stereo procedural mechanical switch acoustics, and instant **`⌘K`** Command Palette.

🌐 **Website:** [atelier-astra.github.io/cadence](https://atelier-astra.github.io/cadence/)

| Typing Stage (Archival Paper) | Results & Curve | History & Personal Bests |
| :---: | :---: | :---: |
| ![Typing Stage — Archival Paper](docs/screenshots/cadence-paper-type.png) | ![Results & Curve — Archival Paper](docs/screenshots/cadence-paper-results.png) | ![History — Archival Paper](docs/screenshots/cadence-paper-history.png) |

| Matte Blackboard (`⌥⌘T`) | Command Palette (`⌘K`) | Studio Preferences (`⌘,`) |
| :---: | :---: | :---: |
| ![Typing Stage — Matte Blackboard](docs/screenshots/cadence-blackboard-type.png) | ![Command Palette](docs/screenshots/cadence-paper-palette.png) | ![Preferences — Matte Blackboard](docs/screenshots/cadence-blackboard-settings.png) |

## Install via Homebrew (Recommended · macOS 14.0+ Universal)

```bash
brew tap atelier-astra/tap
brew trust atelier-astra/tap
brew install --cask atelier-astra/tap/cadence
```

*(Ad-hoc signed: if macOS Gatekeeper prompts on first launch, clear quarantine once with `xattr -cr /Applications/Cadence.app`.)*

Upgrade anytime with `brew upgrade --cask cadence`.

### Manual Download (DMG)

1. Download **`Cadence-2.0.0.dmg`** from [GitHub Releases](https://github.com/atelier-astra/cadence/releases/latest).
2. Open the disk image and drag **Cadence.app** into **Applications**.
3. **First launch note (ad-hoc signed):** If macOS Gatekeeper blocks the first launch, clear quarantine once:
   ```bash
   xattr -cr /Applications/Cadence.app
   open /Applications/Cadence.app
   ```

## Studio Capabilities

- **Zero-Latency Typing Engine**: `Time` (`15s · 30s · 60s · 120s`), `Words` (`10 · 25 · 50 · 100`), curated `Quote`, and free-flow `Zen` modes with Punctuation (`@ punct`), Numbers (`# nums`), Capital Letters (`Aa caps` lowercase-only toggle), and `English · Extended · Code` word banks.
- **60fps Active-Only Ghost Pace Caret**: Race your Personal Best (`PB`), recent average (`Avg`), or custom WPM (`30–180`) with live pace delta feedback. Unmounts completely at rest for **`0%` idle CPU**.
- **16-Voice Procedural Mechanical Switch DSP**: Allocation-free stereo `AVAudioEngine` synthesizer with **Thock**, **Creamy**, **Clicky**, **Typewriter**, and **Silent** profiles — subtle QWERTY stereo panning, distinct spacebar/backspace acoustics, and zero bundled audio files.
- **Dual Physical Surfaces & Frosted Translucency**: Defaults to **Match macOS** with **100% Frosted** behind-window blur (adjustable to `0% Matte` via `StudioDraftingSlider`) and instant **`⌥⌘T`** switching between **Archival Drafting Paper** and **Matte Blackboard**.
- **Honest Analytics & Reversible Safety**: Interactive WPM / Raw / Errors drafting curve, keystroke composition ruler, Personal Best matrices, click-to-inspect History curves, targeted missed-word drills, and **`⌘Z` Undo** when clearing history. All data lives locally in `~/Library/Application Support/Cadence/`.

## Shortcuts

| Shortcut | Action |
| :--- | :--- |
| `Tab` / `⌘R` | Instant restart |
| `⌥⌫` | Clear current word |
| `⇧⌘R` | Repeat exact same words |
| `⌘K` | Open Command Palette |
| `⌥⌘T` | Flip Archival Paper / Matte Blackboard |
| `⌘\` | Collapse / expand sidebar rail (`74pt` ↔ `204pt`) |
| `⌘G` | Toggle frosted behind-window surface |
| `⌘M` | Mute / unmute switch acoustics |
| `⌘,` | Open / close Preferences |
| `⌘Z` | Undo clear history |

## Build, Test & Package from Source

Requires macOS 14.0+ and Xcode / Swift 6 toolchain:

```bash
swift test -c release
chmod +x Scripts/build_app.sh Scripts/package_dmg.sh
./Scripts/build_app.sh install
open /Applications/Cadence.app
```

Package a Universal (`arm64` + `x86_64`) `.dmg` with `SHA256SUMS.txt`:

```bash
./Scripts/package_dmg.sh --universal
```

## License

MIT © 2026 Atelier Astra. See [LICENSE](LICENSE).
