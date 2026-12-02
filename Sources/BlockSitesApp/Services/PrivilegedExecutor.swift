import Foundation
import NullModeCore

enum PrivilegedExecutor {
    enum ExecutionError: LocalizedError {
        case scriptCreationFailed
        case executionFailed(String)
        case userCancelled
        case unsafeScriptPath

        var errorDescription: String? {
            switch self {
            case .scriptCreationFailed:
                return "Failed to create AppleScript"
            case .executionFailed(let message):
                return "Execution failed: \(message)"
            case .userCancelled:
                return "User cancelled the operation"
            case .unsafeScriptPath:
                return "Script path contains characters that are unsafe to pass to the shell"
            }
        }
    }

    /// Writes `shellScript` to a temp file and runs it with admin privileges
    /// via `NSAppleScript`. Both quoting layers — the POSIX shell and the
    /// AppleScript string literal — are escaped via `ShellQuote` so a
    /// pathological temp directory path cannot break out and execute
    /// arbitrary AppleScript or shell code as root.
    static func run(_ shellScript: String) throws {
        let tempDir = FileManager.default.temporaryDirectory
        let scriptPath = tempDir.appendingPathComponent("nullmode_script_\(UUID().uuidString).sh")
        try shellScript.write(to: scriptPath, atomically: true, encoding: .utf8)

        defer {
            try? FileManager.default.removeItem(at: scriptPath)
        }

        // Layer 1: escape the path for POSIX single-quoting inside `bash '...'`.
        let shellQuotedPath: String
        do {
            shellQuotedPath = try ShellQuote.posixSingleQuote(scriptPath.path)
        } catch {
            throw ExecutionError.unsafeScriptPath
        }

        // Layer 2: the whole shell command becomes an AppleScript string
        // literal. We must escape `\` and `"` for the AppleScript parser.
        let shellCommand = "bash \(shellQuotedPath)"
        let appleScriptLiteral: String
        do {
            appleScriptLiteral = try ShellQuote.appleScriptLiteral(shellCommand)
        } catch {
            throw ExecutionError.unsafeScriptPath
        }

        let source = "do shell script \"\(appleScriptLiteral)\" with administrator privileges"

        // Run the AppleScript in a separate `osascript` process rather than
        // in-process with NSAppleScript. Callers invoke this from a Swift
        // concurrency task (a background thread); NSAppleScript there blocks
        // forever in AESend waiting for the auth reply, leaving the UI stuck
        // on "Starting…" even though the script already ran as root.
        // `osascript` is safe from any thread. The source is passed as a
        // single argv element — no shell is involved at this layer.
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-e", source]
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = FileHandle.nullDevice
        let stderr = Pipe()
        process.standardError = stderr

        do {
            try process.run()
        } catch {
            throw ExecutionError.scriptCreationFailed
        }
        let errData = stderr.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()

        guard process.terminationStatus != 0 else { return }
        let message = String(data: errData, encoding: .utf8)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        // osascript reports the AppleScript error number as "(-128)" when
        // the user clicks Cancel in the password dialog.
        if message.contains("(-128)") {
            throw ExecutionError.userCancelled
        }
        throw ExecutionError.executionFailed(message.isEmpty ? "Unknown error" : message)
    }
}
