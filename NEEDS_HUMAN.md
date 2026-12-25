# Items Requiring Human Verification

Because this build ran 100% unattended without a human at the keyboard or trackpad, all software logic, DSP synthesis, Metal rendering, on-device Apple Intelligence sculpting, `.caf`/`.wav`/Swift export, CPU/memory stability, and UI layouts were verified automatically — while the following physical/interactive items remain for you to experience directly:

1. **Physical Trackpad Haptic Feel (`NSHapticFeedbackManager`)**: `NSHapticFeedbackManager.defaultPerformer.perform(...)` is invoked in sync with every strike, toggle snap, detent rail notch, and rotary crown step, but only human fingers on a Force Touch trackpad can judge the tactile feel.
2. **Subjective Acoustic Auditioning**: All 36 factory patches (6 kits × 6 roles) and exported 24-bit 48 kHz `.caf`/`.wav` files were verified numerically (finite samples, peak headroom `-1.2` to `-2.7 dBFS`, modal overtone shifts, valid `AVAudioFile` headers), but subjective ear auditioning on your Mac speakers or headphones is up to you.
3. **Interactive macOS File Dialogs (`NSOpenPanel` / `NSSavePanel`)**: The underlying `KitExporter.export(...)` and `SoundKit` JSON load/save pipelines are fully unit-tested (`DetentCoreTests`), while manually clicking through macOS's modal Finder sheet for Export Folder / Save Kit / Open Kit was not driven via Accessibility.
4. **Sleep / Wake & Multi-Display Dragging**: Verified window resizing (`940×640`, `1240×780`, `1560×960`) and clean quit/relaunch; physical display hot-plugging and lid sleep/wake require physical hardware interaction.
