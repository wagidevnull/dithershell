# dithershell

A Hyprland desktop built from plain tools: framed window borders, square
corners, a flat bottom bar (waybar), rofi menus, mako notifications and
hyprlock, all coloured from one theme file. Hot corners open a settings menu
(top right) and a system menu (bottom right).

## Needs

- Arch Linux or an Arch-based distro (CachyOS, EndeavourOS, ...) with a current
  Hyprland: the config uses Hyprland's Lua format.
- Packages: `sudo pacman -S --needed $(grep -v '^#' packages.txt)`
  (AUR extras, optional: `paru -S --needed $(grep -v '^#' packages-aur.txt)`)

## Install

```sh
git clone https://github.com/wagidevnull/dithershell ~/dithershell
~/dithershell/install.sh
```

`install.sh` symlinks the configs and scripts into `~/.config` and `~/.local/bin`.
Files already there are moved to `<name>.pre-dots`. Run it again any time.
Then log in to Hyprland (or `hyprctl reload` if it is already running).

## Using it

- **Theme**: pick `tokyonight`, `duo` or `sand` from the settings menu, or set
  `local theme = ...` in `config/dithershell/theme.lua` and `hyprctl reload`.
  The theme colours Hyprland, waybar, rofi, mako, hyprlock, kitty, foot,
  xclock, GTK/Qt/KDE apps and Firefox (if textfox is installed in the profile).
- **Top-right corner**: settings menu (caffeine, do not disturb, bar, theme,
  wallpaper, Qt theme).
- **Bottom-right corner**: system menu (Wi-Fi, Bluetooth, displays, audio,
  Hyprland settings, session). Session dims the screen and asks before every
  action. Ctrl+Alt+Delete opens it too.
- **Wallpaper**: `dithershell-wallpaper` (Super+Shift+W) picks from
  `~/Pictures/Wallpapers` and links it to `~/.config/dithershell/wallpaper`.
- **Screenshots**: Print (screen), Super+Shift+S (region), saved to
  `~/Pictures/Screenshots` and copied.
- **Apps**: terminal, browser, editor and file manager are set in
  `config/hypr/variables.lua`, along with the key bindings.

## Per-machine settings (not in git)

- `~/.config/hypr/monitors.lua`: monitor layout, written by nwg-displays
  (system menu > displays).
- `~/.config/kitty/local.conf`: kitty overrides, e.g. another `font_family`.

## How it fits together

- `config/hypr/hyprland.lua` loads `hyprland/*.lua`, then `hyprland/look.lua` last.
- `look.lua` reads `~/.config/dithershell/theme.lua`, calls its `apply()`
  (kitty, mako, xclock, Firefox, GTK/Qt via `dithershell-apptheme`), sets the
  window frame (sharp shadow + border + inner glow), gaps and colours, writes
  `~/.config/waybar/*`, `~/.config/rofi/config.rasi`, `~/.config/foot/dithershell.ini`,
  `hyprlock.conf` and `hypridle.conf`, and starts swaybg, waybar, mako,
  hypridle and the hot corners at login.
- `config/hypr/scripts/`: `hotcorners`, `settings-menu`, `system-menu`,
  `session-menu`, `caffeine`, `dnd`, `battery` (bar block with an animated
  ASCII tooltip) and `record` (screen recording toggle).
- `bin/`: `dithershell-apptheme`, `dithershell-screenshot`, `dithershell-wallpaper`.
- `config/fish`: config.fish and the greeting: a slant ASCII banner of the running
  distro (by `ID` in `/etc/os-release`) centred over the fastfetch box in
  `config/fastfetch`, coloured with ANSI blue/magenta/cyan so it follows the terminal theme.
  Banners are plain files in `config/fish/banners/`; unknown distros get one from
  figlet at login if it is installed, else a plain `-- Name --` line. To add a distro,
  put `<ID> <Text>` in `config/fish/banners/distros` and run `tools/make-banners`
  (needs figlet).
- `hyprland/user.lua`: personal binds and overrides. `hyprland-gui.lua` is written by HyprMod.
