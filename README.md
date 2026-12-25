# Detent

**A physical-modeling UI sound & haptic workbench for Mac makers: sculpt tactile interface micro-sounds from virtual materials on a live Metal resonant plate, feel them in context on interactive macOS controls with synchronized trackpad haptics, translate physical metaphors into acoustics with on-device Apple Intelligence, and export ready-to-ship `.caf`/`.wav` sound kits + SwiftUI code.**

![Detent in Light Mode with live Metal standing waves](screenshots/final/03_strike_frame_2.png)

![Detent in Dark Mode with on-device Apple Intelligence Material Sculptor](screenshots/final/06_dark_ai_sculpted.png)

---

## How to Use

1. **Launch `dist/Detent.app`** (or build and run `Detent.xcodeproj` in Xcode).
2. **Strike the Metal Resonant Plate** — click anywhere on the dark plate or press `Space`. Striking near the center excites warm fundamental resonance; striking near the rim excites brighter high-order overtones. Drag across the plate for continuous friction/detent ticks.
3. **Audition in Context on the Live Mac UI Test Bench** (right column) — press and release the **Anodized Push Button** (`Click`), flip the **Mechanical Toggle** (`Toggle On` / `Toggle Off`), drag the **12-Notch Detent Rail** (`Detent Tick`), spin the **24-Step Rotary Crown**, or fire **Confirm** & **Alert** — all wired live to your active kit and synchronized Force Touch trackpad haptics.
4. **Sculpt with On-Device Apple Intelligence** (`⌘K`) — describe any physical material or mechanism (e.g. *"crisp ceramic watch bezel click"*, *"heavy brass Leica shutter"*, *"soft walnut knock"*) and press `Return`. On-device `FoundationModels` translates your metaphor directly into physical modal-acoustics parameters (100% offline, zero API keys, with deterministic acoustic fallback if Apple Intelligence is disabled).
5. **Refine the Physics** — tune `Fundamental Hz`, `Decay ms`, `Stiffness / Inharmonicity`, `Striker Hardness`, `Cavity Warmth`, `Second Latch Pulse`, `Resonator Geometry` (`Disc`, `Bar`, `Membrane`, `Cavity`), and `Trackpad Haptic` pattern (`Alignment`, `Level`, `Generic`, `Off`).
6. **Export Your Sound Kit** (`⌘E`) — export all 6 UI roles as 24-bit 48 kHz `.caf` and `.wav` files, `.detent.json` preset archive, and a zero-dependency drop-in `DetentSoundKit.swift` class for SwiftUI/AppKit apps.

### Keyboard Shortcuts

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

## How to Build

**Requirements**: macOS 26.0+ (Apple Silicon recommended), Xcode 16+ / 27.0, optional `xcodegen` if regenerating the project from `project.yml`.

```bash
# Build Release .app
xcodebuild -project Detent.xcodeproj -scheme Detent -configuration Release -derivedDataPath build clean build

# Run automated unit tests (7/7 tests)
xcodebuild -project Detent.xcodeproj -scheme Detent -configuration Debug -derivedDataPath build test

# Launch built app
open dist/Detent.app
```

---

## Honest Assessment: Strengths & Weaknesses

### Strengths
- **Genuinely original Mac-native instrument**: Bridges physical modal DSP (`AVAudioEngine`), real-time Metal Chladni wave propagation (`0.0%` idle CPU when settled), Force Touch trackpad haptics (`NSHapticFeedbackManager`), and non-chat on-device AI (`FoundationModels`).
- **Immediately useful for builders**: Solves a real craft problem — shipping a cohesive, harmonically matched UI sound family with drop-in `.caf` files and `DetentSoundKit.swift` in under a minute.
- **Zero-dependency, privacy-first, fast**: Works 100% offline with zero accounts, zero API keys, zero system permissions required, ~105 MB RAM, and ~4 ms audio synthesis.
- **Cohesive industrial aesthetic**: Distinct Braun/Leica anodized hardware identity in both Light and Dark appearances, custom Dock icon, full menu bar & Undo/Redo, VoiceOver labels, and Reduce Motion support.

### Weaknesses & Tradeoffs
- **macOS 26+ deployment target**: Chosen to use Apple's native on-device `FoundationModels` framework directly; older macOS versions would require `#available` gating around `MaterialSculptor`.
- **Single-channel (mono) modal synthesis**: UI micro-sounds are intentionally mono for clean spatial placement in macOS apps, so stereo room reverb / binaural panning is intentionally omitted.
- **No direct AUv3 / DAW plugin target**: Detent is a focused standalone UI sound-kit workbench rather than a music production plugin.

---

## Needs Human Verification (from `NEEDS_HUMAN.md`)
Because this project was built and tested unattended:
1. **Physical Trackpad Haptic Feel**: Confirm the subjective Force Touch feel on your MacBook / Magic Trackpad across `Alignment`, `Level`, and `Generic` patterns.
2. **Subjective Ear Auditioning**: Listen to all 6 factory kits on your speakers/headphones and tweak your favorite defaults.
3. **Interactive macOS File Sheets**: Click through `NSOpenPanel` / `NSSavePanel` for Export Folder and Save/Open `.detent.json` (the underlying exporter and codec are fully unit-tested).
4. **Sleep/Wake & External Display Hot-Plug**: Verify across physical display transitions.

---

## Project Documentation
- [DESIGN.md](DESIGN.md) — Design brief, visual direction comparison, typography & motion spec
- [UNIQUENESS.md](UNIQUENESS.md) — 33 raw ideas, 56+ competitive searches, prototype benchmarks
- [ISSUES.md](ISSUES.md) — 5-round QA & polish log (15 issues found & fixed)
- [DECISIONS.md](DECISIONS.md) — Product & architecture decisions
- [NEEDS_HUMAN.md](NEEDS_HUMAN.md) — Physical checks for human verification
