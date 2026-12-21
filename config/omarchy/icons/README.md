# Omarchy Papercraft icons

These 26 SVG templates use the active Omarchy theme’s colors. The `icon_mark` accent matches Ghostty and Files. In Nord it renders as gold (`#ebcb8b`). The templates override individual Papercraft icons and leave the rest of the set in place.

## Install on another Omarchy computer

Clone or copy the dotfiles repository to the other computer. If you only want the icons, transfer this entire `icons` folder, including `papercraft/`. Run the following in Bash on the destination computer. Adjust the first line if you saved the folder elsewhere.

```bash
cd ~/Work/dotfiles/config/omarchy/icons || exit 1
(
  set -e
  dest="$HOME/.config/omarchy/icons/papercraft"
  mkdir -p "$dest"
  cp --backup=numbered papercraft/*.svg.tpl "$dest/"
  omarchy icons set Papercraft
  omarchy icons current
)
```

The copy keeps numbered backups of any same-named templates already on the destination. The last command should print `Papercraft`. Selecting Papercraft redraws the icons using your current theme. To also switch the whole desktop to Nord, run `omarchy theme set nord`.

Open the launcher and check an installed app such as VLC. The templates do not install apps or create shortcuts. You can install them before installing the apps.

## Included icons

| Application | Launcher icon name |
| --- | --- |
| Assetto Corsa Competizione | `steam_icon_805550` |
| Balatro | `steam_icon_2379780` |
| Chess | `chess` |
| Counter-Strike 2 | `steam_icon_730` |
| Dead Cells | `steam_icon_588650` |
| Deadzone: Rogue | `steam_icon_3228590` |
| Deep Rock Galactic: Survivor | `steam_icon_2321470` |
| Epic Games Launcher | `EpicGamesLauncher` |
| Godot Engine Mono | `godot-mono` |
| Grand Theft Auto V Legacy | `steam_icon_271590` |
| iMessage (BlueFerry) | `io.weirdware.BlueFerry` |
| Jagex Launcher | `jagex-launcher` |
| Oversteer | `io.github.berarma.Oversteer` |
| Path of Exile 2 | `steam_icon_2694490` |
| Plex | `plex` |
| Proton Mail | `proton-mail` |
| qBittorrent | `qbittorrent` |
| SamRewritten | `samrewritten-adw` |
| Shelly | `shelly` |
| Solaar | `solaar` |
| Spelunky | `steam_icon_239350` |
| The Binding of Isaac: Rebirth | `steam_icon_250900` |
| The Elder Scrolls IV: Oblivion Remastered | `steam_icon_2623190` |
| VLC | `vlc` |
| Warframe | `steam_icon_230410` |
| Winetricks | `winetricks` |

## If an icon stays unchanged

Check the app’s `Icon=` line in its `.desktop` file under `~/.local/share/applications/` or `/usr/share/applications/`. Different packages and web app shortcuts can use different names. For a named icon, copy the matching installed template to the exact, case-sensitive name followed by `.svg.tpl` in `~/.config/omarchy/icons/papercraft/`. For example, if Plex uses `Icon=plex-web`, copy `plex.svg.tpl` to `plex-web.svg.tpl`. An absolute icon path bypasses named icon lookup.

After changing templates, run `omarchy theme set-icons` to redraw the active set. To undo an override, move its template out of the installed folder, restore any numbered backup to its original filename, and redraw again.
