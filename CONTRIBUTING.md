# Contributing to Detent

Thank you for your interest in contributing to **Detent**! Contributions of all kinds—new factory material kits, DSP improvements, Metal shader refinements, accessibility enhancements, bug fixes, and documentation—are welcome.

## Development Setup

- **macOS**: macOS 26.0 or later (Apple Silicon recommended)
- **Xcode**: Xcode 16+ / 27.0 with Swift 6
- **Optional**: [`xcodegen`](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`) if you add/remove source files and need to regenerate `Detent.xcodeproj` from `project.yml`.

```bash
# Build Release
xcodebuild -project Detent.xcodeproj -scheme Detent -configuration Release -derivedDataPath build build

# Run unit tests
xcodebuild -project Detent.xcodeproj -scheme Detent -configuration Debug -derivedDataPath build test
```

## Guidelines

1. **Zero compiler warnings**: Keep Swift 6 strict concurrency (`SWIFT_STRICT_CONCURRENCY = complete`) clean with zero warnings.
2. **Test coverage**: Add unit tests in `Tests/DetentTests/` for any new DSP math, export format, or state-management behavior.
3. **Design & Accessibility**: Preserve Light and Dark appearance contrast, keyboard shortcuts, VoiceOver labels, and `accessibilityReduceMotion` support.
4. **Idle efficiency**: Keep idle GPU/CPU usage near `0%` when the Metal Resonant Plate has finished decaying.

## Pull Requests

1. Fork the repository and create a topic branch from `main`.
2. Make focused, atomic commits with clear descriptions.
3. Ensure `xcodebuild test` passes cleanly.
4. Open a Pull Request describing what changed and why (include screenshots for UI changes).

## Contact

Questions or ideas? Reach out via GitHub Issues or email `isbkch@gmail.com`.
