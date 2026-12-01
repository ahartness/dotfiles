# Quickshell desktop

Hyprland launches the named `desktop-shell` config. Link it from the dotfiles
checkout with `bash link-configs.sh quickshell` if the config directory
isn't already linked. Run the full shell from a Hyprland session. The independent
clock preview can run in other Linux Wayland sessions.

```sh
quickshell -n -c desktop-shell
quickshell -c clock-preview
```

Use Quickshell 0.3.2 or newer with the Hyprland, Wayland, PipeWire, MPRIS,
SystemTray, Notifications, and UPower modules. The plugin scanner requires
Bash 4 or newer and GNU utilities. Use a Nerd Font for bar glyphs. App launching
uses `gtk-launch` and Ghostty. Session actions use `swaylock` and `systemctl`.
The existing media and brightness keys use `wpctl`, `playerctl`, and
`brightnessctl`. Install optional desktop settings apps as needed.

| Key | Action |
| --- | --- |
| Super+Space | Searchable command menu |
| Super+Alt+Space | Application launcher |
| Super+Ctrl+E | Emoji picker |
| Super+Ctrl+V | Clipboard history, when enabled |
| Super+Shift+Q | Session menu |
| Super+Alt+L | Lock with swaylock |

The command menu and the bar's launcher button both open **Apps**,
**Tools**, **Settings**, and **System**. Type to search across them. In
**Tools**, selecting an emoji copies it with `wl-copy`. The calculator opens
`qalc` in Kitty when both commands are installed.

### Clipboard history

With `wl-clipboard`, `jq`, Perl, Python 3, and `setpriv` installed, turn on
recording in the running shell:

```sh
quickshell -c desktop-shell ipc call shell setPluginEnabled omarchy.clipboard true
```

Open **Tools → Clipboard History** or press **Super+Ctrl+V**. Search the
history, press Enter to copy the selected item, then paste with the target
app's usual shortcut. Quickshell keeps up to 500 text and image entries under
`${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-quickshell`.
Use the panel's clear button to erase the history. Pass `false` to the command
above to stop recording.

## Appearance

The desktop uses the default palette unless you add `theme/colors.toml` or
`theme/shell.toml`. Set `DOTFILES_WALLPAPER` to an absolute image path in the
compositor environment to use the wallpaper layer.

## Plugins

The **Chicago Sports & Formula 1** widget (`dotfiles.sports`) shows a sports icon while idle
and live team scores during games (or **F1 LIVE** during a race). Scores are
checked every minute; simultaneous games appear together. Click it for up to three upcoming Bears, Cubs,
Blackhawks games and Formula 1 races per group, in the system's local time zone.
Unconfirmed times are labeled **Time TBD**. ESPN team schedules and Jolpica F1
are checked every 15 minutes; cached results remain available with a stale
notice when a feed fails. Manage its placement in **Settings → Bar Widgets**.

Open **Settings → Bar Widgets** from the desktop menu to configure the bar.
The terminal picker lists installed bar plugins and existing custom widgets.
Use Up/Down to select, Space to enable or disable, Left/Right to choose a
section, and `-`/`+` to move earlier/later within that section. Enter saves
and reloads the layout; Escape cancels. Existing widget options are preserved,
and saving backs up the previous user configuration. Some bundled widgets
still require the optional backends described below.

The complete upstream widget and plugin sources are bundled under [plugins](plugins).
The running shell enumerates their identifiers with
`quickshell -c desktop-shell ipc call shell listPlugins`.
The initial bar includes workspaces, a clock and calendar, tray, window title,
microphone, media, audio, battery status, and the notification indicator.
Edit [defaults/shell.json](defaults/shell.json) for the tracked layout.
Changes made by the shell are written to
`${XDG_DATA_HOME:-$HOME/.local/share}/dotfiles-quickshell/shell.json`, which
takes precedence once it exists. User plugins and menu overrides also live
in that data directory.

Workspace controls, running-window grouping, and fullscreen-aware dock
placement use the Hyprland integration.

The **NordVPN** bar widget shows the local connection status, refreshes every
ten seconds. Left-click opens connection controls and toggles for Kill Switch,
auto-connect, threat protection, LAN discovery, and notifications. Right-click
refreshes immediately; hover for status details.
It requires the `nordvpn` CLI; failed or timed-out checks show **Unavailable**.

Several bundled panels still expect Omarchy helpers or host services. In
particular, system updates, theme selection, reminders,
advanced power controls, hardware panels, and account integrations need
their respective backends. The default layout skips these backend-dependent
widgets. The bundled PAM lock, Polkit agent, fingerprint, idle, night light,
remote-session, battery automation, and local-model plugins are
disabled by default. The lock binding uses swaylock. Run a separate Polkit
agent if the session needs graphical authentication.

## Source

The QML host, plugins, local assets, and translations come from the Omarchy
`quattro` checkout at `8265a54909d46fde3b4cf59ca9bdad25a66c44bc`, under the
bundled [MIT license](LICENSE). The local defaults and menu use the existing
dotfiles applications and keybindings. Upstream component IDs remain stable
for layout and IPC compatibility.
