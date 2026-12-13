# Mickey features

The full list of what Mickey does, with every option and its limits. The [README](../README.md) has the short version. Defaults are given in parentheses; ranges are the values the sliders accept, and values outside them are brought back into range.

- [Master switch and rules](#master-switch-and-rules)
- [Cursor effects](#cursor-effects)
- [Annotations](#annotations)
- [Presenter tools](#presenter-tools)
- [Presets](#presets)
- [Automatic mode](#automatic-mode)
- [Menu bar and Dock](#menu-bar-and-dock)
- [Shortcuts](#shortcuts)
- [URL scheme](#url-scheme)
- [For AI apps (MCP server)](#for-ai-apps-mcp-server)
- [Saving and backup](#saving-and-backup)
- [Languages](#languages)
- [Accessibility](#accessibility)
- [Permissions](#permissions)
- [Limits](#limits)

## Master switch and rules

- **Enable Mickey** (on): while it is off nothing runs. No cursor effect is drawn, drawing ends and its annotations are hidden, every presenter tool is hidden, and a running recording or countdown stops (the movie is saved). Each tool keeps its own switch, so tools and annotations come back when Mickey is turned on again.
- **No dead toggles**: switching a cursor effect or a presenter tool on, starting to draw or starting a recording while Mickey is off turns Mickey on.
- **Always reachable**: the menu-bar icon and the Dock icon cannot both be off; the other one is turned back on.
- **Saved as you go**: every change is saved after a short delay and restored at launch.
- **Launch**: the first launch shows a four-step onboarding (welcome, spotlight, ring, menu bar; *Skip* or *Get Started* completes it). Later launches open Settings; a launch as a login item stays in the menu bar. Clicking the Dock icon or reopening the app brings Settings back. Quitting stops a running recording, saves the settings, removes the overlays and shows the pointer again.

## Cursor effects

Settings › **Cursor Effects** opens with a live preview of the enabled spotlight and ring on a light and a dark background.

### Spotlight

- Dims the screen under the pointer except a **circle**, a **horizontal bar** or a **vertical bar** (circle). Other screens are not dimmed.
- **Size** 150 (40–500), **bar thickness** 60 (20–400), **background darkness** 0.6 (0–1), **spotlight clarity** 1.0 (0–1; below 1 lets some darkness into the hole).
- **Hold a Key to Show** (none): Left Control, Right Command, Right Option, Right Shift or Right Control. The spotlight appears once the key has been held alone for the **hold delay** (0.5 s, 0–2 s) and hides on release; a click or scroll cancels a pending hold.
- **Turn Off When Moving** (off): the spotlight switches itself off when the pointer moves farther than the **distance** (40 pt, 10–400) from where it was switched on. Hold a Key to Show and Turn Off When Moving are mutually exclusive; the latest change wins.
- **Hide Cursor** (off): hides the system pointer while the spotlight is visible. macOS honours this only while Mickey is the active app; the pointer is always restored.
- Notes shown next to the key picker: Right Shift can trigger Sticky Keys or Slow Keys, Left Control conflicts with Control-click and Mission Control, Right Control is missing from Apple keyboards.

### Ring

- A ring around the pointer: **size** 50 (10–150), **thickness** 3 (1–20), **color** (blue).
- **Neon glow** (off), **contrast outline** (off: a 2 pt black or white edge, whichever contrasts more with the ring color, so it stays visible on any background), **animate** (off, a pulse) with **speed** 1.0 (0.25–3).

### Click feedback

- **Effects**: single ring, ripple, ring burst, color flash, particle burst, glow pulse, scale bounce (single ring), with a **Preview** button.
- **Color** (white), **size** 100 (20–300), **speed** 1.0 (0.25–3; the duration is the effect's base duration divided by speed), **line width** 3 (1–10).
- **Show on Mouse Clicks** (on): left, right or other button.
- **Show With a Key Tap** (none): a lone, short press (0.35 s at most) of the chosen modifier, with no other key, click or scroll meanwhile, flashes the effect at the pointer. A press that revealed the spotlight is not a tap. When the same key holds the spotlight and taps the effect, a quick tap flashes and a hold shows the spotlight.
- The *Flash the click effect* shortcut shows the effect on demand.
- Clicks made while drawing are strokes: no effect, no sound.
- A warning appears when the effect can never show (no clicks, no tap key, no shortcut).

### Click sounds

- **Volume** 0.5 (0–1); the built-in click or **any audio file** you choose (kept as a read-only bookmark). If the file is moved or deleted, Mickey falls back to the default sound, clears the choice and warns you. The system alert sound plays if playback fails.

### Trail

- **Styles**: solid, dots, dashed, particles, glow, stars, hearts (solid).
- **Length** 30 points (5–100), **width** 5 (1–30), **opacity** 0.8 (0–1), **color** (white), **fade speed** 1.0 (0.25–3), **spacing** 4 (1–10, discrete styles). Each point fades with its age and its place along the trail.

### Shake to locate

- On by default. Shake the mouse and a locator flashes at the pointer.
- **Sensitivity** 0.95 (0.1–1); **animation**: enlarged pointer (a pointer five times larger that shrinks back in one second) or shrinking ring (a large ring closes in on the pointer).
- Detection looks at the last 0.5 s of movement and waits 1.5 s between detections.

## Annotations

Settings › **Annotations**. Drawing starts only from the *Toggle annotation mode* shortcut, **Start Drawing** (menu bar or settings) or a `mickey://toggle-drawing` link; holding a key never starts it, and nothing draws while Mickey is off.

- **Tools**: freehand, arrow, rectangle, circle, line, highlighter, text and numbered callouts (numbered automatically). Two-point shapes smaller than 2 pt are ignored; text opens an inline editor on click.
- **Options**: default tool (freehand), color (red, eight presets plus a color picker), stroke width 4 (1–20), highlighter color (yellow) and size 32 (8–80), text and callout size 26 (14–60).
- **Floating toolbar** at the top of the screen: tools, colors, stroke width, undo, redo, copy as an image, clear all, stop.
- **Keys while drawing**: F, A, R, C, L, H, T, N pick the tools; ⌘Z undo (100 steps; drawing after an undo drops the redo history), ⇧⌘Z redo, ⌘C copy the drawing as a transparent image cropped to what was drawn, ⌘⌫ clear all, Esc stop. On layouts without Latin letters these answer to the US key positions.
- **Auto-fade** (off) removes each annotation after a delay of 5 s (1–30); **Clear on exit** (off) erases everything when drawing ends.
- The canvas covers the screen under the pointer.

## Presenter tools

Each tool has its own page, its own switch and a permission row where one is needed. Tools waiting for a permission retry as soon as it is granted.

| Tool | What it does | Options (default) | Permission |
| --- | --- | --- | --- |
| **Keystrokes** | Shows ⌃⌥⇧⌘ plus the key you press; repeats within 1 s collapse into `×n`; at most 4 items at a time, each fading after the display time. | Shortcuts Only (on: hides plain typing, including Space and ⇧ + letter, but shows ↩ ⇥ ⌫ ⎋, arrows and F-keys); style classic, glass, keycaps, neon, minimal (classic) with an accent color for glass and neon; position bottom center, bottom left, bottom right, top center; text size 28; display time 1.5 s. | Input Monitoring |
| **Live Zoom** | Magnifies the whole screen under the pointer while the spot under the pointer stays put; move the pointer to pan. The magnification glides in and out. | Always or on click (always): on click zooms in around each click, stays for the hold time (another click restarts it), then glides out; magnification 2× (1.25–6×); animation 0.35 s (0.1–1.5); stay zoomed 1.5 s (0.5–5). | Screen Recording |
| **Loupe** | A magnifying bubble that follows the pointer; with live zoom it magnifies the zoomed area. | Shape circle or rounded square; size 240 pt; magnification 2.5× (1.5–8×); border color (white). | Screen Recording |
| **Focus** | Dims everything except the frontmost window, ten times a second, following you as you switch apps. | Dim amount 0.55; corner radius 10; margin 6 pt. | none |
| **Camera bubble** | Your default webcam in a draggable, always-on-top bubble, kept where you drag it until size or corner change. | Shape; corner bottom right; size 200 pt; mirror (on); border color (white). | Camera |
| **Captions** | Live subtitles of what you say, recognised on your Mac when the language supports it; a new recognition task starts every 50 s or after silence. | Language (system); position bottom or top; text size 30; lines 2; background 0.65. | Microphone, Speech Recognition |
| **Recorder** | Records the screen under the pointer, effects and annotations included, to `~/Movies/Mickey/Mickey Recording <date> at <time>.mov` (HEVC), then reveals the file in Finder. | See below. | Screen Recording |

Live Zoom and Loupe capture the screen without Mickey's own windows; the recorder keeps them, so effects appear in recordings.

### Recorder

- **Start / stop** from the menu bar, Settings › Recorder & Camera, the shortcut or a URL; the elapsed time is shown (the time paused does not count).
- **Countdown** 3 s (0–10), **quality** Full HD 1920 px, QHD 2560 px or 4K 3840 px wide (4K), **frame rate** 30 or 60 (60), **show pointer** (on), **record system audio** (on).
- **Area**: whole screen, or a selected region. With a region, starting dims the screen and lets you drag the rectangle (Esc or less than 100 pt cancels); the movie is that region, scaled down to the quality if needed.
- **Pause / resume** (⌃⌥⌘P, the popover or the page) stops adding to the movie while the capture keeps running; the time paused is cut from the file. The menu-bar icon turns red while recording and orange while paused.
- **Show recordings** opens the folder; a recording in progress is finished when you quit.

## Presets

Three presets switch several effects at once. They turn Mickey on and keep your colors, sizes and shortcuts. Apply them from General, the menu-bar popover or `mickey://preset?name=…`.

| Preset | Effects |
| --- | --- |
| **Presentation** | Ring, click feedback on clicks, spotlight on a held key (Left Control unless you set one), shake to locate. |
| **Tutorial video** | Ring, click feedback, click sounds, keystrokes, shake to locate. |
| **Discreet** | A click flash on a tap key only (Left Control unless you set one), shake to locate. |

## Automatic mode

Settings › General › **Automatic mode** (off). While a watched app runs, Mickey applies a preset, then restores your previous settings when the app quits, unless you changed settings meanwhile.

- **Watched apps**: Zoom, Microsoft Teams, FaceTime, Keynote, PowerPoint, QuickTime Player, OBS, Loom, Webex, Discord. Each app can have its own preset; the others use the default preset.
- When several watched apps run, the first one in the list decides. Switching from one to another switches presets; your own settings come back when the last one quits.
- Turning Automatic mode off, or changing its preset, counts as no change: your settings come back, or the new preset applies. Quitting while a preset applies saves your previous settings, not the preset.

## Menu bar and Dock

- **Menu-bar popover**: master switch, the toggles you choose with their shortcuts, Start/Stop Drawing, Record Screen / Stop Recording, Presets, the latest tool message, Settings and Quit. The icon is dimmed while Mickey is off.
- **General**: launch at login (with the approval and failure states shown), show in menu bar, show in Dock, a warning when macOS hides the menu-bar icon, **theme** (System, Light, Dark), **menu-bar contents** (one checkbox per toggle, all on), **update rate** 60 Hz (30–120).
- **Settings window**: 940 × 720 pt, closes with Esc, stays open when the app deactivates. Sidebar pages: Cursor Effects, Annotations, Keystrokes, Live Zoom, Loupe, Focus, Recorder & Camera, Captions, General, Shortcuts, Backup, Help, Permissions, About. Problems reported by a tool show in a dismissible banner above the page.
- **Help**: searchable (⌘F), grouped, with a *Jump to a feature* row and links to the related page.
- **About**: version, privacy statement, **Copy Diagnostics** (version, macOS, permission states and settings, with no personal data), Show Recordings.

## Shortcuts

Every action has a global shortcut, **⌃⌥⌘** plus a letter by default (the key printing that letter in your layout; layouts without Latin letters use the US key positions).

| Shortcut | Action | Shortcut | Action |
| --- | --- | --- | --- |
| `⌃⌥⌘M` | Toggle Mickey | `⌃⌥⌘D` | Toggle drawing |
| `⌃⌥⌘S` | Toggle spotlight | `⌃⌥⌘Y` | Toggle keystrokes |
| `⌃⌥⌘R` | Toggle ring | `⌃⌥⌘Z` | Toggle live zoom |
| `⌃⌥⌘T` | Toggle trail | `⌃⌥⌘O` | Toggle loupe |
| `⌃⌥⌘C` | Toggle click feedback | `⌃⌥⌘W` | Toggle focus |
| `⌃⌥⌘K` | Toggle click sounds | `⌃⌥⌘E` | Toggle camera bubble |
| `⌃⌥⌘F` | Flash the click effect | `⌃⌥⌘A` | Toggle captions |
| `⌃⌥⌘L` | Toggle shake to locate | `⌃⌥⌘V` | Start / stop recording |
| `⌃⌥⌘P` | Pause / resume recording | | |

- **Recording a shortcut** (Settings › Shortcuts): at least one of ⌃ ⌥ ⌘ (F-keys may be used alone); ⌘ alone, ⇧ alone and ⌥ or ⌥⇧ alone are refused. Registered shortcuts pause while one is being recorded.
- **Conflicts**: a combination used by an enabled macOS shortcut or by another Mickey action is refused; one used by your own *All Applications* app shortcut, or a widely used app shortcut (reopen tab, developer tools, full screen…), gives a warning. A shortcut registered by another app cannot be detected.
- **Restore** one action's default, **Reset to Defaults**, **Clear All** (both ask for confirmation).
- A toggle inverts the matching setting; the shortcuts for the flash, recording and pause are commands and leave settings untouched.

## URL scheme

`mickey://` links drive the running app from Shortcuts, scripts or any program, through the same handlers as the shortcuts. They are on by default and can be switched off in Settings › General › **URL commands** (**Allow URL commands**); while off they are ignored and a message explains why.

| Link | Action |
| --- | --- |
| `mickey://toggle-mickey` | Toggle Mickey (the master switch) |
| `mickey://toggle-spotlight` | Toggle the spotlight |
| `mickey://toggle-ring` | Toggle the ring |
| `mickey://toggle-trail` | Toggle the trail |
| `mickey://toggle-click-feedback` | Toggle click feedback |
| `mickey://toggle-click-sounds` | Toggle click sounds |
| `mickey://flash-click` | Flash the click effect at the pointer |
| `mickey://toggle-shake-locate` | Toggle shake to locate |
| `mickey://toggle-drawing` | Enter or leave drawing mode |
| `mickey://toggle-keystrokes` | Toggle keystrokes |
| `mickey://toggle-zoom` | Toggle live zoom |
| `mickey://toggle-loupe` | Toggle the loupe |
| `mickey://toggle-focus` | Toggle focus |
| `mickey://toggle-camera` | Toggle the camera bubble |
| `mickey://toggle-captions` | Toggle captions |
| `mickey://start-recording` | Start recording (does nothing when already recording) |
| `mickey://stop-recording` | Stop and save the recording, or cancel a countdown |
| `mickey://pause-recording` | Pause a running recording |
| `mickey://resume-recording` | Resume a paused recording |
| `mickey://preset?name=presentation` | Apply a preset: `presentation`, `tutorial` or `discreet` |
| `mickey://open?page=settings` | Show Settings; `page` may also be a page name: `effects`, `annotations`, `keystrokes`, `zoom`, `loupe`, `focus`, `recorder`, `captions`, `general`, `hotkeys`, `backup`, `help`, `permissions`, `about` |

```bash
open "mickey://toggle-ring"
open "mickey://preset?name=tutorial"
```

- Names are not case sensitive; unknown links are ignored. Toggles flip the current state, so run them once.
- Presenter tools and the recorder still need their own permissions. Starting a recording from a link asks for nothing more than the shortcut would.
- If Mickey is not running, macOS launches it and the link is delivered once it is up.
- In Shortcuts, use the **Open URLs** action.

## For AI apps (MCP server)

`Mickey --mcp` is a [Model Context Protocol](https://modelcontextprotocol.io) server on stdio. It shows no interface and keeps no state: each tool call is forwarded to the running Mickey as one of the URL commands above, through Launch Services. It needs no network entitlement and nothing outside the app sandbox, and the **Allow URL commands** setting governs agents too.

Settings › General › URL commands › **Copy MCP configuration** copies the JSON for your client, with the path of this copy of the app:

```json
{
  "mcpServers": {
    "mickey": { "command": "/Applications/Mickey.app/Contents/MacOS/Mickey", "args": ["--mcp"] }
  }
}
```

| Tool | Arguments | Does |
| --- | --- | --- |
| `toggle` | `feature`: `mickey`, `spotlight`, `ring`, `trail`, `click-feedback`, `click-sounds`, `shake-locate`, `drawing`, `keystrokes`, `zoom`, `loupe`, `focus`, `camera`, `captions` | Same as the feature's shortcut |
| `flash_click` | none | Flash the click effect |
| `recording` | `action`: `start`, `stop`, `pause`, `resume` | Control the recording |
| `apply_preset` | `name`: `presentation`, `tutorial`, `discreet` | Apply a preset |
| `open_settings` | `page` (optional) | Show Settings |

Limits: the server only sends commands, so it cannot read the state of Mickey back; it answers an error when Mickey is not running (it never launches it) and it cannot tell whether the app accepted the command when URL commands are off.

## Saving and backup

- **Settings** are one versioned JSON document in the app's user defaults (schema version 5). Unknown or invalid values fall back to their default one field at a time, so a damaged entry never resets everything; migrations add new shortcuts and menu-bar toggles without overriding your choices.
- **Settings › Backup**: **Export settings** writes a JSON file you choose; **Import settings** replaces your settings with an exported file (a file that is not a Mickey export is refused). The custom click sound, the login-item state and the onboarding flag stay on the Mac. **Restore defaults** (with confirmation) keeps the onboarding state and the login item.
- **Recordings** go to `~/Movies/Mickey`; they are your files and are never removed.
- **Review prompt**: the system rating prompt is requested at most once per session and not before 5 launches, 30 active minutes, 5 minutes into the session, never while drawing, while the spotlight is visible or outside the Settings window, and at most every 120 days.
- Nothing is sent anywhere: see the README's *What leaves your Mac*.

## Languages

English and French, following the macOS language; English is the fallback. Every text, the permission prompts and the help are translated. The reference table is generated from the code and checked in CI; adding a language is described in [LOCALIZATION.md](LOCALIZATION.md).

## Accessibility

- **Reduce Motion**: click effects, the locator, the ring pulse, particle drift, the focus glide, the zoom glide, HUD transitions, the onboarding and the settings cards fade in place instead of scaling or moving.
- **VoiceOver**: sliders, pickers, color wells and the annotation toolbar are named; selected tools, colors and sidebar pages are announced as selected.
- Every action can be driven from the keyboard, from the menu bar or from a URL, and the shortcuts can all be changed.
- Overlays are click-through: they never take focus or block what is under them.

## Permissions

Cursor effects, annotations and Focus need none. Each presenter tool asks only for what it uses; every settings page shows the state with an **Allow…** (system prompt) or **Open System Settings** button, and Settings › Permissions lists them all.

| Permission | Used by |
| --- | --- |
| Input Monitoring | Keystrokes (text is never recorded) |
| Screen Recording | Live Zoom, Loupe, Recorder |
| Camera | Camera bubble |
| Microphone, Speech Recognition | Captions |

## Limits

- macOS only hides the system pointer for the active app, so **Hide Cursor** works while Mickey is frontmost.
- Global shortcuts registered by other apps cannot be detected.
- Live Zoom and Loupe show the screen without Mickey's own windows, which are drawn above them.
- Mickey has no network access, so it cannot check for updates: update with `brew upgrade --cask mickey` or download a new release.
- Releases are signed ad hoc and not notarised: macOS blocks the first launch (see the README).
