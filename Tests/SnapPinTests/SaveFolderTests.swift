import Foundation
import Testing
@testable import SnapPin

struct SaveFolderTests {
    private func makeTempDirectory() throws -> URL {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("snappin-save-folder-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.standardizedFileURL
    }

    private func makeDefaults() throws -> (UserDefaults, String) {
        let suite = "SnapPinTests.SaveFolder.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        return (defaults, suite)
    }

    // MARK: - SaveFolder persistence & resolution

    @Test func defaultsToDesktopWhenUnsetOrBlank() throws {
        let (defaults, suite) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }

        #expect(SaveFolder.storedPath(in: defaults) == nil)
        #expect(SaveFolder.resolvedURL(in: defaults) == SaveFolder.defaultURL())

        defaults.set("   \n ", forKey: SaveFolder.defaultsKey)
        #expect(SaveFolder.storedPath(in: defaults) == nil)
        #expect(SaveFolder.resolvedURL(in: defaults) == SaveFolder.defaultURL())
    }

    @Test func resolvesConfiguredDirectoryAndResetsToDefault() throws {
        let (defaults, suite) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }

        let customDir = try makeTempDirectory()
        defer { try? FileManager.default.removeItem(at: customDir) }

        SaveFolder.setURL(customDir, in: defaults)
        #expect(SaveFolder.storedPath(in: defaults) == customDir.path)
        #expect(SaveFolder.resolvedURL(in: defaults) == customDir)

        SaveFolder.setURL(nil, in: defaults)
        #expect(SaveFolder.storedPath(in: defaults) == nil)
        #expect(SaveFolder.resolvedURL(in: defaults) == SaveFolder.defaultURL())
    }

    @Test func fallsBackToDefaultWhenStoredPathIsMissingOrAFile() throws {
        let (defaults, suite) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }

        let missingDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("snappin-missing-\(UUID().uuidString)", isDirectory: true)
        SaveFolder.setURL(missingDir, in: defaults)
        #expect(SaveFolder.resolvedURL(in: defaults) == SaveFolder.defaultURL())

        let tempDir = try makeTempDirectory()
        defer { try? FileManager.default.removeItem(at: tempDir) }
        let regularFile = tempDir.appendingPathComponent("note.txt")
        try Data("hello".utf8).write(to: regularFile)

        SaveFolder.setURL(regularFile, in: defaults)
        #expect(SaveFolder.resolvedURL(in: defaults) == SaveFolder.defaultURL())
    }

    @Test func expandsTildeInStoredPath() throws {
        let (defaults, suite) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }

        let home = FileManager.default.homeDirectoryForCurrentUser.standardizedFileURL
        defaults.set("~", forKey: SaveFolder.defaultsKey)
        #expect(SaveFolder.resolvedURL(in: defaults) == home)
    }

    @Test func formatsDisplayPathAndDisplayName() {
        let home = URL(fileURLWithPath: "/Users/alice", isDirectory: true)

        #expect(SaveFolder.displayPath(for: home, homeDirectory: home) == "~")
        #expect(
            SaveFolder.displayPath(
                for: URL(fileURLWithPath: "/Users/alice/Pictures/SnapPin", isDirectory: true),
                homeDirectory: home
            ) == "~/Pictures/SnapPin"
        )
        #expect(
            SaveFolder.displayPath(
                for: URL(fileURLWithPath: "/Users/alice2/Desktop", isDirectory: true),
                homeDirectory: home
            ) == "/Users/alice2/Desktop"
        )
        #expect(
            SaveFolder.displayPath(
                for: URL(fileURLWithPath: "/Volumes/Archive/Shots", isDirectory: true),
                homeDirectory: home
            ) == "/Volumes/Archive/Shots"
        )
        #expect(SaveFolder.displayName(for: URL(fileURLWithPath: "/Users/alice/Pictures/SnapPin", isDirectory: true)) == "SnapPin")
        #expect(SaveFolder.displayName(for: URL(fileURLWithPath: "/", isDirectory: true)) == "/")
    }

    // MARK: - F1 hotkey routing

    @Test func f1StartsCaptureWhenIdle() {
        let action = ScreenshotHotkeyAction.resolve(
            isCapturing: false,
            hasActiveSelection: false,
            isDrawingSelection: false,
            isInTextEditingMode: false
        )
        #expect(action == .startCapture)
    }

    @Test func f1AgainInIdleCaptureModeOpensSaveFolder() {
        let action = ScreenshotHotkeyAction.resolve(
            isCapturing: true,
            hasActiveSelection: false,
            isDrawingSelection: false,
            isInTextEditingMode: false
        )
        #expect(action == .openSaveFolder)
    }

    @Test func f1WhileDraggingSelectionIsIgnored() {
        let action = ScreenshotHotkeyAction.resolve(
            isCapturing: true,
            hasActiveSelection: false,
            isDrawingSelection: true,
            isInTextEditingMode: false
        )
        #expect(action == .ignore)
    }

    @Test func f1WithActiveSelectionPinsUnlessEditingText() {
        #expect(
            ScreenshotHotkeyAction.resolve(
                isCapturing: true,
                hasActiveSelection: true,
                isDrawingSelection: false,
                isInTextEditingMode: false
            ) == .pinSelection
        )
        #expect(
            ScreenshotHotkeyAction.resolve(
                isCapturing: true,
                hasActiveSelection: true,
                isDrawingSelection: false,
                isInTextEditingMode: true
            ) == .ignore
        )
    }
}
