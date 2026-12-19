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
for f in "$here"/bin/*; do link "bin/$(basename "$f")" "$HOME/.local/bin/$(basename "$f")"; done
for f in "$here"/share/applications/*.desktop; do link "share/applications/$(basename "$f")" "$HOME/.local/share/applications/$(basename "$f")"; done
