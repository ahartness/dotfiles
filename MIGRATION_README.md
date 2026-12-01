# Omarchy to Dotfiles Migration

This workspace is for selectively migrating useful configuration and tooling
from [Omarchy](https://omarchy.org/) into my personal dotfiles. The goal is not
to fork, reproduce, or maintain the full Omarchy setup. I only want to adopt the
parts that improve my own environment and can be maintained independently.

## Workspace layout

| Path | Purpose | Working branch |
| --- | --- | --- |
| `dotfiles/` | My personal configuration and the destination for migrated work | `migration` |
| `omarchy/` | Reference checkout used to study the original implementation | `quattro` |

The `dotfiles/` repository remains the source of truth. Files in `omarchy/`
should be treated as reference material rather than copied wholesale.

## Migration principles

- Migrate one feature at a time.
- Understand a feature and its dependencies before bringing it over.
- Prefer small, self-contained configuration or scripts over Omarchy-specific
  abstractions.
- Adapt paths, package assumptions, keybindings, and defaults to my setup.
- Avoid pulling in installers, branding, hardware handling, or system-wide
  behavior unless I explicitly need it.
- Record the upstream source and any local changes so the result is easy to
  maintain.
- Test each feature on the `migration` branch before merging it into the main
  dotfiles branch.

## Feature tracker

Use this as the running list of features to investigate and migrate. Add an item
when something in Omarchy looks useful, then move it through the checklist as
work progresses.

### To evaluate

These are areas shared by both repositories and are candidates for review, not
commitments to migrate them.

- [ ] Hyprland configuration and helper scripts
- [ ] Terminal configuration (`ghostty`, `kitty`, and/or `alacritty`)
- [ ] Btop configuration
- [ ] Shell configuration, aliases, and helper functions
- [ ] Git and lazygit configuration
- [ ] Theme and color-management pieces
- [ ] Screenshot, screen-recording, OCR, and QR capture tools
- [ ] Clipboard helpers
- [ ] Audio input, output, and volume helpers
- [ ] Display, brightness, and monitor helpers
- [ ] Application launchers and desktop entries
- [ ] Package or application installation helpers
- [ ] Systemd user services and autostart configuration
- [ ] Fonts and font configuration

### In progress

<!-- Move active items here and note the source, destination, and dependencies. -->

- [ ] Quickshell clock preview
- [ ] Quickshell desktop shell for Hyprland
- [ ] Firefox picture-in-picture window rule
- [ ] Hyprland screenshot-to-clipboard shortcut

### Migrated

<!-- Check off completed items and include a commit or short implementation note. -->

- [x] Tmux zoom status indicator in the existing status bar
- [x] Codex Limits widget for remaining account allowance in Quickshell
- [x] Quickshell command menu, emoji picker, and clipboard history

### Rejected or deferred

<!-- Keep reviewed items here so they do not need to be investigated again. -->

- Omarchy provisioning, installers, and system helpers. The corresponding Quickshell panel sources are included. Their host integrations need separate work.
- Further tmux migration, including keybinding help. Tmux is outside the planned near-term workflow.

## Per-feature notes template

Copy this section for each feature being worked on:

```markdown
### Feature name

- Status: evaluating | in progress | migrated | deferred | rejected
- Omarchy source: `omarchy/path/to/source`
- Dotfiles destination: `dotfiles/path/to/destination`
- Dependencies:
- Local changes:
- Test/verification:
- Follow-up work:
```

### Tmux zoom status indicator

- Status: migrated
- Omarchy source: `omarchy/config/tmux/tmux.conf` (`status-right`)
- Dotfiles destination: `dotfiles/config/tmux/tmux.conf` (the existing `tmux` link target under `${XDG_CONFIG_HOME:-~/.config}`)
- Dependencies: tmux and its built-in `window_zoomed_flag` format.
- Local changes: Added the `ZOOM` flag to the existing status line alongside `COPY`, `PREFIX`, and the hostname. The indicator uses the existing blue foreground.
- Test/verification: tmux 3.8 loaded the full config on a temporary socket. With two panes, `ZOOM` appeared on zoom and cleared on restore. `git diff --check` and `bash -n link-configs.sh` passed. The targeted linker dry run stopped at `local -n` under macOS Bash 3.2. The existing linker requires Bash 4.3 or newer.
- Follow-up work: If the config is already linked, reload it in the tmux session with prefix then `q` and toggle pane zoom with prefix then `z`. Otherwise, use `link-configs.sh tmux` with a compatible Bash.

### Quickshell clock preview

- Status: in progress, pending Linux Wayland verification.
- Omarchy source: `omarchy/shell/plugins/panels/clock/{BarWidget.qml,manifest.json,WallClock.qml,Model.js}`. `omarchy/shell/plugins/bar/Bar.qml` hosts the widget, `omarchy/shell/shell.qml` loads the plugins, and `omarchy/default/hypr/autostart.lua` starts the shell through `omarchy/bin/omarchy-launch-shell`. The package is listed in `omarchy/install/omarchy-base.packages`. Omarchy uses `omarchy/default/systemd/user/omarchy-clock-resync.{timer,service}` for clock and timezone resync.
- Dotfiles destination: `dotfiles/config/quickshell/clock-preview/shell.qml`. The existing `quickshell` linker target includes the preview.
- Dependencies: Quickshell with Qt Quick and a Wayland compositor with layer-shell support, such as Niri or Hyprland.
- Local changes: Adapted the weekday/time display and right-click format switch as a bottom-right panel with zero reserved desktop space. A Qt timer updates at epoch-minute boundaries. The alternate format uses the locale's long date format and resets when the preview exits. The preview uses a small fixed palette and starts on demand. It picks up clock changes on the next timer tick.
- Test/verification: Node checks exercised the QML timer's JavaScript at a minute boundary and across daylight-saving fall-back, and verified the format toggle. Both linker scripts passed Bash syntax checks. A targeted linker dry run picked up the parent Quickshell directory. Quickshell and Qt QML tools are unavailable on this Mac.
- Follow-up work: From a Linux Wayland session with the config linked, run `quickshell -c clock-preview`. Confirm the panel appears at the bottom right without moving tiled windows, updates across a minute boundary, switches formats on right-click, and closes with Ctrl+C.

### Firefox picture-in-picture window rule

- **Status** — In progress, pending an interactive browser check.
- **Omarchy source** — `omarchy/default/hypr/apps/pip.lua` at `5b024bd9a`.
- **Dotfiles destination** — `config/hypr/modules/rules.lua`, loaded by the existing Hyprland config.
- **Dependencies** — Hyprland's Lua window rules and Firefox.
- **Local changes** — Float and pin Firefox picture-in-picture windows near the upper-right corner while keeping Firefox's initial window size and preserving the aspect ratio on resize.
- **Test and verification** — Lua syntax and the Hyprland 0.57.2 config parser passed. The parser used a temporary stub for the checkout's ignored `modules/monitors.lua`.
- **Follow-up** — Open a Firefox video in picture-in-picture and switch workspaces to check placement and pinning.

### Hyprland screenshot-to-clipboard shortcut

- **Status** — In progress, pending a graphical clipboard check.
- **Omarchy source** — `omarchy/default/hypr/bindings/utilities.lua` and `omarchy/bin/omarchy-capture-screenshot` at `5b024bd9a`.
- **Dotfiles destination** — `config/hypr/modules/keybindings.lua`, loaded by the existing Hyprland config.
- **Dependencies** — `slurp`, `grim`, and `wl-copy`.
- **Local changes** — The spare `Print` key selects a region and copies it as PNG. The workflow uses the existing capture tools and keeps `Super+Shift+S` as the Swappy editing shortcut.
- **Test and verification** — Lua syntax and the Hyprland 0.57.2 config parser passed with a temporary monitor module stub. Stubbed shell commands verified a successful copy, cancellation, capture failure, and cleanup. The targeted linker dry run confirmed the existing `hypr` target.
- **Follow-up** — In Hyprland, press `Print` and paste the result into an app that accepts images.

### Codex Limits widget for Quickshell

- **Status** — Migrated for remaining Codex account allowance.
- **Omarchy source** — `omarchy/bin/omarchy-agent-usage-codex` at `5b024bd9a` uses the Codex CLI app-server's `account/rateLimits/read` method.
- **Dotfiles destination** — `config/quickshell/desktop-shell/plugins/ai-tokens/` and the default bar layout in `config/quickshell/desktop-shell/defaults/shell.json`.
- **Dependencies** — Quickshell, Python 3, and the Codex CLI signed in with ChatGPT. Fetching limits needs a network connection.
- **Local changes** — The bar shows the percentage of allowance left and prefers the account's weekly window. Click to refresh and see all available windows, local reset times, and a link to the usage dashboard. The widget slot keeps its existing ID for saved layouts.
- **Test and verification** — The signed-in CLI returned 5-hour and weekly windows. Synthetic app-server replies verified monthly and model-specific windows, spend limits, compatibility with older replies, and the sign-in state.

### Quickshell command menu and launcher tools

- **Status** — Migrated.
- **Omarchy source** — `default/hypr/bindings/{utilities,clipboard}.lua`, `default/omarchy/omarchy-menu.jsonc`, `shell/plugins/{menu,emojis,clipboard}/`, and `bin/omarchy-menu-emoji-insert` at `5b024bd9a`.
- **Dotfiles destination** — `config/hypr/modules/keybindings.lua` and the menu, emoji, and clipboard integration under `config/quickshell/desktop-shell/`.
- **Dependencies** — The existing Quickshell desktop and Hyprland. Emoji copying uses `wl-copy`. Clipboard history also needs `wl-paste`, `jq`, Perl, Python 3, and `setpriv`. The calculator row appears if Kitty and `qalc` are installed.
- **Local changes** — Super+Space opens the command menu. Super+Alt+Space opens Apps directly. Tools provides emoji, clipboard history, and calculator actions alongside the existing settings and session menus. The two pickers copy the selection for manual paste. Clipboard recording is opt-in and stores local history under `${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-quickshell`.
- **Test and verification** — Hyprland parsed the linked configuration. Nested Hyprland confirmed the menu and app list, launched the calculator, copied an emoji, and restored synthetic multiline text and PNG entries byte-for-byte.
- **Follow-up** — Check the key chords in the target Hyprland session and enable clipboard recording if desired. Omarchy's appearance, installation, removal, update, and other host-specific actions remain separate migrations.

### Quickshell desktop shell for Hyprland

- Status: in progress, pending interactive checks in the target Hyprland session.
- Omarchy source: `omarchy/shell/`, `omarchy/config/omarchy/shell.json`, `omarchy/default/i18n/*/{shell,menu}.json`, `omarchy/default/omarchy/launcher.hides`, `omarchy/default/hypr/autostart.lua`, and `omarchy/bin/omarchy-launch-shell` at `8265a54909d46fde3b4cf59ca9bdad25a66c44bc`.
- Dotfiles destination: `config/quickshell/desktop-shell/`, with startup and keybindings in `config/hypr/modules/`. Niri and Noctalia configs are archived under `backups/`.
- Dependencies: Quickshell 0.3.2 or newer with the modules listed in the [desktop-shell README](config/quickshell/desktop-shell/README.md), Qt Quick, Hyprland, Bash 4+, and GNU utilities. `gtk-launch` and Ghostty support app launching. `swaylock`, `systemctl`, `wpctl`, `playerctl`, and `brightnessctl` support session and media controls.
- Local changes: Imported the QML host and plugin tree under the upstream MIT license. Adapted paths, the default layout and menu, workspaces, wallpaper, audio selection, and dock settings. Hyprland starts the named config. The workspace bar, dock, and logout use Hyprland. PAM lock, Polkit, idle, and other host-specific services are disabled by default.
- Test/verification: Quickshell 0.3.2 loaded the configuration in nested Hyprland. IPC returned `ok` and listed the workspace, clock, and tray plugins. Interactive desktop behavior and audio remain to be checked.
- Follow-up work: Run the [Quickshell testing guide](config/quickshell/TESTING.md) in the target Hyprland session. The [desktop-shell README](config/quickshell/desktop-shell/README.md) lists backend gaps.

#### Pending migration after source review

All 319 files from the reference `shell/` tree are present, including 44 plugin manifests. The remaining gaps are in the shell's actions, compositor integration, and external services.

| Area | Remaining work |
| --- | --- |
| Hyprland validation | Check login startup, output hotplug, tray and notifications, lock and unlock, and suspend and resume in the target session. |
| Session services | The menu locks before its own suspend command. Automatic idle lock and locking for other suspend or lid-close paths need session integration. The archived Noctalia configuration enabled a Polkit agent. Verify whether the target session supplies one. Omarchy's shell supervisor and clock resync timer are also outside the port. |
| Default UI actions | The launcher and app grid still offer removal through the missing `omarchy-remove-launcher-entry` helper. The battery panel reads basic UPower data but queries missing status and profile helpers when open. Middle-click on the clock still calls `omarchy-menu-timezone`. |
| Compositor behavior | Verify the existing workspace bindings and bar indicators with multiple monitors. Per-monitor workspace allocation and layout switching are separate features. |
| Widget parity | Ten widgets from Omarchy's default bar are outside the local default layout. Network, Bluetooth, display, keyboard layout, updates, world clock, weather, camera, agents, and MV7+ need individual verification or backend work. Image and theme selection and reminders also retain Omarchy helper calls. The optional input-method watcher and startup cover reference unbundled files at `default/input-methods/indicator.py` and `default/splash/ui/Logo.qml`. |
| Noctalia workflows | The archived config enabled display switching, NordVPN, Arch updates, timer, and Polkit plugins. Confirm which of those workflows need replacements. The OnePassword launcher was already disabled. |

## Suggested workflow

1. Add the feature to **To evaluate**.
2. Inspect its Omarchy files, scripts, packages, and runtime dependencies.
3. Decide whether to copy, rewrite, or skip it.
4. Move it to **In progress** and add per-feature notes.
5. Implement the smallest useful version in `dotfiles/`.
6. Test it in isolation and confirm existing configuration still works.
7. Commit the feature separately, then move it to **Migrated**.

## Out of scope by default

- Recreating the complete Omarchy installation
- Tracking every upstream Omarchy change
- Copying Omarchy branding or opinionated defaults without a personal use case
- Importing machine-specific hardware configuration that does not apply to my
  systems
- Adding system-wide changes when a user-level configuration is sufficient
