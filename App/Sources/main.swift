import AppKit

// `Mickey --mcp` serves AI agents over stdio and never shows an interface.
if MCPStdio.isRequested { MCPStdio.run() }

let delegate = AppDelegate()
NSApplication.shared.delegate = delegate
NSApplication.shared.run()
