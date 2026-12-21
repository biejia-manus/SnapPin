import Cocoa
import Foundation

/// Configurable destination folder used when saving screenshots, recordings, and pins,
/// and opened directly in Finder from the tray menu or via F1 → F1.
enum SaveFolder {
    static let defaultsKey = "saveFolderPath"

    static func defaultURL(fileManager: FileManager = .default) -> URL {
        let desktop = fileManager.urls(for: .desktopDirectory, in: .userDomainMask).first
        return (desktop ?? fileManager.homeDirectoryForCurrentUser).standardizedFileURL
    }

    static func storedPath(in defaults: UserDefaults = .standard) -> String? {
        guard let raw = defaults.string(forKey: defaultsKey) else { return nil }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    /// Returns the configured directory if it still exists and is a directory;
    /// otherwise falls back to the default folder (Desktop).
    static func resolvedURL(
        in defaults: UserDefaults = .standard,
        fileManager: FileManager = .default
    ) -> URL {
        if let path = storedPath(in: defaults) {
            let expanded = (path as NSString).expandingTildeInPath
            let candidate = URL(fileURLWithPath: expanded, isDirectory: true).standardizedFileURL
            var isDirectory: ObjCBool = false
            if fileManager.fileExists(atPath: candidate.path, isDirectory: &isDirectory),
               isDirectory.boolValue {
                return candidate
            }
        }
        return defaultURL(fileManager: fileManager)
    }

    static func setURL(_ url: URL?, in defaults: UserDefaults = .standard) {
        guard let url = url, url.isFileURL else {
            defaults.removeObject(forKey: defaultsKey)
            return
        }
        defaults.set(url.standardizedFileURL.path, forKey: defaultsKey)
    }

    /// Formats paths under the user's home directory with a leading `~` for display.
    static func displayPath(
        for url: URL,
        homeDirectory: URL = FileManager.default.homeDirectoryForCurrentUser
    ) -> String {
        let path = url.standardizedFileURL.path
        let home = homeDirectory.standardizedFileURL.path
        if path == home {
            return "~"
        }
        if path.hasPrefix(home + "/") {
            return "~" + path.dropFirst(home.count)
        }
        return path
    }

    static func displayName(for url: URL) -> String {
        let name = url.standardizedFileURL.lastPathComponent
        return name.isEmpty ? "/" : name
    }

    /// Opens the resolved save folder directly in Finder and activates Finder.
    @discardableResult
    static func openInFinder(
        defaults: UserDefaults = .standard,
        fileManager: FileManager = .default,
        workspace: NSWorkspace = .shared
    ) -> Bool {
        let folderURL = resolvedURL(in: defaults, fileManager: fileManager)
        if workspace.selectFile(nil, inFileViewerRootedAtPath: folderURL.path) {
            return true
        }
        return workspace.open(folderURL)
    }
}
