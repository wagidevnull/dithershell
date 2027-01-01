-- dithershell theme. ~/.config/hypr/hyprland/look.lua (and anything else that wants
-- the colours) loads this file with dofile(); it returns { name, colors, mix, themes, apply }.
-- apply() rewrites the theme-coloured files of other apps (kitty, mako, xclock,
-- Firefox textfox, GTK/Qt) and only touches a file when its content changes.
-- Plain Lua, no compositor calls, so it works in any Lua host.

-- Theme: any name in the themes table below. Pick one here or in the settings window
-- (theme page); reload Hyprland (hyprctl reload) to apply.
local theme = "sand"

-- Blend two "#rrggbb" colours: t = 0 gives a, t = 1 gives b.
local function mix(a, b, t)
    local out = "#"
    for i = 2, 6, 2 do
        local x = tonumber(a:sub(i, i + 1), 16)
        local y = tonumber(b:sub(i, i + 1), 16)
        out = out .. string.format("%02x", math.floor(x + (y - x) * t + 0.5))
    end
    return out
end

-- Builds a theme from two colours. Every slot is the base, the accent,
-- or a blend of the two.
local function two_tone(base, accent)
    return {
        fg = accent,
        bg = base,
        bar_bg = base,                      -- add "b3" for ~70% opaque
        blue = accent,                      -- selected tag, RAM block
        lavender = accent,                  -- focused border
        grey = mix(base, accent, 0.2),      -- unfocused border
        dark = mix(base, accent, 0.25),     -- tags with windows
        cyan = accent,
        green = accent,
        red = mix(base, accent, 0.6),       -- urgent tag
        purple = accent,
        yellow = accent,
    }
end

-- full = a full palette: background, text, and an accent colour per slot.
-- ring = the slot whose colour the window frame's thin inner ring takes (the thick
-- outer ring is the text colour); the settings window can pick another per theme.
local function full(bg, fg, t)
    t.bg, t.fg, t.bar_bg = bg, fg, bg
    return t
end

