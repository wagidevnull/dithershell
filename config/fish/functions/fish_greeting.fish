function fish_greeting
    # Distro banner (slant ASCII) centred over the fastfetch box.
    # Banners: config/fish/banners/<ID>.txt in the dithershell repo, picked by ID in /etc/os-release
    # (this file is a symlink into the repo, so the folder is found next to it).
    # No banner for this ID: figlet at runtime if installed, else a plain line.
    set -l banners (path dirname (path resolve (functions --details fish_greeting)))/../banners

    set -l id
    set -l name Linux
    if test -r /etc/os-release
        set id (string replace -rf '^ID="?([^"]*)"?$' '$1' </etc/os-release)
        set name (string replace -rf '^NAME="?([^"]*)"?$' '$1' </etc/os-release)
        set name (string replace -r ' (GNU/)?Linux$' '' -- $name)
    end

    set -l banner
    if test -n "$id" -a -r $banners/$id.txt
        set banner (string collect <$banners/$id.txt | string split \n)
    else if command -q figlet
        set banner (figlet -f slant -k -w 1000 -- $name | string trim -r)
        while test (count $banner) -gt 0 -a -z "$banner[-1]"
            set -e banner[-1]
        end
    end

    set -l info
    command -q fastfetch && set info (fastfetch --pipe false --key-padding-left 5)

    # centre on the info box; banner wider than the terminal -> plain line
    set -l box 0
    for line in $info
        set -l n (string length --visible -- $line)
        test $n -gt $box && set box $n
    end
    set -l wide 0
    for line in $banner
        set -l n (string length -- $line)
        test $n -gt $wide && set wide $n
    end
    if test $wide -eq 0 -o $wide -gt $COLUMNS
        set banner "-- $name --"
        set wide (string length -- $banner)
    end
    set -l pad (math "max(0, floor(($box - $wide) / 2))")
    if test $box -eq 0
        set pad 5
    end

    echo -ne '\x1b[34m'  # ANSI blue = theme primary
    for line in $banner
        string pad -w (math $pad + (string length -- $line)) -- $line
    end
    set_color normal
    printf '%s\n' $info
end
