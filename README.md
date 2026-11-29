# Cadence — by Atelier Astra

*Calm things, carefully made.*

A native macOS typing studio inspired by Monkeytype, built in Swift 6 + SwiftUI + AppKit + `AVAudioEngine` under a **Liquid Glass & Swiss Horology** design system.

## Screenshots

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/cadence-type.png" alt="Cadence Typing Stage with Ghost Pace Caret" />
      <br /><sub><strong>Borderless Typing Stage</strong> — Smooth Gliding Caret &amp; 60fps Ghost Pace Caret</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/cadence-results.png" alt="Cadence Results Curve" />
      <br /><sub><strong>Results &amp; Curve</strong> — WPM / Raw / Errors Chart &amp; Horological Accuracy Dial</sub>
    </td>
  </tr>
  <tr>
    <td align="center" colspan="2">
      <img src="docs/screenshots/cadence-settings.png" alt="Cadence Studio Preferences" width="76%" />
      <br /><sub><strong>Studio Preferences (⌘,)</strong> — Procedural Switch Profiles, Ghost Pace &amp; Desktop Glass</sub>
    </td>
  </tr>
</table>

## Features

- **Zero-Latency Monkeytype Engine**: `Time` (`15s · 30s · 60s · 120s`), `Words` (`10 · 25 · 50 · 100`), `Quote`, and `Zen` modes, with Punctuation (`@`), Numbers (`#`), Capital Letters (`Aa caps` toggle for lowercase-only typing), and `English · Extended · Code` word banks.
- **60fps Ghost Pace Caret**: Race your Personal Best (`PB`), Recent Average (`Avg`), or a custom target WPM (`30–180`) with a live pace delta readout.
- **Procedural Mechanical Switch DSP**: 16-voice stereo `AVAudioEngine` synthesizer with **Thock**, **Creamy**, **Clicky**, **Typewriter**, and **Silent** profiles — zero audio asset files, subtle stereo QWERTY panning, and distinct spacebar/backspace acoustics.
- **Liquid Glass & 6 Living Themes**: *Kyoto Slate*, *Serika Dark*, *Alpine Dawn*, *Nordic Frost*, *Midnight Cedar*, and *Orbital Violet*, plus translucent frosted desktop glass (`⌘G`).
- **Offline-First History & Personal Bests**: Local persistence under `~/Library/Application Support/Cadence/`.

## Build & Install

```bash
./Scripts/build_app.sh
# Install to /Applications/Cadence.app:
cp -R build/Cadence.app /Applications/Cadence.app
open /Applications/Cadence.app
```

## Shortcuts

| Shortcut | Action |
| --- | --- |
| `Tab` / `⌘R` | Instant restart |
| `⌥⌫` | Clear current word |
| `⌘⇧R` | Repeat exact same words |
| `⌘M` | Mute / Unmute mechanical switch audio |
| `⌘G` | Toggle Translucent Desktop Glass |
| `⌘,` | Open / Close Studio Preferences |
| `⌘1` – `⌘3` | Switch tabs (`Type · History · Settings`) |
