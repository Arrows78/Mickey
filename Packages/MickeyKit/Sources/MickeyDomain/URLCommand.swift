import Foundation

/// A command received through the `mickey://` URL scheme (Shortcuts, scripts, `open "mickey://toggle-ring"`)
/// or relayed by the MCP server. Parsing is pure; the app runs the command through the same handlers as the hotkeys.
public enum URLCommand: Equatable, Sendable {
    /// The action of a hotkey: toggles, flash the click effect, drawing mode.
    case hotkey(HotkeyAction)
    case startRecording, stopRecording, pauseRecording, resumeRecording
    case applyPreset(Preset)
    /// Shows the settings window, on a page when one is given.
    case openSettings(SettingsSection?)

    public static let scheme = "mickey"

    /// URL host of each hotkey action. Recording has its own commands (start, stop, pause, resume).
    public static let hotkeyNames: [(name: String, action: HotkeyAction)] = [
        ("toggle-mickey", .toggleMaster), ("toggle-spotlight", .toggleSpotlight), ("toggle-ring", .toggleRing),
        ("toggle-trail", .toggleTrail), ("toggle-click-feedback", .toggleClickFeedback),
        ("toggle-click-sounds", .toggleClickSound), ("flash-click", .showClickEffect),
        ("toggle-shake-locate", .toggleShakeToLocate), ("toggle-drawing", .toggleAnnotationMode),
        ("toggle-keystrokes", .toggleKeystrokes), ("toggle-zoom", .toggleLiveZoom), ("toggle-loupe", .toggleLoupe),
        ("toggle-focus", .toggleFocus), ("toggle-camera", .toggleCameraBubble), ("toggle-captions", .toggleCaptions),
    ]

    /// Every host of the scheme, for documentation and tests.
    public static var commandNames: [String] {
        hotkeyNames.map(\.name) + ["start-recording", "stop-recording", "pause-recording", "resume-recording", "preset", "open"]
    }

    /// The command a URL stands for, or nil when it is not a valid `mickey://` URL.
    public static func parse(_ url: URL) -> URLCommand? {
        guard url.scheme?.lowercased() == scheme,
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        else { return nil }
        // `mickey://toggle-ring` puts the command in the host, `mickey:toggle-ring` and `mickey:///toggle-ring` in the path.
        let path = components.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let host = components.host ?? ""
        let name: String
        if host.isEmpty { name = path } else if path.isEmpty { name = host } else { return nil }
        let query = Dictionary(components.queryItems?.compactMap { item in item.value.map { (item.name.lowercased(), $0) } } ?? [],
                               uniquingKeysWith: { first, _ in first })

        switch name.lowercased() {
        case "start-recording": return .startRecording
        case "stop-recording": return .stopRecording
        case "pause-recording": return .pauseRecording
        case "resume-recording": return .resumeRecording
        case "preset":
            return query["name"].flatMap { Preset(rawValue: $0.lowercased()) }.map(URLCommand.applyPreset)
        case "open":
            guard let page = query["page"]?.lowercased(), page != "settings" else { return .openSettings(nil) }
            return SettingsSection(rawValue: page).map { .openSettings($0) }
        case let other:
            return hotkeyNames.first { $0.name == other }.map { .hotkey($0.action) }
        }
    }

    /// The URL that triggers this command.
    public var url: URL {
        var components = URLComponents()
        components.scheme = Self.scheme
        switch self {
        case .hotkey(let action): components.host = Self.hotkeyNames.first { $0.action == action }?.name
        case .startRecording: components.host = "start-recording"
        case .stopRecording: components.host = "stop-recording"
        case .pauseRecording: components.host = "pause-recording"
        case .resumeRecording: components.host = "resume-recording"
        case .applyPreset(let preset):
            components.host = "preset"
            components.queryItems = [URLQueryItem(name: "name", value: preset.rawValue)]
        case .openSettings(let section):
            components.host = "open"
            components.queryItems = [URLQueryItem(name: "page", value: section?.rawValue ?? "settings")]
        }
        return components.url ?? URL(string: "\(Self.scheme)://")!
    }
}