local themes = {
    tokyonight = {
        fg = "#c0cbf5",
        bg = "#1a1b26",
        bar_bg = "#1a1b26", -- #rrggbbaa works too: "#1a1b26b3" is about 70% opaque
        blue = "#7aa2f7",
        lavender = "#929dcc",
        grey = "#4d4d4d",
        dark = "#414565",
        cyan = "#0db9d7",
        green = "#9ece6a",
        red = "#f7768e",
        purple = "#ad8ee6",
        yellow = "#e0af68",
        ring = "blue",
    },
    gruvbox = full("#282828", "#ebdbb2", {
        blue = "#83a598", lavender = "#d5c4a1", grey = "#504945", dark = "#3c3836",
        cyan = "#8ec07c", green = "#b8bb26", red = "#fb4934", purple = "#d3869b", yellow = "#fabd2f",
        ring = "yellow",
    }),
    nord = full("#2e3440", "#d8dee9", {
        blue = "#81a1c1", lavender = "#88c0d0", grey = "#4c566a", dark = "#3b4252",
        cyan = "#8fbcbb", green = "#a3be8c", red = "#bf616a", purple = "#b48ead", yellow = "#ebcb8b",
        ring = "cyan",
    }),
    catppuccin = full("#1e1e2e", "#cdd6f4", { -- mocha
        blue = "#89b4fa", lavender = "#b4befe", grey = "#45475a", dark = "#313244",
        cyan = "#89dceb", green = "#a6e3a1", red = "#f38ba8", purple = "#cba6f7", yellow = "#f9e2af",
        ring = "lavender",
    }),
    rosepine = full("#191724", "#e0def4", {
        blue = "#9ccfd8", lavender = "#c4a7e7", grey = "#403d52", dark = "#26233a",
        cyan = "#ebbcba", green = "#31748f", red = "#eb6f92", purple = "#c4a7e7", yellow = "#f6c177",
        ring = "purple",
    }),
    everforest = full("#2d353b", "#d3c6aa", {
        blue = "#7fbbb3", lavender = "#a7c080", grey = "#475258", dark = "#3d484d",
        cyan = "#83c092", green = "#a7c080", red = "#e67e80", purple = "#d699b6", yellow = "#dbbc7f",
        ring = "green",
    }),
    -- Light ones: "dark" is a shade darker than the background (busy tags, selection)
    ["gruvbox-light"] = full("#fbf1c7", "#3c3836", {
        blue = "#076678", lavender = "#7c6f64", grey = "#bdae93", dark = "#ebdbb2",
        cyan = "#427b58", green = "#79740e", red = "#9d0006", purple = "#8f3f71", yellow = "#b57614",
        ring = "yellow",
    }),
    ["catppuccin-latte"] = full("#eff1f5", "#4c4f69", {
        blue = "#1e66f5", lavender = "#7287fd", grey = "#acb0be", dark = "#ccd0da",
        cyan = "#179299", green = "#40a02b", red = "#d20f39", purple = "#8839ef", yellow = "#df8e1d",
        ring = "lavender",
    }),
    ["rosepine-dawn"] = full("#faf4ed", "#575279", {
        blue = "#56949f", lavender = "#907aa9", grey = "#cecacd", dark = "#dfdad9",
        cyan = "#d7827e", green = "#286983", red = "#b4637a", purple = "#907aa9", yellow = "#ea9d34",
        ring = "purple",
    }),
    ["everforest-light"] = full("#fdf6e3", "#5c6a72", {
        blue = "#3a94c5", lavender = "#8da101", grey = "#bdc3af", dark = "#e6e2cc",
        cyan = "#35a77c", green = "#8da101", red = "#f85552", purple = "#df69ba", yellow = "#dfa000",
        ring = "green",
    }),
    -- Two-colour themes: base (background) and accent (everything else).
    duo = two_tone("#1a1b26", "#c0cbf5"),       -- tokyonight's two main colours
    sand = two_tone("#1b2230", "#d8ceb3"),
    phosphor = two_tone("#0b140d", "#7fd88f"),  -- green CRT
    amber = two_tone("#140e05", "#ffb000"),     -- amber CRT
    blueprint = two_tone("#0f2a4a", "#cfe3ff"),
    rust = two_tone("#1e1412", "#d97b4f"),
    ink = two_tone("#121212", "#e8e4d8"),
    paper = two_tone("#e9e4d6", "#2b2b2b"),     -- light
    sepia = two_tone("#f1e7d0", "#5b4636"),     -- light
    latte = two_tone("#fff6ec", "#302110"),     -- light
    -- two colours from the wallpaper (scripts/wallpaper-theme works them out)
    wallpaper = (function()
        local f = io.open((os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config"))
            .. "/dithershell/wallpaper-theme", "r")
        local line = f and f:read("l") or ""
        if f then f:close() end
        local bg, fg = line:match("^(#%x%x%x%x%x%x) (#%x%x%x%x%x%x)")
        return two_tone(bg or "#1b2230", fg or "#d8ceb3")
    end)(),
    pocket = two_tone("#0f380f", "#9bbc0f"),
}

local colors = themes[theme] or themes.tokyonight

local names = {}
for k in pairs(themes) do names[#names + 1] = k end
table.sort(names)

-- themes = sorted theme names (used by the Hyprland settings menu)
-- palettes = every theme's colours, by name (the settings window draws previews)
local M = { name = theme, colors = colors, mix = mix, themes = names, palettes = themes }

function M.apply()
    -- Kitty follows the theme: write ~/.config/kitty/themes/dithershell.conf (kitty.conf
    -- includes it through themes/${XDG_CURRENT_DESKTOP}.conf) and tell running kittys to
    -- reload when it changes.
    -- ANSI colours 0-15 come from the theme too, so fastfetch, ls, prompts etc. match.
    do
        local path = os.getenv("HOME") .. "/.config/kitty/themes/dithershell.conf"
        os.execute("mkdir -p \"$HOME/.config/kitty/themes\"")
        local ansi = {
            mix(colors.bg, colors.fg, 0.25), colors.red, colors.green, colors.yellow or colors.fg,
            colors.blue, colors.purple, colors.cyan, mix(colors.bg, colors.fg, 0.8),
        }
        local lines = {}
        for i, c in ipairs(ansi) do
            lines[#lines + 1] = "color" .. (i - 1) .. " " .. c
        end
        lines[#lines + 1] = "color8 " .. mix(colors.bg, colors.fg, 0.45)
        for i = 2, 7 do
            lines[#lines + 1] = "color" .. (i + 7) .. " " .. ansi[i]
        end
        lines[#lines + 1] = "color15 " .. colors.fg
        local conf = table.concat({
            "# Written by ~/.config/dithershell/theme.lua (theme: " .. theme .. "). Edits are overwritten.",
            "background " .. colors.bg,
            "foreground " .. colors.fg,
            "background_opacity 1.0",
            "cursor " .. colors.blue,
            "cursor_text_color " .. colors.bg,
            "selection_background " .. colors.dark,
            "selection_foreground " .. colors.fg,
            "url_color " .. colors.cyan,
            "active_border_color " .. colors.lavender,
            "inactive_border_color " .. colors.grey,
            "tab_bar_background " .. colors.bg,
            "active_tab_background " .. colors.blue,
            "active_tab_foreground " .. colors.bg,
            "inactive_tab_background " .. colors.dark,
            "inactive_tab_foreground " .. colors.fg,
            table.concat(lines, "\n"),
            "",
        }, "\n")
        local f = io.open(path, "r")
        local old = f and f:read("a")
        if f then f:close() end
        if old ~= conf then
            f = io.open(path, "w")
            if f then
                f:write(conf)
                f:close()
                -- Recolour running kittys through their remote-control socket (kitty.conf:
                -- listen_on unix:@kitty-{kitty_pid}), which keeps each window's font size.
                -- A kitty without the socket (started before it was set up) gets SIGUSR1,
                -- a full config reload, which resets font sizes.
                os.execute("for p in $(pgrep -u $(id -u) -x kitty); do kitty @ --to unix:@kitty-$p set-colors --all --configured '"
                    .. path .. "' >/dev/null 2>&1 || kill -USR1 $p; done &")
            end
        end
    end

    -- mako (notifications) follows the theme: write ~/.config/mako/config and
    -- tell a running mako to reload it. mako is started from autostart below.
    do
        local dir = os.getenv("HOME") .. "/.config/mako"
        local path = dir .. "/config"
        os.execute("mkdir -p '" .. dir .. "'")
        -- apps whose notifications come in quietly: one name per line in
        -- ~/.config/dithershell/sound-mute (settings > effects > muted apps)
        local muted = {}
        local mf = io.open(os.getenv("HOME") .. "/.config/dithershell/sound-mute", "r")
        if mf then
            for raw in mf:lines() do
                local name = raw:match("^%s*(.-)%s*$")
                if name ~= "" and not name:find('["\\%c]') then
                    muted[#muted + 1] = '[app-name="' .. name .. '"]\non-notify=none\n'
                end
            end
            mf:close()
        end
        local conf = table.concat({
            "# Written by ~/.config/dithershell/theme.lua (theme: " .. theme .. "). Edits are overwritten.",
            "font=Terminus 12",
            "background-color=" .. colors.bg,
            "text-color=" .. colors.fg,
            "border-color=" .. colors.lavender,
            "progress-color=over " .. colors.dark,
            "border-size=3",
            "border-radius=0",
            "padding=10",
            "margin=20",
            "width=360",
            "max-icon-size=64",
            "anchor=top-right",
            "default-timeout=5000",
            "max-history=50",           -- the bar's bell lists missed ones (scripts/notifications)
            -- a blip as one comes in, when sounds are on (scripts/sound, settings > effects)
            "on-notify=exec " .. os.getenv("HOME") .. "/.config/hypr/scripts/sound notify",
            "",
            "[urgency=critical]",
            "border-color=" .. colors.red,
            "default-timeout=0",
            "",
            -- dithershell's own feedback (caffeine, night light...) stays quiet
            '[app-name="dithershell"]', "on-notify=none", "",
            '[app-name="Caffeine"]', "on-notify=none", "",
            '[app-name="Night light"]', "on-notify=none", "",
            '[app-name="Do not disturb"]', "on-notify=none", "",
            '[app-name="Notifications"]', "on-notify=none", "",
            '[app-name="Battery"]', "on-notify=none", "",   -- scripts/battery plays its own
            table.concat(muted, "\n"),
            "# makoctl mode -t do-not-disturb (settings menu): hide popups",
            "[mode=do-not-disturb]",
            "invisible=1",
            "on-notify=none",
            "",
            "# low battery warnings (scripts/battery) show through do not disturb",
            '[mode=do-not-disturb app-name="Battery"]',
            "invisible=0",
            "",
        }, "\n")
        local f = io.open(path, "r")
        local old = f and f:read("a")
        if f then f:close() end
        if old ~= conf then
            os.execute("mkdir -p '" .. dir .. "'")
            f = io.open(path, "w")
            if f then
                f:write(conf)
                f:close()
                os.execute("makoctl reload >/dev/null 2>&1 &")
            end
        end
    end

    -- xclock follows the theme: there is no xrdb, so Xt apps read ~/.Xdefaults
    -- directly each time they start. Open xclocks are restarted in place
    -- (~/.config/hypr/scripts/restart-xclock) when it changes.
    do
        local path = os.getenv("HOME") .. "/.Xdefaults"
        local conf = table.concat({
            "! Written by ~/.config/dithershell/theme.lua (theme: " .. theme .. "). Edits are overwritten.",
            "XClock*render: true",
            "XClock*background: " .. colors.bg,
            "XClock*foreground: " .. colors.fg,
            "XClock*borderColor: " .. colors.bg,
            "XClock*hands: " .. colors.fg,
            "XClock*highlight: " .. colors.fg,
            "XClock*hourColor: " .. colors.fg,
            "XClock*minuteColor: " .. colors.fg,
            "XClock*secondColor: " .. colors.red,
            "XClock*majorColor: " .. colors.fg,
            "XClock*minorColor: " .. colors.grey,
            "",
        }, "\n")
        local f = io.open(path, "r")
        local old = f and f:read("a")
        if f then f:close() end
        if old ~= conf then
            f = io.open(path, "w")
            if f then
                f:write(conf)
                f:close()
                os.execute("setsid -f " .. os.getenv("HOME") .. "/.config/hypr/scripts/restart-xclock >/dev/null 2>&1")
            end
        end
    end

    -- Firefox (textfox userChrome) follows the theme: write chrome/config.css in the
    -- default-release profile. Firefox reads it at startup, so restart Firefox to apply.
    -- Needs textfox (github.com/adriankarlen/textfox) copied into the profile; skipped if
    -- there is no such profile.
    do
        -- first *.default-release profile (the folder name differs per machine)
        local ls = io.popen("ls -d \"$HOME\"/.config/mozilla/firefox/*.default-release \"$HOME\"/.mozilla/firefox/*.default-release 2>/dev/null")
        local profile = ls and ls:read("*l") or "/nonexistent"
        if ls then ls:close() end
        local path = profile .. "/chrome/config.css"
        local field = mix(colors.bg, colors.fg, 0.08)
        local hover = mix(colors.bg, colors.fg, 0.15)
        local conf = table.concat({
            "/* Written by ~/.config/dithershell/theme.lua (theme: " .. theme .. "). Edits are overwritten. */",
            ":root {",
            '  --tf-font-family: "Terminus", monospace;',
            "  --tf-font-size: 16px;",
            "  --tf-accent: " .. colors.lavender .. ";",
            "  --tf-bg: " .. colors.bg .. ";",
            "  --tf-border: " .. colors.grey .. ";",
            "  --tf-display-horizontal-tabs: block;",
            "  --lwt-accent-color: " .. colors.bg .. " !important;",
            "  --lwt-text-color: " .. colors.fg .. " !important;",
            "  --toolbar-bgcolor: " .. colors.bg .. " !important;",
            "  --toolbar-color: " .. colors.fg .. " !important;",
            "  --toolbarbutton-icon-fill: " .. colors.fg .. " !important;",
            "  --toolbar-field-background-color: " .. field .. " !important;",
            "  --toolbar-field-focus-background-color: " .. field .. " !important;",
            "  --toolbar-field-color: " .. colors.fg .. " !important;",
            "  --toolbar-field-focus-color: " .. colors.fg .. " !important;",
            "  --tab-selected-bgcolor: " .. colors.dark .. " !important;",
            "  --tab-selected-textcolor: " .. colors.fg .. " !important;",
            "  --tab-hover-background-color: " .. hover .. " !important;",
            "  --arrowpanel-background: " .. colors.bg .. " !important;",
            "  --arrowpanel-color: " .. colors.fg .. " !important;",
            "  --arrowpanel-border-color: " .. colors.grey .. " !important;",
            "  --panel-border-color: " .. colors.grey .. " !important;",
            "  --sidebar-background-color: " .. colors.bg .. " !important;",
            "  --sidebar-text-color: " .. colors.fg .. " !important;",
            "  --urlbarView-highlight-background: " .. colors.dark .. " !important;",
            "  --urlbarView-highlight-color: " .. colors.fg .. " !important;",
            "  --newtab-background-color: " .. colors.bg .. " !important;",
            "  --newtab-background-color-secondary: " .. field .. " !important;",
            "  --newtab-text-primary-color: " .. colors.fg .. " !important;",
            "  --window-border-radius: 0px !important;",
            "}",
            "/* The tabs box's title sits 16px above it: room for it below the window's top edge. */",
            "#TabsToolbar { margin-top: 14px !important; }",
            "/* Firefox rounds its CSD window corners with the GTK titlebar radius; keep them square. */",
            ":root[customtitlebar] body, :root[customtitlebar] dialog::backdrop {",
            "  border-radius: 0 !important;",
            "}",
            "",
        }, "\n")
        local f = io.open(path, "r")
        local old = f and f:read("a")
        if f then f:close() end
        if old ~= conf then
            f = io.open(path, "w")
            if f then
                f:write(conf)
                f:close()
            end
        end
    end

    -- Light or dark: icon theme and GTK's dark preference follow the background, so
    -- tray and app icons stay visible on light themes. Only switches between the light
    -- and dark versions of breeze or Papirus; any other icon theme is left alone.
    do
        local r, g, b = tonumber(colors.bg:sub(2, 3), 16), tonumber(colors.bg:sub(4, 5), 16), tonumber(colors.bg:sub(6, 7), 16)
        local light = 0.2126 * r + 0.7152 * g + 0.0722 * b > 128
        local pairs_ = { -- icon theme -> { light, dark }
            ["breeze"] = { "breeze", "breeze-dark" }, ["breeze-dark"] = { "breeze", "breeze-dark" },
            ["Papirus"] = { "Papirus-Light", "Papirus-Dark" }, ["Papirus-Light"] = { "Papirus-Light", "Papirus-Dark" },
            ["Papirus-Dark"] = { "Papirus-Light", "Papirus-Dark" },
        }
        for _, v in ipairs({ "3.0", "4.0" }) do
            local path = os.getenv("HOME") .. "/.config/gtk-" .. v .. "/settings.ini"
            local f = io.open(path, "r")
            if f then
                local old = f:read("a")
                f:close()
                local new = old:gsub("gtk%-icon%-theme%-name=([^\n]*)", function(cur)
                    local p = pairs_[cur]
                    return "gtk-icon-theme-name=" .. (p and p[light and 1 or 2] or cur)
                end):gsub("gtk%-application%-prefer%-dark%-theme=[^\n]*",
                    "gtk-application-prefer-dark-theme=" .. (light and "false" or "true"))
                if new ~= old then
                    f = io.open(path, "w")
                    if f then f:write(new) f:close() end
                end
            end
        end
        local gs = io.popen("gsettings get org.gnome.desktop.interface icon-theme 2>/dev/null")
        local cur = gs and gs:read("l") or ""
        if gs then gs:close() end
        cur = cur:gsub("'", "")
        local p = pairs_[cur]
        os.execute(string.format(
            "{ %sgsettings set org.gnome.desktop.interface color-scheme %s; } >/dev/null 2>&1 &",
            p and ("gsettings set org.gnome.desktop.interface icon-theme '" .. p[light and 1 or 2] .. "'; ") or "",
            light and "prefer-light" or "prefer-dark"))
    end

    -- Qt (Dolphin...), GTK and KDE apps follow the theme too. Runs on every load, so
    -- another desktop that repointed these files gets switched back.
    -- See ~/.local/bin/dithershell-apptheme.
    os.execute(string.format(
        "%s/.local/bin/dithershell-apptheme '%s' '%s' '%s' '%s' '%s' '%s' '%s' '%s' '%s' >/dev/null 2>&1 &",
        os.getenv("HOME"), colors.bg, colors.fg, colors.blue, colors.dark, colors.grey,
        colors.red, colors.green, colors.cyan, colors.purple))
end

return M
