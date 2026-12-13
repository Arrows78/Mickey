import AppKit
import MickeyDomain

/// `Mickey --mcp`: an MCP server on stdio for AI agents. This process shows no interface and holds no state: it forwards
/// each command to the Mickey that is running, as a `mickey://` URL opened through Launch Services. That needs neither a
/// network entitlement nor anything beyond the app sandbox, and the app's "Allow URL commands" setting applies to agents too.
nonisolated enum MCPStdio {
    static var isRequested: Bool { CommandLine.arguments.dropFirst().contains("--mcp") }

    /// Serves requests until stdin closes. Nothing but protocol messages may be written to stdout.
    static func run() -> Never {
        let reader = Thread {
            let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0"
            while let line = readLine(strippingNewline: true) {
                guard !line.isEmpty, let request = MCPServer.parseLine(line),
                      let response = MCPServer.handle(request, version: version, relay: relay),
                      let text = MCPServer.encode(response)
                else { continue }
                print(text)
                fflush(stdout)
            }
            exit(0)
        }
        reader.start()
        // Launch Services answers on the main run loop.
        dispatchMain()
    }

    private final class Box: @unchecked Sendable {
        var error: String?
    }

    /// Delivers a command to the running app and reports whether Launch Services accepted it.
    static func relay(_ command: URLCommand) -> MCPServer.Outcome {
        let id = Bundle.main.bundleIdentifier ?? "dev.labs.mickey"
        let me = ProcessInfo.processInfo.processIdentifier
        guard let app = NSRunningApplication.runningApplications(withBundleIdentifier: id).first(where: { $0.processIdentifier != me }),
              let appURL = app.bundleURL
        else { return .init(ok: false, text: "Mickey is not running. Open Mickey, then try again.") }

        let box = Box()
        let done = DispatchSemaphore(value: 0)
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = false
        let url = command.url
        DispatchQueue.main.async {
            NSWorkspace.shared.open([url], withApplicationAt: appURL, configuration: configuration) { _, error in
                box.error = error?.localizedDescription
                done.signal()
            }
        }
        guard done.wait(timeout: .now() + 10) == .success else { return .init(ok: false, text: "Mickey did not answer.") }
        if let error = box.error { return .init(ok: false, text: "Mickey could not be reached: \(error)") }
        return .init(ok: true, text: "Sent \(url.absoluteString). It has no effect when URL commands are turned off in Mickey's General settings.")
    }
}
