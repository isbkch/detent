# Detent — QA Issues & Polish Log

This log tracks every functional, visual, UX, performance, and edge-case issue discovered across 5 full rounds of live app testing, screenshot inspection, frame-sequence verification, and fresh-eyes Apple designer / first-time user reviews.

---
## Round 1 — Initial Live App Audit (2026-12-25)

**Telemetry**:
- Launch: `0.1%` CPU, `107 MB` RSS
- Idle after strike: `0.0%` CPU, `115 MB` RSS
- Idle after 20 rapid strikes: `0.1%` CPU, `116 MB` RSS (no memory growth, zero idle CPU!)
- On-device `FoundationModels`: Live-verified (`Sculpted "Ceramic Bezel" via Apple Intelligence`).

**Issues Found & Planned Fixes**:
1. **ISSUE-001 (Critical — Layout)**: At minimum window width `940×640`, Resonator Geometry (`Membrane`, `Cavity`) and Trackpad Haptic (`Alignment`, `Generic`) labels wrap mid-word, and the Resonant Plate top legend wraps onto two lines. -> *Fix*: Enforce `.lineLimit(1)`, `.minimumScaleFactor(0.82)`, compact padding, and concise plate legend.
2. **ISSUE-002 (Critical — Visual)**: Top-left Material Kit `Menu` collapsed to a plain system popup button, hiding the material subtitle card. -> *Fix*: Apply `.menuIndicator(.hidden)` + `.buttonStyle(.plain)` on a custom hardware kit card button.
3. **ISSUE-003 (High — Visual)**: macOS auto-focused the top-right Mute button on launch with a clashing blue focus ring. -> *Fix*: Clean focus handling on top bar controls.
4. **ISSUE-004 (High — Signature Moment)**: Metal Resonant Plate wave ripples fade too quickly across frames 2–3 and the plate has identical dark surface across all 6 materials. -> *Fix*: Boost wave amplitude, propagation radius, and Chladni nodal clarity; add subtle per-material surface sheen (Aluminum, Ceramic, Brass, Glass, Walnut, Steel) in Metal shader.
5. **ISSUE-005 (Medium — Visual)**: Export Sheet checkboxes use default system blue instead of Braun Vermilion, and `Close` button shows heavy blue focus outline. -> *Fix*: Tint sheet with `DetentTheme.vermilion` and refine header button styling.
6. **ISSUE-006 (Medium — Alignment)**: Hardware slider vermilion fill bar peeks slightly under the thumb pin at very low values. -> *Fix*: Align fill width exactly to thumb center (`thumbCenterX`) and add machined inner dot on thumb.
7. **ISSUE-007 (Medium — Mac Craft)**: Standard macOS title bar sits above our custom instrument header, creating a redundant double-header. -> *Fix*: Use `.windowStyle(.hiddenTitleBar)` and integrate traffic-light inset cleanly into the unified hardware top bar.
8. **ISSUE-008 (Low — Typography)**: `Int(patch.fundamentalHz)` in SwiftUI `Text` adds locale commas (`1,680 Hz`) inconsistently. -> *Fix*: Use `String(format: "%.0f Hz", ...)` for clean hardware tabular legends.

---
## Round 2 — Visual & Typography Polish Audit (2026-12-25)

**Verified Fixed from Round 1**:
- ISSUE-002 (Material Kit card), ISSUE-003 (blue focus ring), ISSUE-004 (Chladni Metal waves + per-material sheen), ISSUE-005 (Export Sheet Vermilion tint), ISSUE-006 (slider alignment + detent dot), ISSUE-008 (frequency formatting) — all verified fixed in Round 2 screenshots.

