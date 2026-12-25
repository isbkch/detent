# Detent — Design Brief

## 1. The Feeling
**Detent** feels like picking up a precision Braun desktop instrument or turning the machined brass aperture ring of a Leica lens. It is calm, physical, dryly exact, and deeply satisfying to touch. Every click has weight, every slider has mechanical resistance, and every sound visibly ripples through the material you sculpted.

## 2. The Signature Moment
Within 3 seconds of opening Detent, you click anywhere on the dark bead-blasted **Metal Resonant Plate** (or press `Space`, or flip the live **Mechanical Toggle** on the Test Bench):
- A real-time **Metal wave-propagation shader** sends concentric modal standing waves radiating from the exact `(x, y)` strike point across the virtual material surface.
- Simultaneously, a zero-latency **physical modal synthesizer (`AVAudioEngine`)** excites 6 coupled acoustic modes + striker transient + cavity resonance with subtle organic micro-variation so no two strikes ever sound mechanical.
- Simultaneously, the Mac trackpad fires a synchronized **Taptic detent (`NSHapticFeedbackManager`)**.
- Striking the center excites warm fundamental resonance; striking the rim excites crisp metallic overtones — just like tapping a real piece of anodized aluminum, ceramic, walnut, glass, or brass.

## 3. Core Interaction & Workflow
- **Left Rail — Sound Kit Roles**: A cohesive kit of 6 UI roles (`Click`, `Toggle On`, `Toggle Off`, `Detent Tick`, `Confirm`, `Alert`) tuned to share one physical material family. Switch kits (`Anodized Aluminum`, `Kyoto Ceramic`, `Leica Brass`, `Frosted Glass`, `Oiled Walnut`, `Tactile Spring Steel`), or create/save/open `.detent` kit files.
- **Center Stage — Resonant Plate & Physics Bench**:
  - **Metal Resonant Plate**: Direct tactile strike surface (click anywhere, drag for continuous friction/detent ticks, press `Space`). Displays live 2D standing-wave interference, strike-point velocity, and real-time synthesized waveform + 6-mode partial spectrum.
  - **On-Device Material Sculptor** (`FoundationModels`): A single sleek hardware command bar — not a chat box — where typing a physical metaphor (*"matte titanium latch"*, *"soft ceramic tea cup tap"*, *"vintage camera shutter"*) translates directly into bounded modal acoustics parameters on-device with zero API keys.
  - **Acoustic Parameter Matrix**: 6 physical controls (`Fundamental Hz`, `Stiffness / Inharmonicity`, `Decay ms`, `Striker Hardness`, `Cavity Warmth`, `Organic Variation`) + **Material Geometry** selector (`Disc`, `Bar`, `Membrane`, `Hollow Cavity`) + **Haptic Pattern** selector (`Alignment`, `Level Change`, `Generic`, `Off`).
- **Right Rail — Live Mac UI Test Bench**: Separated by etched hairline channels (never repetitive card stacks), housing 5 real interactive macOS controls wired directly to the active Sound Kit:
  1. **Anodized Push Button** (`Click` on press + subtle release micro-click)
  2. **Mechanical Rocker Toggle** (`Toggle On` / `Toggle Off` with physical spring travel)
  3. **12-Notch Detent Rail** (`Detent Tick` + haptic tick at each discrete notch)
  4. **Knurled Rotary Crown** (`Detent Tick` across 24 radial steps)
  5. **State Triggers** (`Confirm` & `Alert` with hardware LED indicators)
- **One-Click Kit Export (`⌘E`)**: Exports all 6 roles as 24-bit 48kHz `.caf` and `.wav` files plus a ready-to-drop-in `DetentSoundKit.swift` file for SwiftUI/AppKit apps.

## 4. Visual Direction Comparison
Three genuinely distinct visual directions were rendered and compared (`design/mockups/`):
1. **Direction A — Braun / Leica Anodized Hardware (CHOSEN)**: Warm machined bone-aluminum (`#F3F1EC`) in Light Mode and bead-blasted space-black (`#141413`) in Dark Mode, paired with a high-contrast dark Resonant Plate and Braun Vermilion (`#D9481E` / `#F2572B`) accent. Feels physical, timeless, unmistakably Mac, and excels in both Light and Dark appearances.
2. **Direction B — Brüel & Kjær Phosphor Oscilloscope**: Deep slate-green CRT (`#0E1311`) with mint phosphor (`#38E8A0`). High technical charm, but dark-only by nature and feels more like lab test equipment than a daily Mac design instrument.
3. **Direction C — Washi & Indigo Acoustic Atelier**: Warm architectural paper (`#FBF9F6`) with indigo ink (`#2E579E`). Serene and editorial, but too delicate for tactile hardware acoustics and weaker contrast on the resonant plate.

## 5. Typography, Color, Motion & Accessibility
- **Typography**: `SF Pro` (Semibold/Medium with tight optical tracking) for structural labels; `SF Mono` with tabular numerals (`.monospacedDigit()`) for all physical readouts (`Hz`, `ms`, `Q`, `%`), styled like silk-screened hardware legends.
- **Color System**: Adaptive semantic palette supporting both macOS Light and Dark appearances with WCAG AA+ contrast (`>= 4.5:1` for primary text, `>= 3:1` for interactive controls).
- **Motion**: Physical, interruptible spring animations (`response: 0.24, dampingFraction: 0.78`) for toggles, crown rotation, and role transitions; 60–120Hz Metal shader for wave decay. Respects `accessibilityReduceMotion` by disabling wave oscillation and switching to clean static energy rings.
- **Native Mac Craft**: Full menu bar (`File`, `Edit` with `Undo`/`Redo`, `Kit`, `Audition`, `View`, `Window`), keyboard shortcuts (`Space` to strike, `1`–`6` to switch roles, `⌘K` to focus Material Sculptor, `⌘E` to export kit, `⌘Z`/`⇧⌘Z` undo/redo, `⌘R` randomize organic seed), window resizing, full screen, and VoiceOver labels on every control.
