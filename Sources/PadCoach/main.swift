import AppKit
import OverlayCore

let args = Array(CommandLine.arguments.dropFirst())
if args.isEmpty || args == ["--passive"] {
    // A second copy would fight the first one for the controller and its command socket.
    guard !SocketServer.isLive(at: RuntimePaths.controlSocket) else {
        fputs("error: PadCoach is already running\n", stderr)
        exit(1)
    }
    LegacyMigration.run()
    let app = NSApplication.shared
    let delegate = AppDelegate(passiveOnly: args.contains("--passive"))
    app.delegate = delegate
    app.run()
} else {
    CLI.run(args)
}