**New Issues Found & Planned Fixes**:
9. **ISSUE-009 (High — Chrome Alignment)**: With `.windowStyle(.hiddenTitleBar)`, the traffic lights sit in an empty band above `TopInstrumentBar`, making the leading `66pt` spacer redundant. -> *Fix*: Use `.ignoresSafeArea(.container, edges: .top)` so `TopInstrumentBar` sits flush and vertically centered with the macOS traffic lights.
10. **ISSUE-010 (Medium — Compact Layout)**: At `940×640`, equal-width segments truncate `"Membrane"` -> `"Mem..."` and `"Alignment"` -> `"Align..."`. -> *Fix*: Use natural content sizing (`Layout` / proportional padding) instead of forcing short labels (`Bar`, `Off`) to equal width, eliminating all ellipsis at 940px.
11. **ISSUE-011 (Medium — Copy Fit)**: Material Kit subtitles truncate with `...` inside the `224pt` left sidebar. -> *Fix*: Tighten subtitles to crisp hardware legends that fit cleanly with zero truncation.
12. **ISSUE-012 (Medium — On-Device AI Physics Calibration)**: `FoundationModels` mapped `"crisp ceramic watch bezel click"` to `220 Hz`, which is too low for ceramic/watch acoustics. -> *Fix*: Add explicit acoustic frequency anchors to `MaterialSculptor` instructions.
13. **ISSUE-013 (Low — First-Time Clarity)**: Add subtle `IMPULSE` and `MODES` micro-legends to the bottom telemetry strip of the Resonant Plate so first-time users immediately recognize both graphs.

---
## Round 3 — Edge-Case, Huge-Window & First-Time User Audit (2026-12-25)

**Verified Fixed from Round 2**:
- ISSUE-009 (unified traffic-light top bar), ISSUE-010 (zero truncation at `940×640`), ISSUE-011 (Material Kit subtitles fit cleanly), ISSUE-012 (Apple Intelligence calibrated to `1100 Hz / 18 ms` for ceramic watch bezel), ISSUE-013 (`IMPULSE` and `6 MODES` telemetry legends) — all verified fixed in Round 3 screenshots.

**New Issues Found & Planned Fixes**:
14. **ISSUE-014 (Functional Bug — State)**: Switching kits or submitting an empty Material Sculpt prompt did not clear the previous `sculptStatusText`, hiding the empty-prompt validation error (`sculptErrorText`). -> *Fix*: Clear `sculptStatusText` and `sculptErrorText` before empty-prompt validation and on `selectKit`/`selectRole`/`resetSelectedRole`; prioritize displaying `sculptErrorText` in `ContentView`.
15. **ISSUE-015 (Visual Polish — Large Windows & Headroom)**: On large windows (`1560×960`), the Resonant Plate capped at `330pt`, leaving extra blank space below the physics controls. Also add a live peak dB headroom readout (`-1.2 dB`) next to `IMPULSE` on the plate for audio designers. -> *Fix*: Allow Resonant Plate to grow smoothly up to `440pt` on tall screens and display live synthesized peak dB next to `IMPULSE`.

---
## Round 4 — Fix Verification & Fresh-Eyes Designer/User Audit (2026-12-25)

**Verified Fixed from Round 3**:
- ISSUE-014 (empty-prompt validation error & kit-switch state clearing) — verified both in `DetentCoreTests` and live in `09_large_error_and_alert.png`.
- ISSUE-015 (expanded Resonant Plate height on large windows + live `-2.6 dBFS` headroom indicator next to `IMPULSE`) — verified in `01_light_first_launch.png`, `06_dark_ai_sculpted.png`, and `09_large_error_and_alert.png`.
- On-device Apple Intelligence calibration verified: `"crisp ceramic watch bezel click"` -> `1750 Hz · Q 17.3 · 22 ms · 80% striker hardness` (`Ceramic Watch Bezel`).

**Fresh-Eyes Designer & First-Time User Review**:
- Visual hierarchy, Braun/Leica Light & Dark contrast, zero default-AI clichés, crisp hairline separation, custom hardware controls, and zero ellipsis from `940×640` to `1560×960`: **0 functional bugs, 0 visual flaws**.
- Proceeding to **Round 5** clean Release build verification and final delivery screenshot capture.

---
## Round 5 — Clean Release Build & Final Verification (2026-12-25)

**Build & Test Status**:
- `xcodebuild -project Detent.xcodeproj -scheme Detent -configuration Release clean build`: **0 warnings, 0 errors, `** BUILD SUCCEEDED **`**.
- `xcodebuild test`: **7/7 unit tests passed**.
- Live Release `Detent.app` telemetry:
  - Launch: `0.1%` CPU, `104 MB` RSS
  - Idle after strike: `0.0%` CPU, `105 MB` RSS
  - After 20 rapid strikes: `1.0%` CPU settling to `0.0%`, `111 MB` RSS
- Visual verification of final Release screenshots (`screenshots/final/01..09.png`): **0 functional bugs, 0 visual flaws**.

### Summary
15 issues discovered and fixed across 5 full rounds. Zero open bugs remaining.
