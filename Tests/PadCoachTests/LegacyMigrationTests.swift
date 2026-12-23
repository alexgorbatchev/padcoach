import XCTest
@testable import PadCoach

final class LegacyMigrationTests: XCTestCase {
    private var root: URL!

    override func setUpWithError() throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("padcoach-migration-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: root)
    }

    private func write(_ text: String, to url: URL) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(text.utf8).write(to: url)
    }

    private func read(_ url: URL) throws -> String {
        String(decoding: try Data(contentsOf: url), as: UTF8.self)
    }

    func testMovesFormerApplicationSupportAndStateFolders() throws {
        let support = root.appendingPathComponent("Application Support", isDirectory: true)
        let stateBase = root.appendingPathComponent("state", isDirectory: true)
        try write("pdf", to: support.appendingPathComponent("APC64Overlay/manual/guide.pdf"))
        try write("{}", to: stateBase.appendingPathComponent("apc64-overlay/ui-state.json"))

        LegacyMigration.run(applicationSupport: support, stateFile: stateBase.appendingPathComponent("padcoach/ui-state.json"))

        XCTAssertEqual(try read(support.appendingPathComponent("PadCoach/manual/guide.pdf")), "pdf")
        XCTAssertEqual(try read(stateBase.appendingPathComponent("padcoach/ui-state.json")), "{}")
        XCTAssertFalse(FileManager.default.fileExists(atPath: support.appendingPathComponent("APC64Overlay").path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: stateBase.appendingPathComponent("apc64-overlay").path))
    }

    func testFillsInAnExistingFolderWithoutOverwritingIt() throws {
        let old = root.appendingPathComponent("old", isDirectory: true)
        let new = root.appendingPathComponent("new", isDirectory: true)
        try write("old", to: old.appendingPathComponent("runtime/note-calibration.json"))
        try write("guide", to: old.appendingPathComponent("manual/launchpad.pdf"))
        try write("backup", to: old.appendingPathComponent("backups/global.bin"))
        try write("new", to: new.appendingPathComponent("runtime/note-calibration.json"))
        try FileManager.default.createDirectory(at: new.appendingPathComponent("backups"), withIntermediateDirectories: true)

        LegacyMigration.moveMissing(from: old, to: new)

        XCTAssertEqual(try read(new.appendingPathComponent("runtime/note-calibration.json")), "new")
        XCTAssertEqual(try read(new.appendingPathComponent("manual/launchpad.pdf")), "guide")
        XCTAssertEqual(try read(new.appendingPathComponent("backups/global.bin")), "backup")
        XCTAssertEqual(try read(old.appendingPathComponent("runtime/note-calibration.json")), "old", "a conflicting file stays put")
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: old.path), ["runtime"], "emptied folders are removed")
    }

    func testDeletedDataDoesNotComeBackAtTheNextLaunch() throws {
        let support = root.appendingPathComponent("support", isDirectory: true)
        let state = root.appendingPathComponent("state/padcoach/ui-state.json")
        let calibration = support.appendingPathComponent("PadCoach/runtime/note-calibration.json")
        try write("old", to: support.appendingPathComponent("APC64Overlay/runtime/note-calibration.json"))
        try write("new", to: calibration)

        LegacyMigration.run(applicationSupport: support, stateFile: state)
        XCTAssertEqual(try read(calibration), "new")
        try FileManager.default.removeItem(at: calibration)
        LegacyMigration.run(applicationSupport: support, stateFile: state)

        XCTAssertFalse(FileManager.default.fileExists(atPath: calibration.path))
        XCTAssertEqual(try read(support.appendingPathComponent("APC64Overlay-superseded/runtime/note-calibration.json")), "old", "kept, but out of the way")
    }

    func testDoesNothingWithoutFormerFolder() {
        LegacyMigration.moveMissing(from: root.appendingPathComponent("missing"), to: root.appendingPathComponent("new"))
        XCTAssertFalse(FileManager.default.fileExists(atPath: root.appendingPathComponent("new").path))
    }
}
