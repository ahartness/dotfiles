# Quickshell desktop

Niri and Hyprland launch the named `desktop-shell` config. Link it from the
dotfiles checkout with `bash link-configs.sh quickshell` if the config directory
isn't already linked. Run the full shell or the independent clock preview from
a Linux Wayland session.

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
| Super+Space | Application launcher |
| Super+Shift+Q | Session menu |
| Super+Alt+L | Lock with swaylock |

The desktop uses the default palette unless you add `theme/colors.toml` or
`theme/shell.toml`. Set `DOTFILES_WALLPAPER` to an absolute image path in the
compositor environment to use the wallpaper layer.

## Plugins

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

Niri workspaces use its IPC event stream. The dock lists pinned apps on Niri.
Running-window grouping, fullscreen-aware dock placement, and other
Hyprland-specific widgets still use the upstream Hyprland integration.

Several bundled panels still expect Omarchy helpers or host services. In
particular, system updates, theme selection, clipboard history, reminders,
advanced power controls, hardware panels, and account integrations need
their respective backends. The default layout skips these backend-dependent
widgets. The bundled PAM lock, Polkit agent, fingerprint, idle, night light,
remote-session, battery automation, local-model, and clipboard plugins are
disabled by default. The lock binding uses swaylock. Run a separate Polkit
agent if the session needs graphical authentication.

## Source

The QML host, plugins, local assets, and translations come from the Omarchy
`quattro` checkout at `8265a54909d46fde3b4cf59ca9bdad25a66c44bc`, under the
bundled [MIT license](LICENSE). The local defaults and menu use the existing
dotfiles applications and keybindings. Upstream component IDs remain stable
for layout and IPC compatibility.
