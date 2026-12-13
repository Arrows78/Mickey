import Foundation
import Testing
@testable import MickeyDomain

@Suite("URL scheme")
struct URLCommandTests {
    private func parse(_ string: String) -> URLCommand? { URL(string: string).flatMap(URLCommand.parse) }

    @Test func everyToggleHasACommand() {
        for (name, action) in URLCommand.hotkeyNames {
            #expect(parse("mickey://\(name)") == .hotkey(action), "\(name)")
        }
    }

    @Test func everyHotkeyIsReachableExceptRecording() {
        let reachable = Set(URLCommand.hotkeyNames.map(\.action))
        let missing = Set(HotkeyAction.allCases).subtracting(reachable)
        #expect(missing == [.toggleRecording, .togglePauseRecording])
        #expect(Set(URLCommand.hotkeyNames.map(\.name)).count == URLCommand.hotkeyNames.count)
    }

    @Test func namedActions() {
        #expect(parse("mickey://toggle-mickey") == .hotkey(.toggleMaster))
        #expect(parse("mickey://flash-click") == .hotkey(.showClickEffect))
        #expect(parse("mickey://toggle-drawing") == .hotkey(.toggleAnnotationMode))
        #expect(parse("mickey://toggle-camera") == .hotkey(.toggleCameraBubble))
        #expect(parse("mickey://toggle-shake-locate") == .hotkey(.toggleShakeToLocate))
    }

    @Test func recording() {
        #expect(parse("mickey://start-recording") == .startRecording)
        #expect(parse("mickey://stop-recording") == .stopRecording)
        #expect(parse("mickey://pause-recording") == .pauseRecording)
        #expect(parse("mickey://resume-recording") == .resumeRecording)
    }

    @Test func presets() {
        #expect(parse("mickey://preset?name=presentation") == .applyPreset(.presentation))
        #expect(parse("mickey://preset?name=tutorial") == .applyPreset(.tutorial))
        #expect(parse("mickey://preset?name=Discreet") == .applyPreset(.discreet))
        #expect(parse("mickey://preset") == nil)
        #expect(parse("mickey://preset?name=party") == nil)
    }

    @Test func openSettings() {
        #expect(parse("mickey://open?page=settings") == .openSettings(nil))
        #expect(parse("mickey://open") == .openSettings(nil))
        #expect(parse("mickey://open?page=hotkeys") == .openSettings(.hotkeys))
        #expect(parse("mickey://open?page=nowhere") == nil)
    }

    @Test func tolerantSpelling() {
        #expect(parse("MICKEY://Toggle-Ring") == .hotkey(.toggleRing))
        #expect(parse("mickey:toggle-ring") == .hotkey(.toggleRing))
        #expect(parse("mickey:///toggle-ring") == .hotkey(.toggleRing))
        #expect(parse("mickey://toggle-ring/") == .hotkey(.toggleRing))
        #expect(parse("mickey://toggle-ring?extra=1") == .hotkey(.toggleRing))
    }

    @Test func rejectsEverythingElse() {
        #expect(parse("https://toggle-ring") == nil)
        #expect(parse("mickey://") == nil)
        #expect(parse("mickey://unknown") == nil)
        #expect(parse("mickey://toggle-ring/more") == nil)
        #expect(parse("snapix://toggle-ring") == nil)
        #expect(parse("mickey://toggle") == nil)
    }

    @Test func urlRoundTrip() {
        var commands: [URLCommand] = HotkeyAction.allCases.filter { a in URLCommand.hotkeyNames.contains { $0.action == a } }.map(URLCommand.hotkey)
        commands += [.startRecording, .stopRecording, .pauseRecording, .resumeRecording, .openSettings(nil)]
        commands += Preset.allCases.map(URLCommand.applyPreset)
        commands += SettingsSection.allCases.map { URLCommand.openSettings($0) }
        for command in commands { #expect(URLCommand.parse(command.url) == command, "\(command.url)") }
    }

    @Test func settingDefaultsOnAndSurvivesOldDocuments() throws {
        #expect(Settings.defaults.general.urlCommandsEnabled)
        var off = Settings.defaults
        off.general.urlCommandsEnabled = false
        let data = try JSONEncoder().encode(off)
        #expect(try JSONDecoder().decode(Settings.self, from: data).general.urlCommandsEnabled == false)
    }
}

@Suite("MCP server")
struct MCPServerTests {
    private func call(_ request: [String: Any], relay: (URLCommand) -> MCPServer.Outcome = { _ in .init(ok: true, text: "done") }) -> [String: Any]? {
        MCPServer.handle(request, version: "1.0", relay: relay)
    }

