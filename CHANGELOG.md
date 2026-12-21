# Changelog

All notable changes to SnapPin are documented in this file.

---

## [v1.4.0] — 2026-12-21

### Added
- **Configurable Save Folder & Tray shortcut**: Added a **Save Folder** setting (default: `~/Desktop`) used by screenshot save dialogs, recording save dialogs, and pinned image quick-saves, plus an **Open Save Folder (F1 → F1)** menu bar item to open it directly in Finder.
- **F1 → F1 Finder shortcut**: Pressing F1 a second time while in F1 screenshot mode (before dragging a selection) exits capture mode and opens the configured save folder in Finder.
- **Regression tests**: 9 new tests cover save folder persistence, missing/invalid path fallback, `~` path expansion, path/name formatting, and F1 hotkey state routing. The suite now has 47 tests.

---

## [v1.3.2] — 2026-12-01

### Changed
- **Lighter screenshot selection overlay**: Reduce the F1 black dim layer from 50% to 20%, both before drawing a selection and outside the selected area. Window shadows and application edges remain easier to see. The blue selection border, resize handles, and alternating dark/light crosshair remain unchanged.
- **Regression tests**: Cover subtle dimming before and during selection, preservation of faint window shadows, and crosshair visibility on white and dark backgrounds. Captured pixels remain unchanged.

---

## [v1.3.1] — 2026-10-30

### Changed
- **Selection contrast on white apps**: The F1 dim layer is darker (black 30% → 50%), so dimmed white content is clearly gray instead of almost white. The selection border is now a 2 pt blue line with a thin dark outline, drawn fully outside the selection so it never covers captured pixels. Resize handles are blue with a white outline, and the crosshair uses alternating dark and light dashes. The edge stays visible on both white and dark apps.
- **Regression tests**: 5 new tests render the overlay over a white screen and check dim contrast, border color, and crosshair visibility. The suite now has 35 tests.

---

## [v1.3.0] — 2026-09-23

### Added
- **Screen color picker**: An eyedropper in the screenshot toolbar previews the original screen pixel in sRGB and displays HEX and RGBA values. Click to lock; copy either format from the result panel or use Cmd+C / Shift+Cmd+C.
- **Retina and multi-display sampling**: Sample anywhere on captured displays without including the dimming overlay or annotations. Esc leaves the color tool without discarding the screenshot selection.
- **Regression tests**: 30 automated tests cover color conversion, picker interactions, recording crop coordinates, buffer ownership, and recording lifecycle transitions.

### Fixed
- **External-display recording bounds**: Convert global selection coordinates to display-local pixels and clamp the crop to valid frame bounds.
- **Recording crash**: Copy cropped BGRA pixels into owned memory instead of retaining a dangling pointer into a captured frame.
- **Rapid F2 start/stop**: Guard asynchronous startup and stale callbacks, prevent overlapping sessions, and drain frame processing before saving.
- **Recording errors**: Handle stream startup/interruption failures, remove the recording border, and display the error instead of failing silently.

### Changed
- **Consistent packaging metadata**: App and DMG versions now derive from the source Info.plist. The app builder supports optimized release builds via `CONFIGURATION=release`.

---

## [v1.1.1] — 2026-04-06

### Fixed
- **F2 key no longer intercepted globally**: Previously, SnapPin registered F2 as a system-wide Carbon hotkey at launch, causing it to be captured even when SnapPin was idle — preventing other applications from receiving F2 input. F2 is now registered dynamically: it is activated only when a screenshot selection is active or a recording is in progress, and released immediately afterwards.

---

## [v1.1.0] — 2026-04-01

### Added
- **OCR (Extract Text)**: Press **F3** after drawing a selection to recognize text in the captured region using Apple Vision Framework. Works fully offline — no internet or API key required. Supports Simplified Chinese, Traditional Chinese, and English. Recognized text is automatically copied to the clipboard.
- **OCR result HUD**: A floating card appears briefly after OCR, showing a preview of the recognized text (up to 6 lines) and confirming it has been copied. Redesigned with a light background and dark text for clear readability in any system appearance.
- **In-overlay tooltips**: Hovering over any button in the screenshot toolbar now shows a tooltip with the button's name and keyboard shortcut, rendered directly inside the overlay (bypassing the macOS system tooltip limitation at shielding window level).

### Changed
- **Unified F1 shortcut**: F1 now serves dual purpose — press once to start screenshot, press again (with an active selection) to Pin. The separate F3 Pin shortcut has been removed.
- **F3 reassigned to OCR**: F3 now triggers OCR on the current selection (previously it was the Pin shortcut).
- **F2 for recording**: F2 starts screen recording when a selection is active; press F2 again to stop and open the save dialog.
- **Toolbar tooltips**: Removed the shortcut key labels below toolbar icons; replaced with hover tooltips for a cleaner toolbar appearance.
- **Status bar menu**: Reorganized into logical groups (Capture / Recording / Pins / App) with descriptive tooltips on each item.
- **Settings**: Removed the separate Pin shortcut row; updated hint text to reflect the new F1/F2/F3 flow.

---

## [v1.0.3] — 2025-03-26

### Added
- **Screen recording**: Press F2 to select a region and start recording. Supports export to MP4 (H.264) and GIF formats.
- **Recording indicator**: A red border is displayed around the recording region while recording is in progress. The border is excluded from the captured content and does not appear in saved files.
- **Recording hotkey setting**: The record hotkey (default F2) is now configurable in Settings.
- **Hotkey order**: Settings panel now lists hotkeys in F1 / F2 / F3 order (Screenshot / Record / Pin).

### Fixed
- Trackpad two-finger scroll and pinch-to-zoom now both trigger zoom on pinned screenshots, consistent with mouse scroll wheel behavior.

### Changed
- `build_app.sh` now includes the full compile + bundle + sign workflow (previously split across `build_app.sh` and `build_local.sh`). All paths are resolved dynamically using `$(dirname "$0")` — no hardcoded user paths.
- `create_dmg.sh` paths are also fully dynamic.
- Removed `build_local.sh` (superseded by the updated `build_app.sh`).

---

## [v1.2.0] — 2025-03-24

### Added
- Auto-open Settings window on every app launch for easier first-time setup.
- Settings window automatically reopens after granting permissions and relaunching.

### Fixed
- Removed ad-hoc signing from the DMG itself to avoid a double Gatekeeper prompt on first open.
- Reverted menu bar icon to scissors (consistent with app identity).

### Changed
- Optimized `AppIcon.icns` file size from 1.9 MB to 903 KB.

---

## [v1.1.0] — 2025-03-22

### Added
- Save button in the screenshot toolbar to save directly to disk.
- App icon added to the bundle.

### Fixed
- Improved permission request UX: clearer prompts and guidance when Screen Recording or Accessibility permissions are not granted.

---

## [v1.0.0] — 2025-03-20

### Initial Release

- **F1** — Freeze screen and drag to select a screenshot region.
- **F3** — Pin the last screenshot onto the screen as a floating window.
- Annotation tools: arrow, rectangle, text, mosaic, color picker.
- Pinned screenshots support scroll-to-zoom and drag-to-move.
- Customizable hotkeys (F1–F12 or modifier + key combinations).
- Menu bar icon with quick access to Settings and permissions.
- Built entirely with Swift + AppKit + ScreenCaptureKit. No Electron, no dependencies beyond HotKey.
