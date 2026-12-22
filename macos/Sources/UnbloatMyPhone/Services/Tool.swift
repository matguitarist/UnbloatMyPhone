import Foundation
import ProcessKit

/// Runs a program through ProcessKit and hands back what the app needs: status and text.
enum Tool {
    /// `capture: false` for a program that leaves a server behind (adb start-server).
    static func run(_ path: String, _ args: [String], timeout: TimeInterval, capture: Bool = true) async throws -> AdbResult {
        var options = Shell.Options()
        options.timeout = .seconds(timeout)
        if !capture { options.stdout = .discard; options.stderr = .discard }
        do {
            let o = try await Shell.run(path, args, options: options)
            return AdbResult(exitCode: o.status, output: clean(o.text), error: clean(o.errorText))
        } catch ShellError.timedOut {
            return AdbResult(exitCode: -1, output: "", error: "timeout")
        }
    }

    /// A long job, passing each line as it comes (progress lines end in "\r" and count too).
    /// Detached on purpose: leaving a page must never stop a flash or a sideload halfway.
    static func stream(_ path: String, _ args: [String], timeout: TimeInterval,
                       onLine: @escaping @Sendable (String) -> Void) async -> AdbResult {
        await Task.detached {
            var options = Shell.Options()
            options.timeout = .seconds(timeout)
            options.stderr = .merged
            options.onLine = { if !$0.isEmpty { onLine($0) } }
            func text(_ o: Shell.Output) -> String { o.lines.filter { !$0.isEmpty }.joined(separator: "\n") + "\n" }
            do {
                let o = try await Shell.run(path, args, options: options)
                return AdbResult(exitCode: o.status, output: text(o), error: "")
            } catch ShellError.timedOut(let o) {
                return AdbResult(exitCode: -1, output: text(o), error: "timeout")
            } catch {
                return AdbResult(exitCode: -1, output: "", error: error.localizedDescription)
            }
        }.value
    }

    private static func clean(_ s: String) -> String { s.replacingOccurrences(of: "\r", with: "") }
}