    private func toolCall(_ name: String, _ arguments: [String: Any]) -> [String: Any] {
        ["jsonrpc": "2.0", "id": 7, "method": "tools/call", "params": ["name": name, "arguments": arguments]]
    }

    @Test func initializeEchoesProtocolVersion() {
        let response = call(["jsonrpc": "2.0", "id": 1, "method": "initialize", "params": ["protocolVersion": "2025-03-26"]])
        let result = response?["result"] as? [String: Any]
        #expect(result?["protocolVersion"] as? String == "2025-03-26")
        #expect((result?["serverInfo"] as? [String: Any])?["name"] as? String == "mickey")
    }

    @Test func notificationsGetNoResponse() {
        #expect(call(["jsonrpc": "2.0", "method": "notifications/initialized"]) == nil)
    }

    @Test func toolsAreDescribed() {
        let list = (call(["jsonrpc": "2.0", "id": 2, "method": "tools/list"])?["result"] as? [String: Any])?["tools"] as? [[String: Any]]
        let names = list?.compactMap { $0["name"] as? String }
        #expect(names == ["toggle", "flash_click", "recording", "apply_preset", "open_settings"])
        #expect(list?.allSatisfy { ($0["description"] as? String)?.isEmpty == false } == true)
    }

    @Test func toolCallsMapToCommands() throws {
        #expect(try MCPServer.command(tool: "toggle", arguments: ["feature": "ring"]).get() == .hotkey(.toggleRing))
        #expect(try MCPServer.command(tool: "toggle", arguments: ["feature": "mickey"]).get() == .hotkey(.toggleMaster))
        #expect(try MCPServer.command(tool: "flash_click", arguments: [:]).get() == .hotkey(.showClickEffect))
        #expect(try MCPServer.command(tool: "recording", arguments: ["action": "pause"]).get() == .pauseRecording)
        #expect(try MCPServer.command(tool: "apply_preset", arguments: ["name": "tutorial"]).get() == .applyPreset(.tutorial))
        #expect(try MCPServer.command(tool: "open_settings", arguments: [:]).get() == .openSettings(nil))
        #expect(try MCPServer.command(tool: "open_settings", arguments: ["page": "hotkeys"]).get() == .openSettings(.hotkeys))
    }

    @Test func everyToggleFeatureOfTheSchemaIsAccepted() throws {
        let schema = try #require(MCPServer.tools.first { $0["name"] as? String == "toggle" }?["inputSchema"] as? [String: Any])
        let feature = try #require(((schema["properties"] as? [String: Any])?["feature"]) as? [String: Any])
        let allowed = try #require(feature["enum"] as? [String])
        #expect(allowed.count == URLCommand.hotkeyNames.count - 1)
        for name in allowed { #expect((try? MCPServer.command(tool: "toggle", arguments: ["feature": name]).get()) != nil, "\(name)") }
    }

    @Test func badArgumentsAreReportedToTheAgent() {
        let response = call(toolCall("toggle", ["feature": "banana"]))
        let result = response?["result"] as? [String: Any]
        #expect(result?["isError"] as? Bool == true)
        #expect(call(toolCall("recording", [:]))?["result"] != nil)
        #expect((call(toolCall("nope", [:]))?["error"] as? [String: Any])?["code"] as? Int == -32602)
    }

    @Test func relayOutcomeBecomesTheResult() {
        var seen: URLCommand?
        let response = call(toolCall("toggle", ["feature": "trail"])) { command in
            seen = command
            return .init(ok: false, text: "Mickey is not running")
        }
        #expect(seen == .hotkey(.toggleTrail))
        let result = response?["result"] as? [String: Any]
        #expect(result?["isError"] as? Bool == true)
        #expect((result?["content"] as? [[String: Any]])?.first?["text"] as? String == "Mickey is not running")
    }

    @Test func unknownMethod() {
        #expect((call(["jsonrpc": "2.0", "id": 3, "method": "resources/list"])?["error"] as? [String: Any])?["code"] as? Int == -32601)
    }

    @Test func linesRoundTrip() throws {
        let line = try #require(MCPServer.encode(["jsonrpc": "2.0", "id": 1, "result": [String: Any]()]))
        #expect(!line.contains("\n"))
        #expect(MCPServer.parseLine(line)?["id"] as? Int == 1)
        #expect(MCPServer.parseLine("not json") == nil)
    }
}
