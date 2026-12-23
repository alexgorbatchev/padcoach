import Foundation
import OverlayCore

/// Carries data over from the app's former name, APC64 Overlay: the Application Support folder
/// (cached manuals, SysEx backups, Note calibration) and the XDG state folder (window layout,
/// manual pages, active device). Moves each file the new folder lacks; a file that already
/// exists under the new name is never overwritten. Former folders with such leftovers are then
/// set aside under another name, so a later launch cannot bring back data the user deleted.
enum LegacyMigration {
    static let legacyApplicationSupportName = "APC64Overlay"
    static let legacyStateName = "apc64-overlay"
    static let supersededSuffix = "-superseded"

    static func run(
        applicationSupport: URL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0],
        stateFile: URL = UIStateStore.defaultURL()
    ) {
        let newState = stateFile.deletingLastPathComponent()
        let moves = [
            (applicationSupport.appendingPathComponent(legacyApplicationSupportName, isDirectory: true),
             applicationSupport.appendingPathComponent(RuntimePaths.applicationSupportName, isDirectory: true)),
            (newState.deletingLastPathComponent().appendingPathComponent(legacyStateName, isDirectory: true), newState),
        ]
        for (old, new) in moves {
            guard moveMissing(from: old, to: new), FileManager.default.fileExists(atPath: old.path) else { continue }
            let aside = old.deletingLastPathComponent().appendingPathComponent(old.lastPathComponent + supersededSuffix, isDirectory: true)
            do {
                try FileManager.default.moveItem(at: old, to: aside)
            } catch {
                fputs("padcoach: cannot set \(old.path) aside: \(error.localizedDescription)\n", stderr)
            }
        }
    }

    /// Moves `old` to `new`, merging folders that exist in both. Files present in both stay
    /// where they are, and a former folder is removed once it is empty. Returns whether everything
    /// that could move did, so a failed move is tried again at the next launch.
    @discardableResult
    static func moveMissing(from old: URL, to new: URL, fileManager: FileManager = .default) -> Bool {
        guard fileManager.fileExists(atPath: old.path) else { return true }
        do {
            guard fileManager.fileExists(atPath: new.path) else {
                try fileManager.createDirectory(at: new.deletingLastPathComponent(), withIntermediateDirectories: true)
                try fileManager.moveItem(at: old, to: new)
                return true
            }
            guard isDirectory(old), isDirectory(new) else { return true }
            var complete = true
            for item in try fileManager.contentsOfDirectory(at: old, includingPropertiesForKeys: nil) {
                let moved = moveMissing(from: item, to: new.appendingPathComponent(item.lastPathComponent), fileManager: fileManager)
                complete = complete && moved
            }
            if try fileManager.contentsOfDirectory(atPath: old.path).isEmpty {
                try fileManager.removeItem(at: old)
            }
            return complete
        } catch {
            fputs("padcoach: cannot move \(old.path) to \(new.path): \(error.localizedDescription)\n", stderr)
            return false
        }
    }

    /// Real folders only: a symbolic link is left alone rather than followed.
    private static func isDirectory(_ url: URL) -> Bool {
        (try? FileManager.default.attributesOfItem(atPath: url.path)[.type] as? FileAttributeType) == .typeDirectory
    }
}
