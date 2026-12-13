import Foundation

/// Model Context Protocol server (JSON-RPC over stdio, one message per line) for AI agents. It holds no state of its
/// own: every tool is a `URLCommand` that the caller relays to the running Mickey, so the app's "Allow URL commands"
/// setting governs agents too. Pure and synchronous, so it can be tested without a process.
public enum MCPServer {
    public struct Outcome: Sendable {
        public var ok: Bool
        public var text: String
        public init(ok: Bool, text: String) { self.ok = ok; self.text = text }
    }

    public static let serverName = "mickey"

    private static let recordingActions = ["start", "stop", "pause", "resume"]

    /// Tool descriptions as MCP `tools/list` entries.
    public static var tools: [[String: Any]] {
        let features = URLCommand.hotkeyNames.map(\.name).filter { $0 != "flash-click" }.map { String($0.dropFirst("toggle-".count)) }
        let pages = ["settings"] + SettingsSection.allCases.map(\.rawValue)
        return [
            tool("toggle", "Switch a Mickey feature on or off (the same as its keyboard shortcut). Turning a feature on turns Mickey on.",
                 ["feature": ["type": "string", "enum": features, "description": "mickey (the master switch), spotlight, ring, trail, click-feedback, click-sounds, shake-locate, drawing, keystrokes, zoom, loupe, focus, camera or captions"]],
                 required: ["feature"]),
            tool("flash_click", "Flash the click effect at the pointer."),
            tool("recording", "Control the screen recording: start (after the countdown), stop (saves the movie), pause or resume.",
                 ["action": ["type": "string", "enum": recordingActions]], required: ["action"]),
            tool("apply_preset", "Apply a preset that switches several effects at once, keeping colors and sizes.",
                 ["name": ["type": "string", "enum": Preset.allCases.map(\.rawValue)]], required: ["name"]),
            tool("open_settings", "Show the Mickey settings window, optionally on one page.",
                 ["page": ["type": "string", "enum": pages]]),
        ]
    }

    private static func tool(_ name: String, _ description: String, _ properties: [String: Any] = [:], required: [String] = []) -> [String: Any] {
        ["name": name, "description": description,
         "inputSchema": ["type": "object", "properties": properties, "required": required] as [String: Any]]
    }

    /// The command a tool call stands for, or an error message for the agent.
    public static func command(tool name: String, arguments: [String: Any]) -> Result<URLCommand, MCPError> {
        func string(_ key: String) -> String? { (arguments[key] as? String)?.lowercased() }
        switch name {
        case "toggle":
            guard let feature = string("feature"), let hit = URLCommand.hotkeyNames.first(where: { $0.name == "toggle-" + feature })
            else { return .failure(MCPError("feature must be one of: " + tools[0].featureList)) }
            return .success(.hotkey(hit.action))
        case "flash_click": return .success(.hotkey(.showClickEffect))
        case "recording":
            switch string("action") {
            case "start": return .success(.startRecording)
            case "stop": return .success(.stopRecording)
            case "pause": return .success(.pauseRecording)
            case "resume": return .success(.resumeRecording)
            default: return .failure(MCPError("action must be one of: " + recordingActions.joined(separator: ", ")))
            }
        case "apply_preset":
            guard let preset = string("name").flatMap(Preset.init(rawValue:))
            else { return .failure(MCPError("name must be one of: " + Preset.allCases.map(\.rawValue).joined(separator: ", "))) }
            return .success(.applyPreset(preset))
        case "open_settings":
            guard let page = string("page"), page != "settings" else { return .success(.openSettings(nil)) }
            guard let section = SettingsSection(rawValue: page)
            else { return .failure(MCPError("page must be settings or one of: " + SettingsSection.allCases.map(\.rawValue).joined(separator: ", "))) }
            return .success(.openSettings(section))
        default: return .failure(MCPError("Unknown tool"))
        }
    }

    public struct MCPError: Error, Equatable, Sendable {
        public var message: String
        public init(_ message: String) { self.message = message }
    }

    /// The response to one JSON-RPC request; nil for a notification (no `id`). `relay` delivers a command to the running app.
    public static func handle(_ request: [String: Any], version: String, relay: (URLCommand) -> Outcome) -> [String: Any]? {
        guard let method = request["method"] as? String, let id = request["id"] else { return nil }
        func result(_ r: [String: Any]) -> [String: Any] { ["jsonrpc": "2.0", "id": id, "result": r] }
        func failure(_ code: Int, _ message: String) -> [String: Any] { ["jsonrpc": "2.0", "id": id, "error": ["code": code, "message": message]] }
        switch method {
        case "initialize":
            let protocolVersion = (request["params"] as? [String: Any])?["protocolVersion"] as? String ?? "2024-11-05"
            return result(["protocolVersion": protocolVersion, "capabilities": ["tools": [String: Any]()],
                           "serverInfo": ["name": serverName, "version": version]])
        case "ping": return result([:])
        case "tools/list": return result(["tools": tools])
        case "tools/call":
            let params = request["params"] as? [String: Any] ?? [:]
            guard let name = params["name"] as? String, tools.contains(where: { $0["name"] as? String == name })
            else { return failure(-32602, "Unknown tool") }
            switch command(tool: name, arguments: params["arguments"] as? [String: Any] ?? [:]) {
            case .failure(let error):
                return result(["content": [["type": "text", "text": error.message]], "isError": true])
            case .success(let command):
                let outcome = relay(command)
                return result(["content": [["type": "text", "text": outcome.text]], "isError": !outcome.ok])
            }
        default: return failure(-32601, "Method not found")
        }
    }

    /// One line of input as a JSON object, nil when it is not one.
    public static func parseLine(_ line: String) -> [String: Any]? {
        (try? JSONSerialization.jsonObject(with: Data(line.utf8))) as? [String: Any]
    }

    public static func encode(_ response: [String: Any]) -> String? {
        (try? JSONSerialization.data(withJSONObject: response, options: [.sortedKeys])).flatMap { String(data: $0, encoding: .utf8) }
    }

    /// Ready-to-paste MCP client configuration.
    public static func configuration(executable: String) -> String {
        let object: [String: Any] = ["mcpServers": [serverName: ["command": executable, "args": ["--mcp"]]]]
        let data = (try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys])) ?? Data()
        return String(decoding: data, as: UTF8.self)
    }
}

private extension Dictionary where Key == String, Value == Any {
    /// The `enum` of the `feature` property of the toggle tool, comma separated.
    var featureList: String {
        let schema = self["inputSchema"] as? [String: Any]
        let feature = (schema?["properties"] as? [String: Any])?["feature"] as? [String: Any]
        return ((feature?["enum"] as? [String]) ?? []).joined(separator: ", ")
    }
}
