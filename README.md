<p align="center">
  <img src="design/icon/icon_256.png" width="112" height="112" alt="Detent App Icon" />
</p>

<h1 align="center">Detent</h1>

<p align="center">
  <strong>A physical-modeling UI sound &amp; haptic workbench for Mac makers.</strong><br/>
  Sculpt tactile interface micro-sounds on a live Metal resonant plate, feel them on interactive macOS controls with synchronized trackpad haptics, translate physical metaphors into acoustics with on-device Apple Intelligence, and export ready-to-ship <code>.caf</code>/<code>.wav</code> sound kits + SwiftUI code.
</p>

<p align="center">
  <img alt="macOS 26+" src="https://img.shields.io/badge/macOS-26%2B-141413?style=flat-square" />
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6.0-D9481E?style=flat-square" />
  <img alt="Metal" src="https://img.shields.io/badge/Metal-Chladni%20Waves-141413?style=flat-square" />
  <img alt="MIT License" src="https://img.shields.io/badge/License-MIT-D9481E?style=flat-square" />
</p>

---

![Detent in Light Mode with live Metal standing waves](screenshots/final/03_strike_frame_2.png)

![Detent in Dark Mode with on-device Apple Intelligence Material Sculptor](screenshots/final/06_dark_ai_sculpted.png)

---

## Features

- **Physical Modal Acoustics (`AVAudioEngine`)** — 6-mode coupled resonator bank (`Disc`, `Bar`, `Membrane`, `Cavity`), striker impulse transient, cavity warmth, secondary latch/chord pulse, and organic per-hit micro-variation so repeated clicks never sound mechanical.
- **Live Metal Resonant Plate** — Real-time Chladni standing-wave fragment shader radiating from the exact `(x, y)` strike point, with per-material surface sheen and `0.0%` idle GPU/CPU usage once waves decay.
- **Live Mac UI Test Bench** — Audition all 6 roles in context on an Anodized Push Button, Mechanical Rocker Toggle, 12-Notch Detent Rail, 24-Step Rotary Crown, and Confirm/Alert hardware triggers with synchronized `NSHapticFeedbackManager` trackpad haptics.
- **On-Device Material Sculptor (`FoundationModels`)** — Describe any physical material or mechanism (e.g. *"crisp ceramic watch bezel click"*, *"heavy brass Leica shutter"*) to generate bounded modal-acoustics parameters 100% offline with zero API keys, plus deterministic acoustic fallback.
- **One-Click Sound Kit Export (`⌘E`)** — Export all 6 UI roles as 24-bit 48 kHz `.caf` and `.wav` files, `.detent.json` preset archive, and a zero-dependency drop-in `DetentSoundKit.swift` class for SwiftUI/AppKit apps.
- **6 Factory Material Kits** — *Anodized Aluminum*, *Kyoto Ceramic*, *Leica Brass*, *Frosted Glass*, *Oiled Walnut*, and *Spring Steel*.

---

## Quick Start & Build

**Requirements**: macOS 26.0+ (Apple Silicon recommended) and Xcode 16+ / 27.0.

```bash
# Clone & open in Xcode
open Detent.xcodeproj

# Or build Release from the command line
xcodebuild -project Detent.xcodeproj -scheme Detent -configuration Release -derivedDataPath build build
open build/Build/Products/Release/Detent.app

# Run the automated unit test suite
xcodebuild -project Detent.xcodeproj -scheme Detent -configuration Debug -derivedDataPath build test
```

> If you add or remove source files in `Sources/Detent/`, regenerate `Detent.xcodeproj` using [`xcodegen`](https://github.com/yonaskolb/XcodeGen) (`xcodegen generate`).

---

## Keyboard Shortcuts

| Shortcut | Action |
|---|---|
| `Space` | Strike Resonant Plate |
| `⌘1` – `⌘6` | Switch between Click, Toggle On, Toggle Off, Detent Tick, Confirm, Alert |
| `⇧⌘P` | Audition all 6 roles in sequence |
| `⌘K` | Focus on-device Material Sculptor |
| `⌘R` | Mutate physical character |
| `⌘Z` / `⇧⌘Z` | Undo / Redo |
| `⌘M` | Mute / Unmute audio |
| `⌘E` | Export Sound Kit (`.caf`, `.wav`, `DetentSoundKit.swift`) |
| `⇧⌘C` | Copy `DetentSoundKit.swift` to clipboard |
| `⌘O` / `⌘S` | Open / Save `.detent.json` kit file |

---

## Project Architecture

```text
Sources/Detent/
├── Models/AcousticModels.swift      # SoundRole, MaterialGeometry, AcousticPatch, 6 factory SoundKits
├── Audio/ModalSynthesizer.swift     # Pure Swift 6-mode physical modal DSP synthesizer
├── Audio/AudioPlaybackEngine.swift  # 4-voice polyphonic AVAudioEngine + NSHapticFeedbackManager sync
├── Metal/ResonantPlateShaders.metal # Chladni standing-wave Metal shader with per-material sheen
├── Metal/ResonantPlateView.swift    # MTKView bridge (pauses cleanly to 0% idle GPU/CPU)
├── AI/MaterialSculptor.swift        # On-device FoundationModels @Generable sculptor + keyword fallback
├── Export/KitExporter.swift         # 24-bit .caf/.wav + .detent.json + DetentSoundKit.swift generator
├── State/DetentStore.swift          # @Observable state, Undo/Redo, kit I/O, appearance
└── Views/                           # Braun/Leica Light & Dark hardware UI & Live Test Bench
```

---

## Honest Assessment: Strengths & Weaknesses

### Strengths
- **Uniquely Mac-native instrument**: Combines physical modal DSP, real-time Metal standing-wave graphics (`0.0%` idle CPU), trackpad haptics, and non-chat on-device AI.
- **Immediately useful for builders**: Ship a harmonically cohesive UI sound family with `.caf` assets and `DetentSoundKit.swift` in under a minute.
- **Privacy-first & offline**: Zero accounts, zero API keys, zero network requests, zero system permissions required.

### Weaknesses & Tradeoffs
- **macOS 26+ deployment target**: Chosen to use Apple's on-device `FoundationModels` directly; supporting older macOS releases would require `#available` gating.
- **Mono UI synthesis**: Micro-sounds are intentionally mono for clean spatial placement in macOS apps; stereo room reverb is omitted.
- **Standalone app only**: Not an AUv3 DAW plugin.

---

## Documentation & Community

- [DESIGN.md](DESIGN.md) — Design brief, 3 visual direction mockups, typography & motion spec
- [UNIQUENESS.md](UNIQUENESS.md) — Prior-art research & prototyping benchmarks
- [ISSUES.md](ISSUES.md) — 5-round QA & polish log
- [DECISIONS.md](DECISIONS.md) — Architecture & product decisions
- [NEEDS_HUMAN.md](NEEDS_HUMAN.md) — Physical trackpad/audio verification checklist
- [CONTRIBUTING.md](CONTRIBUTING.md) · [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) · [SECURITY.md](SECURITY.md)

## License

MIT License — Copyright © 2026 iLyas Bakouch (`isbkch@gmail.com`). See [LICENSE](LICENSE).
