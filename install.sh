#!/bin/sh
# Symlink these dotfiles into $HOME. Existing files are moved to <name>.pre-dots.
# Run again any time; links that are already right are left alone.
set -eu
here=$(cd "$(dirname "$0")" && pwd)

link() { # link <repo path> <target>
    src="$here/$1"; dst="$2"
    mkdir -p "$(dirname "$dst")"
    [ "$(readlink "$dst" 2>/dev/null)" = "$src" ] && return
    if [ -e "$dst" ] || [ -L "$dst" ]; then mv "$dst" "$dst.pre-dots"; echo "backup: $dst.pre-dots"; fi
    ln -s "$src" "$dst"; echo "link:   $dst"
}

# packages first: without them the new session starts with no bar, wallpaper or
# notifications. -Syu, not -S: stale package lists make every download fail.
missing=$(pacman -T $(grep -v '^#' "$here/packages.txt") 2>/dev/null || true)
# virtual packages that pacman would stop to ask about on a new system: a JACK and a
# general font provider. Only when nothing provides them yet, so a system with jack2
# (CachyOS) isn't asked to swap it.
pacman -T jack >/dev/null 2>&1 || missing="$missing pipewire-jack"
pacman -T ttf-font >/dev/null 2>&1 || missing="$missing noto-fonts"
missing=$(echo $missing)
if [ -n "$missing" ]; then
    echo "missing packages:" $missing
    printf 'Install them now with sudo pacman -Syu? [Y/n] '
    read -r ans || ans=n
    case "$ans" in
        n|N|no) echo "skipped: packages (see packages.txt; dithershell won't start properly without them)" ;;
        *) sudo pacman -Syu --needed $missing || {
               echo "package install failed, nothing linked. Fix it and run install.sh again."; exit 1; } ;;
    esac
fi

