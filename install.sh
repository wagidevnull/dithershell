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

# palettize (wallpaper recolouring, settings > wallpaper): a separate script, not an
# Arch package. Fetch it if it isn't installed; dithershell works without it.
if ! command -v palettize >/dev/null 2>&1; then
    printf 'palettize (wallpaper recolouring) is not installed. Fetch it from github.com/wagidevnull/palettize? [y/N] '
    read -r ans || ans=   # no terminal: skip
    case "$ans" in
        y|Y|yes)
            { if [ -d "$HOME/palettize/.git" ]; then git -C "$HOME/palettize" pull --ff-only
              else git clone https://github.com/wagidevnull/palettize "$HOME/palettize"; fi &&
              "$HOME/palettize/install.sh"; } || echo "palettize: download or install failed, skipped" ;;
        *) echo "skipped: palettize (the wallpaper page's palettize switch stays off)" ;;
    esac
fi
