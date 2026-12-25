# Architecture & Product Decisions

## 2026-12-25 — Preflight & UI Automation Strategy
- **Context**: `cliclick` reported Accessibility privileges are not enabled for the parent host process in this unattended environment.
- **Decision**: Build a clean, opt-in local automation / self-test driver inside the app (triggered via launch arguments or `DistributedNotificationCenter` in test runs) alongside comprehensive `XCTest` unit/integration tests and real `screencapture -l <windowID>` window captures + frame-sequence captures. This lets us exercise every control, menu, shortcut, resize, appearance, and state transition in the real running `.app` without requiring system Accessibility prompts.

## 2026-12-25 — Concept Commitment: Detent
- **Decision**: Committed to **Detent** over **Contour** after prototyping both.
- **Why**: Detent delivers immediate 3-second tactile delight (hear + feel + watch physical modal acoustics on a Metal resonant plate), works 100% reliably offline with zero API keys or permission prompts, uses on-device `FoundationModels` as a non-chat *Material Sculptor* (converting natural-language physical metaphors directly into modal acoustics parameters), and exports production-ready 24-bit `.caf`/`.wav` sound kits + drop-in `SoundKit.swift` code.
- **Scope Discipline**: Build a focused, Apple Design Award-caliber instrument with 6 cohesive UI sound roles per Kit (`Click`, `Toggle On`, `Toggle Off`, `Detent Tick`, `Confirm`, `Alert`), a live Metal resonant plate + modal spectrum bench, a live interactive Mac UI Test Rig with synchronized trackpad haptics, on-device AI Material Sculptor, Undo/Redo, Light & Dark appearances, and 1-click Kit Export (`.caf`, `.wav`, and `SoundKit.swift`).
