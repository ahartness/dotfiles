# Testing Quickshell on Hyprland

Run these checks from the root of the `dotfiles` checkout in a Hyprland
session. The [desktop-shell README](desktop-shell/README.md) lists the required
Quickshell version, modules, and desktop tools.

## Try the checkout before linking

Start with the clock preview. It can run alongside your current shell.

```bash
quickshell -p "$PWD/config/quickshell/clock-preview/shell.qml"
```

Confirm the clock appears at the bottom right without shifting tiled windows.
Right-click twice to switch to the full date and back, wait for a minute
boundary, then press Ctrl+C to close it.

For the full shell, use a session where Noctalia, another bar, and any separate
notification daemon are stopped. This gives Quickshell the desktop space and
notification service it needs for the test. Run it in the foreground so you
can see QML errors and stop it with Ctrl+C.

```bash
quickshell -n -p "$PWD/config/quickshell/desktop-shell/shell.qml"
```

Confirm the bar and clock appear. Open the application menu from the bar,
launch a regular application, click the clock to open its calendar, and click
a workspace. If the shell exits or the bar is blank, save the first error from
the terminal. Check the [Quickshell config guide](https://quickshell.org/docs/v0.3.2/guide/introduction/#config-files) if it cannot find the config.

## Test compositor startup

Preview the link first. Include the compositor config in the link command if it
isn't already linked to this checkout.

```bash
bash link-configs.sh --dry-run quickshell
bash link-configs.sh quickshell
```

The linker backs up any previous destination as `quickshell.bak.<timestamp>`.
Check for Hyprland config errors after logging in.

```bash
hyprctl configerrors
```

After a fresh login, the bar should appear without launching it manually.
Check that the named instance responds and discovers its plugins.

```bash
quickshell -c desktop-shell ipc call shell ping
quickshell -c desktop-shell ipc call shell listPlugins
```

Expect `ok` from `ping` and entries such as `omarchy.clock`,
`omarchy.workspaces`, and `omarchy.tray` in the plugin list.

## Desktop checks

| Area | Expected behavior |
| --- | --- |
| Command menu | Super+Space opens Apps, Tools, Settings, and System. Type a tool name to find it from the root menu. Escape closes the menu. |
| Application launcher | Super+Alt+Space opens the app list. Search for and launch an installed app. |
| Emoji picker | Search for Emoji Picker in the command menu or press Super+Ctrl+E. Select an emoji and paste it into an app. |
| Clipboard history | Enable the plugin as described in the README. Copy two test values. Press Super+Ctrl+V, search for the older value, choose it, and paste to confirm the original contents. |
| Session menu | Super+Shift+Q opens the session actions. Escape dismisses the menu. |
| Clock and calendar | Left-click opens the calendar, month navigation works, and right-click cycles the clock format. |
| Workspaces and outputs | With two monitors attached, click and scroll workspace controls on each bar. Check that the active workspace follows each output. Disconnect and reconnect an external monitor and confirm the bar follows it. |
| Tray and notifications | Open a tray app's menu. Run `notify-send "Quickshell test" "Notification from the smoke test"` and confirm the toast appears. |
| Audio, media, and brightness | Play media, then test volume up/down, mute, next or play/pause, and brightness on hardware with backlight controls. Check both the actual change and the bar status. |
| Codex limits | With the Codex CLI signed in, click the Codex bar label. Compare the remaining percentages and local reset times with `/status` or the usage dashboard. Check that the bar shows the weekly percentage when available. Click outside to dismiss the popup. |
| Dock | Check that pinned apps launch. Check running-app grouping and fullscreen behavior. |
| Lock and suspend | Save your work, then use Super+Alt+L and unlock successfully. After that passes, try **Suspend** from the session menu and verify that the session is locked when you resume. |
| Wallpaper | If `DOTFILES_WALLPAPER` is set to an absolute image path in the compositor environment, confirm the image appears on each output. |

## Known gaps and reporting

Quickshell scans installed application launchers at startup. Warnings about
tab-indented `[Desktop Entry]` headers come from the installed `.desktop`
files. Use `desktop-file-validate` to check affected launchers. If another
notification daemon owns the session's notification service, Quickshell waits
for it to release the service.

Install `inotifywait` from `inotify-tools` if you want automatic reloads for
local plugin edits. Plugins are still discovered at startup without the watcher.

App removal, the clock's middle-click timezone picker, advanced power
controls, and other optional widgets can require Omarchy
helpers. The session menu's suspend action has its own lock step. Idle lock,
lid-close locking, and other suspend paths are separate integration work.
The [desktop-shell README](desktop-shell/README.md#plugins) tracks the bundled
features and their dependencies.

For a failure, record the compositor and Quickshell versions, the config launch
command, the action that failed, and the first relevant QML or IPC error. If
the bar layout differs from the repository defaults, check for an override at
`${XDG_DATA_HOME:-$HOME/.local/share}/dotfiles-quickshell/shell.json`.
