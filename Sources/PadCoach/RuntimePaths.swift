import Foundation

/// The app's private data folders under Application Support. Looking a path up never creates
/// it: a CLI call before the first launch must not leave an empty folder that blocks migration.
enum RuntimePaths {
    static let applicationSupportName = "PadCoach"

    private static var root: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(applicationSupportName, isDirectory: true)
    }

    static func directory() -> URL {
        root.appendingPathComponent("runtime", isDirectory: true)
    }

    static var controlSocket: URL {
        directory().appendingPathComponent("control.sock")
    }

    /// Cached official user guide and page renders (never inside the repository). Created on
    /// first install.
    static func manualDirectory() -> URL {
        root.appendingPathComponent("manual", isDirectory: true)
    }

    static func backupsDirectory() -> URL {
        root.appendingPathComponent("backups", isDirectory: true)
    }

    /// Creates `directory` readable only by the user.
    static func createPrivate(_ directory: URL) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: directory.path)
    }
}
