import Foundation

/// Action taken when the screenshot hotkey (default F1) is pressed.
enum ScreenshotHotkeyAction: Equatable {
    case startCapture
    case pinSelection
    case openSaveFolder
    case ignore

    static func resolve(
        isCapturing: Bool,
        hasActiveSelection: Bool,
        isDrawingSelection: Bool,
        isInTextEditingMode: Bool
    ) -> ScreenshotHotkeyAction {
        guard isCapturing else { return .startCapture }
        if hasActiveSelection {
            return isInTextEditingMode ? .ignore : .pinSelection
        }
        if isDrawingSelection {
            return .ignore
        }
        return .openSaveFolder
    }
}
