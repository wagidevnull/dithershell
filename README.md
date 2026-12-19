# dithershell

A Hyprland desktop built from plain tools: framed window borders, square
corners, a flat bar (waybar, on any edge), rofi menus, mako notifications and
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

It also offers to fetch [palettize](https://github.com/wagidevnull/palettize),
which recolours wallpapers to the theme (settings > wallpaper). Everything else
works without it.

The first login shows the wallpaper in `share/wallpapers/`; pick your own in
settings > wallpaper (images from `~/Pictures/Wallpapers`).

## Using it

- **Theme**: pick `tokyonight`, `duo` or `sand` from the settings menu, or set
  `local theme = ...` in `config/dithershell/theme.lua` and `hyprctl reload`.
  The theme colours Hyprland, waybar, rofi, mako, hyprlock, kitty, foot,
  xclock, GTK/Qt/KDE apps and Firefox (if textfox is installed in the profile).
- **Top-right corner**: quick settings (caffeine, do not disturb, theme,
  wallpaper, dithershell). "dithershell" opens the settings window
  (`dithershell-settings`, also in the app launcher): everything from both
  corners' menus (caffeine, do not disturb, theme, desktop wallpaper,
  wi-fi, bluetooth, audio, displays with drag-to-arrange, session actions;
  HyprMod opens in its own window) plus dither fades and lock screen dither
  on/off (remembered across logins), the lock screen wallpaper, the bar and the
  Qt theme. `dithershell-settings <page>` opens a page directly.
- **Corner menus close** once the pointer moves away from them.
- **Bar position**: top, bottom, left or right (settings window > bar). On the
  left or right the bar is narrow: no window title, RAM or kernel, and the clock
  shows the time over the date. The same page has a 12-hour clock switch (bar
  and lock screen).
- **Charger plugged in**: the battery tooltip pops up on its own for a few
  seconds with the charging animation.
- **Theme previews**: the settings window draws a small desktop in each theme.
- **Window rings**: full-colour themes give the thin inner ring an accent colour
  (everforest green, gruvbox yellow...); pick another per theme on the settings
  window's theme page ("inner ring").
- **Bottom-right corner**: system menu (Wi-Fi, Bluetooth, displays, audio,
  Hyprland settings, session). Session dims the screen and asks before every
  action. Ctrl+Alt+Delete opens it too.
- **Launcher commands**: in the app launcher (Super), type `/theme`, `/wallpaper`
  or `/settings` and press Enter to open the theme picker, the wallpaper picker or
  the settings window.
- **Wallpaper**: `dithershell-wallpaper` (Super+Shift+W) picks from
  `~/Pictures/Wallpapers` and links it to `~/.config/dithershell/wallpaper`.
  The lock screen has its own, `~/.config/dithershell/lock-wallpaper`
  (dithershell settings > lock screen, or `dithershell-wallpaper --lock`);
  "match desktop wallpaper" makes it follow the desktop one, which is the default.
  **palettize** (settings > wallpaper, or `dithershell-wallpaper palettize on [MODE]`)
  recolours the wallpaper to the theme with [palettize](https://github.com/wagidevnull/palettize),
  and again after every theme change. Full-colour themes recolour in two colours
  too: the background and one theme colour, picked from the "colour" menu next
  to the style (text, blue, green and so on). The picked image stays untouched
  (`wallpaper-source`); recoloured copies are cached in `~/.cache/dithershell/wallpapers`.
- **Screenshots**: Print (screen), Super+Shift+S (region), saved to
  `~/Pictures/Screenshots` and copied.
- **Dither fades**: windows, rofi menus and popups build in and dissolve out
  through an 8x8 Bayer pattern instead of fading smoothly, and after unlocking
  the windows build back in. Bar tooltips only dissolve out (Hyprland doesn't
  fade layer popups in). `dithershell-dither off` turns it off until the next
  login; `dithershell-dither on` turns it back on.
- **Lock screen dither**: the lock screen itself builds in and dissolves out,
  through a small Hyprland plugin (`plugin/`). `dithershell-lockfade load` runs
  at login and builds it first when needed (about 30 s, needs gcc, make and
  pkg-config); a plugin only works with the exact Hyprland it was built for, so
  after a Hyprland update it rebuilds on the next login. `dithershell-lockfade
  remove` goes back to the stock lock screen.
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
  hypridle, the hot corners and `dithershell-dither on` at login.
- Dither fades: `dithershell-dither` copies Hyprland's surface, border, shadow
  and inner-glow shaders from the installed headers (`/usr/include/hyprland`),
  patches them so any alpha below 1 (a fade) becomes Bayer coverage, compile-tests
  them with glslangValidator, writes them to `~/.cache/dithershell/shaders` and
  loads them with `hyprctl reloadshaders`. It rebuilds them at every login, so
  Hyprland updates are picked up; if a shader changed too much to patch, that
  one stays stock. `dithershell-lock` is hypridle's `lock_cmd`: it sets every
  window's opacity to 0 while hyprlock runs and puts it back after, which the
  patched shaders draw as the build-in. If windows are ever left invisible,
  `dithershell-lock restore` brings them back.
- `config/hypr/scripts/`: `hotcorners`, `settings-menu` (quick settings), `system-menu`,
  `session-menu`, `caffeine`, `dnd`, `battery` (bar block with an animated
  ASCII tooltip), `battery-popup` (that tooltip on its own when the charger is
  plugged in), `restart-bar` (one waybar restart at a time) and `record` (screen
  recording toggle).
- `bin/`: `dithershell-apptheme`, `dithershell-dither`, `dithershell-lock`,
  `dithershell-lockfade`, `dithershell-screenshot`, `dithershell-settings` (GTK 4
  window, styled from the theme), `dithershell-wallpaper`.
- `plugin/`: the lock-screen fade. Hyprland always draws the lock screen at full
  strength, so the plugin hooks the function that draws it (a copy of
  Hyprland's, plus a fade from the lock screen's first frame) and, after unlock,
  draws the lock screen's last image fading out. The patched shaders turn both
  fades into the dither. The build goes to `~/.local/share/dithershell/`; while
  it exists, `look.lua` turns hyprlock's own fade off.
- `config/fish`: config.fish and the greeting: a slant ASCII banner of the running
  distro (by `ID` in `/etc/os-release`) centred over the fastfetch box in
  `config/fastfetch`, coloured with ANSI blue/magenta/cyan so it follows the terminal theme.
  Banners are plain files in `config/fish/banners/`; unknown distros get one from
  figlet at login if it is installed, else a plain `-- Name --` line. To add a distro,
  put `<ID> <Text>` in `config/fish/banners/distros` and run `tools/make-banners`
  (needs figlet).
- `hyprland/user.lua`: personal binds and overrides. `hyprland-gui.lua` is written by HyprMod.

## Licence

MIT, see [LICENSE](LICENSE).