link config/hypr          "$HOME/.config/hypr"
link config/foot/foot.ini "$HOME/.config/foot/foot.ini"
link config/fish/config.fish "$HOME/.config/fish/config.fish"
link config/fish/functions/fish_greeting.fish "$HOME/.config/fish/functions/fish_greeting.fish"
link config/fastfetch/config.jsonc "$HOME/.config/fastfetch/config.jsonc"
link config/starship.toml "$HOME/.config/starship.toml"
link config/dithershell/theme.lua  "$HOME/.config/dithershell/theme.lua"
link config/kitty/kitty.conf       "$HOME/.config/kitty/kitty.conf"
link config/fontconfig/fonts.conf  "$HOME/.config/fontconfig/fonts.conf"
for f in "$here"/bin/dithershell-*; do link "bin/$(basename "$f")" "$HOME/.local/bin/$(basename "$f")"; done
for f in "$here"/share/applications/*.desktop; do link "share/applications/$(basename "$f")" "$HOME/.local/share/applications/$(basename "$f")"; done

# tray apps the bar replaces (custom/wifi, custom/bluetooth, custom/updates): keep them from
# starting at login. blueman's applet stays (it answers pairing requests); only its tray icon goes.
for app in nm-applet arch-update-tray; do
    [ -e "/etc/xdg/autostart/$app.desktop" ] && [ ! -e "$HOME/.config/autostart/$app.desktop" ] || continue
    mkdir -p "$HOME/.config/autostart"
    printf '[Desktop Entry]\nType=Application\nName=%s\nHidden=true\n' "$app" > "$HOME/.config/autostart/$app.desktop"
    echo "hidden: $app (the bar shows this now)"
done
if command -v blueman-applet >/dev/null 2>&1; then
    gsettings set org.blueman.general plugin-list "['!StatusNotifierItem']" 2>/dev/null || true
fi

# Bluetooth: bluez is installed but its service isn't switched on by default. Only asks
# when there's an adapter (/sys/class/bluetooth) and the service is off.
if [ -n "$(ls /sys/class/bluetooth 2>/dev/null)" ] && systemctl cat bluetooth.service >/dev/null 2>&1 &&
    ! systemctl is-enabled -q bluetooth.service 2>/dev/null; then
    printf 'Bluetooth is off. Switch it on now and at every boot? (asks for your password) [Y/n] '
    read -r ans || ans=n   # no terminal: skip
    case "$ans" in
        ''|y|Y|yes) sudo systemctl enable --now bluetooth.service || echo "bluetooth: couldn't switch it on, skipped" ;;
        *) echo "skipped: bluetooth (sudo systemctl enable --now bluetooth)" ;;
    esac
fi

# palettize (wallpaper recolouring, settings > wallpaper): a separate script, not an
# Arch package. Fetch it if it isn't installed; dithershell works without it.
if ! command -v palettize >/dev/null 2>&1 && [ ! -x "$HOME/.local/bin/palettize" ]; then   # (not on PATH before a new login)
    printf 'palettize (wallpaper recolouring) is not installed. Fetch it from github.com/wagidevnull/palettize? [Y/n] '
    read -r ans || ans=n   # no terminal: skip
    case "$ans" in
        ''|y|Y|yes)   # Enter: yes
            { if [ -d "$HOME/palettize/.git" ]; then git -C "$HOME/palettize" pull --ff-only
              else git clone https://github.com/wagidevnull/palettize "$HOME/palettize"; fi &&
              "$HOME/palettize/install.sh"; } || echo "palettize: download or install failed, skipped" ;;
        *) echo "skipped: palettize (the wallpaper page's palettize switch stays off)" ;;
    esac
fi

# snow (settings > effects): hyprsnow, a Rust program, not an Arch package (the AUR one is
# an old version). Built from crates.io into ~/.local/bin if wanted; needs Rust (cargo).
if [ "$("$here/config/hypr/scripts/snow" installed)" = no ]; then
    printf 'Snow over the desktop needs hyprsnow (github.com/spinualexandru/hyprsnow). Build it now? Takes a few minutes [y/N] '
    read -r ans || ans=
    case "$ans" in
        y|Y|yes)
            if ! command -v cargo >/dev/null 2>&1; then
                echo "hyprsnow is built with Rust, which isn't installed: installing it (asks for your password)"
                sudo pacman -S --needed rust || echo "rust: install failed"
            fi
            if command -v cargo >/dev/null 2>&1; then
                cargo install hyprsnow --locked --root "$HOME/.local" ||
                    echo "hyprsnow: build failed, skipped (try again: cargo install hyprsnow --root ~/.local)"
            else
                echo "skipped: hyprsnow (no Rust)"
            fi ;;
        *) echo "skipped: hyprsnow (settings > effects > snow stays off)" ;;
    esac
fi

# login screen: SDDM with the dithershell theme. Installs SDDM and replaces another login
# screen (greetd, gdm...) from the next boot if needed. Needs root, so it asks first.
if [ "$("$here/bin/dithershell-sddm" status)" = off ]; then
    # another desktop shell's own login screen (noctalia's on CachyOS, DankMaterialShell's...):
    # switching shells should switch that too, so yes is the default then
    other=
    dm=$(systemctl show -p Id --value display-manager.service 2>/dev/null || true)
    if [ "$dm" = greetd.service ]; then
        case "$(grep -v '^[[:space:]]*#' /etc/greetd/config.toml 2>/dev/null)" in
            *noctalia*) other=noctalia ;;
            *dms*|*dankmaterial*) other=DankMaterialShell ;;
            *caelestia*) other=Caelestia ;;
            *quickshell*|*qs\ *) other="a Quickshell shell" ;;
        esac
    fi
    if [ -n "$other" ]; then
        printf "You're using %s's login screen. Switch to dithershell's? Installs SDDM, from the next boot (asks for your password) [Y/n] " "$other"
    elif command -v sddm >/dev/null 2>&1; then
        printf 'Use the dithershell login screen for SDDM? (asks for your password) [y/N] '
    else
        printf 'Use the dithershell login screen? Installs SDDM, from the next boot (asks for your password) [y/N] '
    fi
    read -r ans || ans=n   # no terminal: skip
    [ -z "$ans" ] && [ -n "$other" ] && ans=y
    case "$ans" in
        y|Y|yes) "$here/bin/dithershell-sddm" install || echo "sddm theme: install failed, skipped" ;;
        *) echo "skipped: login screen (dithershell-sddm install, or settings > lock screen)" ;;
    esac
fi
