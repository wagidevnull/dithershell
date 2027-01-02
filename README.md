<h1>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/logo-dark.svg">
    <img src="docs/logo-light.svg" alt="dithershell" width="432">
  </picture>
</h1>

retro inspired hyprland config

![dithershell, sand theme](docs/workspace.png)

<p>
  <img src="docs/dither-fades.gif" alt="windows dithering in and out" width="49%">
  <img src="docs/switcher-peek.gif" alt="Alt+Tab with a dithered peek at each window" width="49%">
</p>

![the wallpaper picker, recolouring to the theme](docs/wallpaper-picker.gif)

## Install

Arch or an Arch-based distro, with a Hyprland new enough for Lua config.

```sh
git clone https://github.com/wagidevnull/dithershell ~/dithershell
cd ~/dithershell
./install.sh
paru -S --needed $(grep -v '^#' packages-aur.txt)   # optional
```

`install.sh` installs anything missing from `packages.txt` first (it asks, then runs
`sudo pacman -Syu`).

`install.sh` symlinks the configs into `~/.config` and the scripts into
`~/.local/bin`. It also offers to install [palettize](https://github.com/wagidevnull/palettize), which
recolors your wallpaper to match the theme, and if you use SDDM, a matching login
screen (`dithershell-sddm install`, or the switch in settings > lock screen). Log in to Hyprland afterwards, or run
`hyprctl reload` if you're already in it. 

## Getting around

The first login shows a short tour. `/tour` in the launcher, or settings > about,
shows it again.

- Top-right corner: quick settings. Bottom-right corner: system menu. Middle of the
  top edge: dashboard (now playing, app volumes, calendar, system stats, weather).
  Synced lyrics under the song can be switched on in settings > dashboard; they come
  from lrclib.net, which gets the song's title and artist.
- Super+Tab shows every workspace. Click a window to go to it, drag it onto
  another workspace to move it there, middle-click to close it.
- The bar's bell (or Super+N) lists the notifications you've had, newest first, with a
  count when there are new ones. Click one to go to its app, x to take it off the list,
  "quiet" for do not disturb. The box shows how many package updates are waiting;
  click it to update in a terminal.
- Network speed can go on the bar (settings > bar). With more than one keyboard
  layout set up, the bar shows the current one; click it to switch.
- Window frames come in five styles (settings > theme): framed (the default), a DOS-style
  double line, a hard drop shadow like old Macs, a thin line or a bold one.
- Game mode (`/game`, or settings > toggles) drops the animations, window frames and
  gaps, allows tearing for games, and pauses snow and the visualizer. A controller icon
  shows on the bar while it's on; click it to turn it off.
- A small popup above the bar shows volume and brightness as they change, and also caps
  lock, a new keyboard layout (with more than one set up) and a new audio output.
- A mic or screen-share icon shows on the bar while an app uses them (the visualizer
  doesn't count).
- Super+V opens the clipboard history: type to search, Enter copies, Delete removes
  one. Images show as small dithered previews (or plain ones: settings > effects).
- A themed password prompt for apps that need admin rights (settings > session, off
  at first). polkit's own helper checks the password; polkit-gnome's prompt takes over
  if it's off or can't start.
- Sounds (settings > effects, off at first): quiet 8-bit blips for volume, new
  notifications, locking and plugging in. `share/sounds/make.py` makes them.
  Noisy apps can be muted there too: their notifications still show, without the blip.
- On a laptop, the battery saver (settings > effects) turns snow, the visualizer and
  the dither fades off below 20% and switches to power saver, then puts it all back
  when you plug in. Warnings come at 10%, 5% and 2% whether it's on or not, and show
  through do not disturb.
- Snow (settings > effects) falls over the desktop and piles up on your windows, in
  the theme's colour or white. It's [hyprsnow](https://github.com/spinualexandru/hyprsnow),
  which `install.sh` offers to build (or `cargo install hyprsnow --root ~/.local`).
- Click the bar's Wi-Fi or Bluetooth box for a small menu: turn it on or off, and
  pick a network (with the password, if it needs one) or a paired device.
  Right-click opens that page in settings.
- The lock screen shows the battery, the weather and how many notifications came in
  while it was locked, under the password field.
- Desktop widgets: a clock (digital or analog), a calendar, sticky notes, weather,
  system, now playing, lyrics, a visualizer and any terminal program (fastfetch, lavat, cmatrix), as many of each
  as you like. `/widgets` (or settings > widgets) opens the editor to add,
  move, resize and set up each one. Outside the editor they stay put and clicks go
  through them. A visualizer can run the full width of the screen, bars up or down.
  Set a widget's "lock screen" option in the editor to show it on the lock screen too,
  in the same place.
  Sticky notes are the exception: they sit behind your windows, but you can click
  one to type, drag its striped top to move it and its folded corner to resize it.
  Super+Shift+N brings a note in front of everything to jot something down (and
  makes one if there's none). Each note is a plain text file in
  `~/.config/dithershell/notes`.
- The about page in settings checks GitHub for a newer dithershell and can pull it.
- `dithershell-settings`, `/settings` in the launcher, or the button left of the
  workspaces opens the settings
  window: theme, wallpaper, bar, night light, Wi-Fi, Bluetooth, audio, displays,
  lock screen and the rest.
- `/theme` and `/wallpaper` in the launcher to open those pickers, `/keys` for
  the keybind list, `/overview` for the workspaces. `=` starts a sum: `=12*7`.
- `/timer 25` starts a 25-minute timer on the bar (`/timer` alone: a pomodoro,
  `/timer stop` ends it). Click it to pause, right-click to stop. A strip of dither
  shades next to the time fills up as it goes.
- Workspaces can have names after their numbers ("1 web"): settings > bar.
- Hold Alt in the Alt+Tab switcher and it shows a dithered picture of the picked
  window, even one on another workspace (settings > effects turns it off).
- Also in the launcher: `/clip`, `/emoji`, `/pick` (colour), `/shot`, `/ocr` and `/qr`
  (copy the text or QR code in a box on screen; a link is never opened), `/record`
  (`/record sound` with audio), `/replay`, `/lock`, `/session` and `/tour`.
- Instant replay (settings > effects, off at first) keeps the last 30 s to 5 min of the
  screen in memory; Ctrl+Alt+S saves it to `~/Videos/Replays`. REPLAY on the bar
  while it runs. The battery saver stops it until you plug in.

| Key | Does |
| --- | --- |
| Super | launcher |
| Super+T / W / E / C | terminal / browser / files / editor |
| Super+Q | close window (or the open menu) |
| Super+L | lock |
| Super+Tab | workspace overview |
| Alt+Tab | window switcher (hold Alt, tap Tab, let go) |
| Super+V / Super+Period | clipboard / emoji |
| Super+N | notifications (the list of ones you've had) |
| Super+Shift+N | sticky note, in front of everything (again or Esc sends it back) |
| Print, Super+Shift+S | screenshot; region or window with the screen frozen (click a window or drag a box; click the notification to draw on it) |
| Ctrl+Alt+R / Ctrl+Alt+S | start or stop a recording / save the instant replay |
| Ctrl+Alt+Delete | session menu (log out, restart and shut down say if an update, a download or a recording is still going) |
| Super+Shift+E | log out (asks first) |
| Super+/ | all keybinds |

The rest of the bindings, and the default apps, are in `config/hypr/variables.lua`.

Screenshots go to `~/Pictures/Screenshots`. Turn on "dithered screenshots" (settings,
effects) and each one also gets a copy dithered in the theme's colours, which is the one
copied. It needs palettize.

## Themes

![16 of the themes](docs/themes.png)

Plenty of themes to choose from. Two-colour themes (sand, ink, phosphor, ...) 
or full-colour ones (everforest, gruvbox, nord, ...)
Pick one in the settings window, or set
`local theme = "..."` in `config/dithershell/theme.lua` and reload

In the settings window, hovering a theme shows your desktop around the window in its
colours, before you pick it. It's a recoloured screenshot, so photos and app icons
look rougher than they will for real. With palettize on, the wallpaper uses its real
recoloured copy; a theme you haven't used yet gets a rough two-colour one first, and
the real one is made while you hover.

The theme also reaches kitty, foot, GTK and Qt apps, xclock, and Firefox if
textfox is installed.
Firefox (textfox) and Dolphin only read the colours when they start, so after a theme
change a notification offers to restart them; your windows, tabs and folders come back.

To switch between a light and a dark theme at sunrise and sunset, turn on
"light and dark by time" on the settings window's theme page.

`/wallpaper` (or `dithershell-wallpaper`) opens the wallpaper picker: a strip of
cards along the bottom of the screen, with the one you're on shown behind it, in the
theme's colours if palettize is on. Arrow keys or the wheel move, Enter sets it, and
typing searches. It can also add images (Ctrl+O, or drop them on it), move one to the
trash (Delete), change the folder (Ctrl+F) and include subfolders (Ctrl+S).
Shift+Enter sets it for the workspace you're on only; the others keep the main one.
Settings > wallpaper lists those and clears them.
`dithershell-wallpaper --lock` picks the lock screen's in the same way.

The "wallpaper" theme takes its two colours from the wallpaper and changes with it.

The wallpaper page in settings can also change the wallpaper on a timer (slideshow),
going through the folder (`~/Pictures/Wallpapers` unless you pick another) in a
shuffled order.

## Saved setups

Keep the look you have under a name and switch back to it later: theme, bar,
wallpaper, widgets, snow and the other effects. Settings > about, `/setup NAME` in the
launcher, or:

```sh
dithershell-setup save winter
dithershell-setup load winter     # what you had is saved as "previous"
dithershell-setup list
```

Notes, location, monitors and toggles aren't part of a setup. If you updated from an
older dithershell, run `./install.sh` again to get the `dithershell-setup` command.

## Hooks

Your own scripts can run when something happens. Put an executable file named after the
event in `~/.config/dithershell/hooks/`, or several in `hooks/EVENT.d/`. They run in the
background with 30 seconds at most, and their output goes to `~/.cache/dithershell/hooks.log`.

| Event | Gets |
|---|---|
| `theme` | the theme's name |
| `wallpaper` | the picked image |
| `lock`, `unlock` | nothing |
| `battery-low` | the percent (10, 5, 2) |
| `charging`, `discharging` | the percent |
| `gamemode` | `on` or `off` |
| `startup` | nothing |

For example, `~/.config/dithershell/hooks/unlock` (made executable) for a reminder
after you come back:

```sh
#!/bin/sh
notify-send "Welcome back" "$(date +%H:%M)"
```

## Where things are

- `config/hypr/hyprland/user.lua`: your own binds and overrides (copy
  `user.example.lua` to start; git ignores it)
- `~/.config/hypr/monitors.lua`: monitor layout, per machine
- `~/.config/kitty/local.conf`: kitty overrides, per machine
- `~/.config/dithershell/`: what the settings window saves (idle times too:
  dim, lock, screen off and sleep are on its idle page)
- `~/.config/dithershell/location`: `LAT LON`, if you'd rather set it than have
  geoclue find it (light/dark switching and weather use it)

The dashboard's weather comes from [open-meteo.com](https://open-meteo.com),
which gets your location rounded to about 10 km. Switch it off on the settings
window's dashboard page.

`look.lua` is the hub. On every reload it reads the theme and writes the waybar,
rofi, foot, hyprlock and hypridle configs.

The dither fades come from Hyprland's own shaders, patched by
`dithershell-dither` at login so that partly see-through pixels become an 8x8
Bayer pattern. Hyprland doesn't let anything fade the lock screen, so a small
plugin in `plugin/` does that. It builds itself at login against your installed
Hyprland (needs `base-devel`) and rebuilds after Hyprland updates. If a build
fails, you get the stock lock screen. `dithershell-dither off` and
`dithershell-lockfade remove` turn them off.

The SDDM theme is in `share/sddm/dithershell`. SDDM can't read your home folder,
so `dithershell-sddm sync` copies the theme colours and lock screen wallpaper to
`/var/lib/dithershell/sddm` whenever they change. Click or scroll the session
name under the box (or press F1) to change session. After pulling an update, run
`dithershell-sddm install` again to copy the new theme files.

## Later

Bigger things planned, not started yet:

- niri support, alongside Hyprland
- Void Linux (xbps packages, runit services)
- NixOS (a flake or home-manager module)

## Credits

- bar design: [oxwm](https://github.com/tonybanters/oxwm)
- snow: [hyprsnow](https://github.com/spinualexandru/hyprsnow) by Alex Spinu

## Licence

MIT, see [LICENSE](LICENSE).
