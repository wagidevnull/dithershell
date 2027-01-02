-- dithershell look for Hyprland: framed borders, square corners, flat bottom bar.
-- Colours come from ~/.config/dithershell/theme.lua; change the theme there
-- (or from the settings menu), then reload Hyprland (hyprctl reload).
-- Required last from hyprland.lua so it wins over HyprMod's hyprland-gui.lua.

local home = os.getenv("HOME")
local T = dofile(home .. "/.config/dithershell/theme.lua")
local c, mix = T.colors, T.mix

-- kitty, mako, xclock, Firefox textfox, GTK/Qt (see theme.lua)
T.apply()

-- kitty.conf includes themes/${XDG_CURRENT_DESKTOP}.conf: point Hyprland's at the theme
os.execute("ln -sfn dithershell.conf '" .. home .. "/.config/kitty/themes/Hyprland.conf'")

local function rgb(hex) return "rgb(" .. hex:sub(2) .. ")" end

-- Write a file only when its content changes; returns true if it did.
local function write(path, content)
    local f = io.open(path, "r")
    local old = f and f:read("a")
    if f then f:close() end
    if old == content then return false end
    os.execute("mkdir -p \"$(dirname '" .. path .. "')\"")
    f = io.open(path, "w")
    if not f then return false end
    f:write(content)
    f:close()
    return true
end

local header = "Written by ~/.config/hypr/hyprland/look.lua (theme: " .. T.name .. "). Edits are overwritten."

-- your hooks (scripts/hook theme NAME): only when the theme really changed, since this runs
-- on every reload. The first run just notes the theme.
do
    local state = (os.getenv("XDG_STATE_HOME") or (home .. "/.local/state")) .. "/dithershell/last-theme"
    local f = io.open(state, "r")
    local last = f and f:read("l")
    if f then f:close() end
    if last ~= T.name and T.name:match("^[%w._-]+$") then
        os.execute("mkdir -p '" .. state:match("(.*)/") .. "'")
        f = io.open(state, "w")
        if f then
            f:write(T.name, "\n")
            f:close()
        end
        if last then
            os.execute("setsid -f " .. home .. "/.config/hypr/scripts/hook theme " .. T.name .. " >/dev/null 2>&1")
        end
    end
end

----------------------------------------------------------------------------
-- Windows
-- Each window gets a framed look, outside in: 6 px fg, 3 px bg, 2 px fg,
-- 3 px bg. Hyprland has a single border, so the rings are stacked from:
--   sharp shadow (6 px fg)  ->  border (3 px bg)  ->  inner glow (2 px fg)
-- and the content's own padding gives the last dark band.
-- Same colours focused or not. Full-colour themes give the inner ring an accent:
-- the theme's ring slot, or the one picked for this theme in the settings window
-- (~/.config/dithershell/ring-colours, lines "THEME SLOT").
----------------------------------------------------------------------------
local ring_outer, ring_gap = 6, 3
local ring_inner = c.fg
do
    local slot = c.ring
    local f = io.open(home .. "/.config/dithershell/ring-colours", "r")
    if f then
        for line in f:lines() do
            local name, s = line:match("^(%S+)%s+(%S+)")
            if name == T.name then slot = s end
        end
        f:close()
    end
    if slot and type(c[slot]) == "string" and c[slot]:match("^#%x%x%x%x%x%x$") then ring_inner = c[slot] end
end
-- Frame style (settings > theme, ~/.config/dithershell/window-frame):
--   framed    the rings above (the default)
--   double    two thin rings with a gap, like a DOS double-line box
--   (a thick inner ring can't be done: Hyprland's inner glow fades, only the outer
--   shadow is sharp)
--   shadow    a thin ring with a hard drop shadow down and right, like old Macs
--   line      just a thin ring
--   bold      one thick ring
local frame_style = "framed"
do
    local f = io.open(home .. "/.config/dithershell/window-frame", "r")
    if f then
        local v = (f:read("l") or ""):match("^%s*(%S+)")
        f:close()
        if v == "double" or v == "shadow" or v == "line" or v == "bold" then frame_style = v end
    end
end
-- border: the ring Hyprland draws; outer: what sits outside it (the shadow); inner: the glow
local border_size, border_col = ring_gap, c.bg
local shadow_on, shadow_range, shadow_offset = true, ring_outer, "0 0"
local glow_on, glow_range = true, 3
if frame_style == "double" then
    shadow_range = 2
elseif frame_style == "shadow" then
    border_size, border_col = 2, ring_inner
    shadow_range, shadow_offset, glow_on = 1, "6 6", false
    ring_outer = 7   -- room for the shadow, so it doesn't reach the next window
elseif frame_style == "line" or frame_style == "bold" then
    border_size, border_col = frame_style == "bold" and 6 or 2, ring_inner
    shadow_on, glow_on = false, false
    ring_outer = 0
end
if frame_style == "double" then ring_outer = 2 end
local frame = ring_outer + border_size -- what sits outside the window box

hl.config({
    general = {
        border_size = border_size,
        -- Hyprland's gaps are measured to the border; the shadow ring is extra.
        -- Visible space: 20 px to the screen edge, 20 px between frames.
        gaps_out = 20 + ring_outer,
        gaps_in = (20 + 2 * ring_outer) / 2,
        gaps_workspaces = 20,
        col = {
            active_border = rgb(border_col),
            inactive_border = rgb(border_col),
        },
    },
    decoration = {
        rounding = 0,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        dim_inactive = false,
        blur = { enabled = false },
        shadow = {
            enabled = shadow_on,
            sharp = true,
            range = shadow_range,
            render_power = 1,
            offset = shadow_offset,
            scale = 1.0,
            color = rgb(c.fg),
            color_inactive = rgb(c.fg),
        },
        glow = {
            enabled = glow_on,
            range = glow_range,
            render_power = 1,
            color = rgb(ring_inner),
            color_inactive = rgb(ring_inner),
        },
    },
    group = {
        col = {
            border_active = rgb(border_col),
            border_inactive = rgb(border_col),
            border_locked_active = rgb(border_col),
            border_locked_inactive = rgb(border_col),
        },
        groupbar = {
            font_family = "Terminus",
            font_size = 14,
            gradients = false,
            text_color = rgb(c.bg),
            col = {
                active = rgb(c.blue),
                inactive = rgb(c.dark),
                locked_active = rgb(c.blue),
                locked_inactive = rgb(c.dark),
            },
        },
    },
    misc = {
        background_color = rgb(c.bg),
    },
})

-- one window on a workspace: same outer gap as everywhere else
hl.workspace_rule({ workspace = "w[tv1]s[false]", gaps_out = 20 + ring_outer })
hl.workspace_rule({ workspace = "f[1]s[false]", gaps_out = 20 + ring_outer })

----------------------------------------------------------------------------
-- Bar: waybar, flat along one edge (tags 1-9, layout, title, status blocks).
-- The edge is in ~/.config/dithershell/bar-position: top, bottom (default), left
-- or right (settings window > bar). On the left or right the bar is narrow:
-- no RAM or kernel, the window title runs sideways, and the clock and battery are shortened.
----------------------------------------------------------------------------
local bar_pos = "bottom"
do
    local f = io.open(home .. "/.config/dithershell/bar-position", "r")
    local v = f and f:read("l")
    if f then f:close() end
    if v == "top" or v == "left" or v == "right" then bar_pos = v end
end
local bar_side = bar_pos == "left" or bar_pos == "right"
-- 12-hour clock (bar and lock screen) when ~/.config/dithershell/clock-12h exists
-- (settings window > bar)
local clock12 = io.open(home .. "/.config/dithershell/clock-12h", "r")
if clock12 then clock12:close() end
local clock_fmt
if bar_side then
    clock_fmt = clock12 and "{:%I\\n%M\\n%p\\n\\n%d\\n%b}" or "{:%H\\n%M\\n\\n%d\\n%b}"
else
    clock_fmt = clock12 and "{:%a %b %d  %I:%M %p}" or "{:%a %b %d  %H:%M}"
end
-- workspaces always on the bar (settings window > bar): ~/.config/dithershell/bar-workspaces,
-- 1-10, default 9. Busy workspaces past that still show.
local function read_first(path)
    local f = io.open(path, "r")
    if not f then return nil end
    local v = f:read("l")
    f:close()
    return v
end
local bar_ws = tonumber(read_first(home .. "/.config/dithershell/bar-workspaces") or "")
if not bar_ws or bar_ws < 1 or bar_ws > 10 then bar_ws = 9 end
bar_ws = math.floor(bar_ws)
-- the same workspaces 1..N on every screen's bar ("*": N would number a second screen's
-- set N+1..2N, which clashes with the 11-20, 21-30 workspace groups)
local ws_names = {}
for i = 1, bar_ws do ws_names[#ws_names + 1] = '"' .. i .. '": []' end
local ws_persistent = table.concat(ws_names, ", ")
-- names after the numbers (settings window > bar): ~/.config/dithershell/workspace-names,
-- "web, code, chat" labels 1, 2 and 3; an empty one is skipped. Shown through format-icons.
local ws_icons = {}
do
    local i = 0
    for raw in ((read_first(home .. "/.config/dithershell/workspace-names") or "") .. ","):gmatch("([^,]*),") do
        i = i + 1
        local name = raw:gsub("^%s+", ""):gsub("%s+$", ""):gsub('[\\"]', "")
        if name ~= "" and i <= 10 then
            ws_icons[#ws_icons + 1] = '"' .. i .. '": "' .. (bar_side and "\\n" or " ") .. name .. '"'
        end
    end
end
ws_icons[#ws_icons + 1] = '"default": ""'
local ws_format_icons = table.concat(ws_icons, ", ")

-- start button left of the workspaces (opens the settings window): ~/.config/dithershell/bar-start
-- = d (the d of the logo, default), distro (this distro's logo) or off. Drawn in the
-- theme's text colour by scripts/start-icon, which skips the work if nothing changed.
local bar_start = read_first(home .. "/.config/dithershell/bar-start")
if bar_start ~= "distro" and bar_start ~= "off" then bar_start = "d" end
local start_png = home .. "/.cache/dithershell/start.png"
if bar_start ~= "off" then
    os.execute(home .. "/.config/hypr/scripts/start-icon " .. bar_start .. " '" .. c.fg .. "' 22 '" ..
        start_png .. "' >/dev/null 2>&1")
end
local start_module = bar_start ~= "off" and '"image#start", ' or ""

-- window title: ~/.config/dithershell/bar-title = left (default, after the workspaces) or
-- center (the middle of the bar). On side bars it runs sideways: GTK turns text
-- anticlockwise, so 90 reads bottom to top on the left bar, 270 top to bottom on the right.
local title_center = read_first(home .. "/.config/dithershell/bar-title") == "center"
-- network speed on the bar when ~/.config/dithershell/bar-netspeed exists (settings window > bar)
local bar_net = io.open(home .. "/.config/dithershell/bar-netspeed", "r")
if bar_net then bar_net:close() end
local net_mod = bar_net and '"custom/netspeed", ' or ""
-- kernel version on the bar when ~/.config/dithershell/bar-kernel exists (off by default, for room)
local bar_kernel = io.open(home .. "/.config/dithershell/bar-kernel", "r")
if bar_kernel then bar_kernel:close() end
local kernel_mod = bar_kernel and '"custom/kernel", ' or ""
local title_rotate = ({ left = 90, right = 270 })[bar_pos] or 0

local bar_config_changed = write(home .. "/.config/waybar/config.jsonc", [[
// ]] .. header .. [[

{
    "layer": "top",
    "position": "]] .. bar_pos .. [[",
    ]] .. (bar_side and '"width": 44,' or '"height": 30,') .. [[

    "spacing": 0,
    "modules-left": ]] .. '[' .. start_module .. '"hyprland/workspaces", "custom/layout"' ..
                                (title_center and "" or ', "hyprland/window"') .. ']' .. [[,
    "modules-center": ]] .. (title_center and '["hyprland/window"]' or '[]') .. [[,
    "image#start": {
        "path": "]] .. start_png .. [[",
        "size": 22,
        "signal": 10,
        "tooltip": false,
        "on-click": "]] .. home .. [[/.local/bin/dithershell-settings"
    },
    "modules-right": ]] .. (bar_side and '["custom/record", "privacy", "custom/timer", "custom/notifications", "custom/game", "custom/caffeine", "custom/dnd", "custom/nightlight", "custom/power", "custom/updates", "custom/kblayout", ' .. net_mod .. '"custom/wifi", "custom/bluetooth", "tray", "custom/btbattery", "custom/battery", "clock"]'
                                      or '["custom/record", "privacy", "custom/timer", "custom/notifications", "custom/game", "custom/caffeine", "custom/dnd", "custom/nightlight", "custom/power", "custom/updates", "custom/kblayout", ' .. net_mod .. '"custom/wifi", "custom/bluetooth", "tray", "custom/btbattery", "memory", "custom/battery", ' .. kernel_mod .. '"clock"]') .. [[,
    "hyprland/workspaces": {
        "format": "{name}{icon}",
        "format-icons": { ]] .. ws_format_icons .. [[ },
        "persistent-workspaces": { ]] .. ws_persistent .. [[ },
        "all-outputs": true,
        "on-scroll-up": "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e-1\" })'",
        "on-scroll-down": "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e+1\" })'"
    },
    "custom/layout": {
        "align": 0.5,
        "exec": "hyprctl getoption general:layout | sed -n 's/^str: //p' | sed 's/^scrolling$/[S]/; s/^dwindle$/[T]/; s/^master$/[M]/; s/^monocle$/[F]/'",
        "interval": 10
    },
    "hyprland/window": {
        "format": "{title}",
        "rotate": ]] .. title_rotate .. [[,
        "max-length": ]] .. (bar_side and 40 or 90) .. [[,
        "separate-outputs": true
    },
    "custom/game": {
        "exec": "]] .. home .. [[/.config/hypr/scripts/gamemode waybar",
        "return-type": "json",
        "align": 0.5,
        "signal": 9,
        "interval": "once",
        "on-click": "]] .. home .. [[/.config/hypr/scripts/gamemode off"
    },
    "custom/caffeine": {
        "exec": "]] .. home .. [[/.config/hypr/scripts/caffeine waybar",
        "return-type": "json",
        "align": 0.5,
        "signal": 9,
        "interval": 30,
        "on-click": "]] .. home .. [[/.config/hypr/scripts/caffeine toggle"
    },
    "privacy": {
        "icon-size": 14,
        "icon-spacing": 4,
        "transition-duration": 0,
        "modules": [
            { "type": "screenshare", "tooltip": true, "tooltip-icon-size": 16 },
            { "type": "audio-in", "tooltip": true, "tooltip-icon-size": 16 }
        ],
        "ignore-monitor": true,
        "ignore": [ { "type": "audio-in", "name": "cava" } ]
    },
    "custom/record": {
        "exec": "]] .. home .. [[/.config/hypr/scripts/record waybar",
        "return-type": "json",
        "align": 0.5,
        "signal": 9,
        "interval": 1,
        "on-click": "]] .. home .. [[/.config/hypr/scripts/record click"
    },
    "custom/notifications": {
        "exec": "]] .. home .. [[/.config/hypr/scripts/notifications waybar",
        "return-type": "json",
        "align": 0.5,
        "signal": 9,
        "interval": 5,
        "on-click": "]] .. home .. [[/.config/hypr/scripts/bar-popup notifications"
    },
    "custom/netspeed": {
        "exec": "]] .. home .. [[/.config/hypr/scripts/netspeed",
        "return-type": "json",
        "align": 0.5,
        "justify": "center"
    },
    "custom/kblayout": {
        "exec": "]] .. home .. [[/.config/hypr/scripts/kblayout",
        "return-type": "json",
        "align": 0.5,
        "justify": "center",
        "on-click": "]] .. home .. [[/.config/hypr/scripts/kblayout next"
    },
    "custom/wifi": {
        "exec": "]] .. home .. [[/.config/hypr/scripts/wifi waybar",
        "return-type": "json",
        "align": 0.5,
        "signal": 9,
        "interval": 10,
        "on-click": "]] .. home .. [[/.config/hypr/scripts/bar-popup wifi",
        "on-click-right": "]] .. home .. [[/.local/bin/dithershell-settings wifi"
    },
    "custom/bluetooth": {
        "exec": "]] .. home .. [[/.config/hypr/scripts/bluetooth waybar",
        "return-type": "json",
        "align": 0.5,
        "signal": 9,
        "interval": 10,
        "on-click": "]] .. home .. [[/.config/hypr/scripts/bar-popup bluetooth",
        "on-click-right": "]] .. home .. [[/.local/bin/dithershell-settings bluetooth"
    },
    "custom/btbattery": {
        "exec": "]] .. home .. [[/.config/hypr/scripts/bt-battery waybar",
        "return-type": "json",
        "align": 0.5,
        "justify": "center",
        "signal": 9,
        "interval": 60
    },
    "custom/timer": {
        "exec": "]] .. home .. [[/.config/hypr/scripts/timer waybar",
        "return-type": "json",
        "align": 0.5,
        "signal": 9,
        "interval": 1,
        "on-click": "]] .. home .. [[/.config/hypr/scripts/timer pause",
        "on-click-right": "]] .. home .. [[/.config/hypr/scripts/timer stop"
    },
    "custom/updates": {
        "exec": "]] .. home .. [[/.config/hypr/scripts/updates waybar",
        "return-type": "json",
        "align": 0.5,
        "signal": 9,
        "interval": 600,
        "on-click": "]] .. home .. [[/.config/hypr/scripts/updates run",
        "on-click-right": "]] .. home .. [[/.config/hypr/scripts/updates check"
    },
    "custom/power": {
        "exec": "]] .. home .. [[/.config/hypr/scripts/powerprofile waybar",
        "return-type": "json",
        "align": 0.5,
        "signal": 9,
        "interval": 30,
        "on-click": "]] .. home .. [[/.config/hypr/scripts/powerprofile cycle",
        "on-click-right": "]] .. home .. [[/.config/hypr/scripts/powerprofile menu"
    },
    "custom/nightlight": {
        "exec": "]] .. home .. [[/.config/hypr/scripts/nightlight waybar",
        "return-type": "json",
        "align": 0.5,
        "signal": 9,
        "interval": 60,
        "on-click": "]] .. home .. [[/.config/hypr/scripts/nightlight toggle"
    },
    "custom/dnd": {
        "exec": "]] .. home .. [[/.config/hypr/scripts/dnd waybar",
        "return-type": "json",
        "align": 0.5,
        "signal": 9,
        "interval": 30,
        "on-click": "]] .. home .. [[/.config/hypr/scripts/dnd toggle"
    },
    "tray": {
        "icon-size": 16,
        "spacing": 8
    },
    "memory": {
        "format": "RAM {used:0.1f}/{total:0.1f}",
        "interval": 5,
        "tooltip": false
    },
    "custom/battery": {
        "align": 0.5,
        "exec": "]] .. home .. [[/.config/hypr/scripts/battery]] .. (bar_side and " --short" or "") .. [[",
        "return-type": "json",
        "restart-interval": 5
    },
    "custom/kernel": {
        "exec": "uname -r",
        "interval": "once",
        "tooltip": false
    },
    "clock": {
        "format": "]] .. clock_fmt .. [[",
        "justify": "center",
        "interval": 60,
        "tooltip-format": "<tt>{calendar}</tt>\n\n<small>click: ]] .. (clock12 and "24" or "12") .. [[-hour clock</small>",
        "calendar": {
            "format": {
                "months": "{}", "weekdays": "{}", "days": "{}",
                "today": "<span background=']] .. c.fg .. [[' color=']] .. c.bg .. [['><b>{}</b></span>"
            }
        },
        "on-click": "]] .. home .. [[/.config/hypr/scripts/clock-format toggle"
    }
}
]])

local style_changed = write(home .. "/.config/waybar/style.css", "/* " .. header .. " */\n" .. ([[
* {
    font-family: "Terminus", monospace;
    font-weight: bold;
    font-size: 14px;
    min-height: 0;
    border: none;
    border-radius: 0;
    box-shadow: none;
    text-shadow: none;
}
window#waybar { background: @bg@; color: @fg@; }
tooltip { background: @bg@; border: 2px solid @fg@; }
tooltip label { color: @fg@; }

#workspaces button {
    padding: 0 6px;
    margin: 0;
    color: @fg@;
    background: @bg@;
    transition: none;
}
#workspaces button:not(.empty) { background: @dark@; }
#workspaces button.active { background: @blue@; color: @bg@; }
#workspaces button.urgent { background: @red@; color: @bg@; }
/* shown on another screen right now */
#workspaces button.visible:not(.active) { box-shadow: inset 0 -2px @blue@; }
#workspaces button:hover { background: @dark@; color: @fg@; box-shadow: none; }
#workspaces button.active:hover { background: @blue@; color: @bg@; }

#image.start { padding: 0 8px; margin-right: 2px; }
#image.start:hover { background: @dark@; }

#custom-layout { padding: 0 10px 0 8px; }
#window { padding: 0 6px; }
window#waybar.empty #window { padding: 0; }

#custom-nightlight.off { opacity: 0.4; }
#custom-notifications { color: @yellow@; margin: 0 4px; padding: 0 4px; }
#custom-updates { color: @green@; margin: 0 4px; padding: 0 4px; }
#custom-timer { margin: 0 4px; padding: 0 6px; border-bottom: 2px solid @fg@; }
#custom-timer.paused { opacity: 0.5; }
#custom-btbattery { margin: 0 4px; padding: 0 4px; }
#custom-netspeed, #custom-kblayout { margin: 0 4px; padding: 0 4px; }
#custom-netspeed.idle { opacity: 0.6; }
#custom-btbattery.low { background: @red@; color: @bg@; }
#custom-record { background: @red@; color: @bg@; margin: 0 6px; padding: 0 6px; }
#custom-record.replay { background: @fg@; }
/* the mic or screen in use (waybar's privacy module): like the recording block */
#privacy { background: @red@; margin: 0 6px; padding: 0 6px; }
#privacy-item, #privacy-item.screenshare, #privacy-item.audio-in { color: @bg@; padding: 0 2px; }
#custom-wifi, #custom-bluetooth { padding: 0 4px; margin: 0 4px; font-family: "Terminess Nerd Font"; font-size: 18px; }
#custom-wifi.offline, #custom-bluetooth.off { opacity: 0.4; }
#custom-game, #custom-caffeine, #custom-dnd, #custom-nightlight, #custom-power { padding: 0 4px; margin: 0 4px; color: @yellow@;
    /* full-size Nerd Font icons (the Mono variant squeezes them into one cell), sized like the 16 px tray icons */
    font-family: "Terminess Nerd Font"; font-size: 18px; }
#tray { margin: 0 8px; }
#tray > .needs-attention { box-shadow: inset 0 -2px @red@; }
menu { background: @bg@; color: @fg@; border: 2px solid @fg@; }
menu menuitem { padding: 2px 8px; }
menu menuitem:hover { background: @fg@; color: @bg@; }

#memory, #custom-battery, #custom-kernel, #clock { padding: 0 2px; margin: 0 8px; }
#memory { color: @blue@; box-shadow: inset 0 -2px @blue@; }
#custom-battery { color: @green@; box-shadow: inset 0 -2px @green@; }
#custom-battery.critical { color: @red@; box-shadow: inset 0 -2px @red@; }
#custom-kernel { color: @purple@; }
#clock { color: @cyan@; box-shadow: inset 0 -2px @cyan@; margin-right: 12px; }
]] .. (bar_side and [[
/* left/right bar: blocks stacked, spaced vertically */
#workspaces button { padding: 3px 0; }
#custom-layout { padding: 6px 0; }
#window { padding: 8px 0; }
#image.start { padding: 8px 0 6px; margin: 0; }
/* custom blocks are only as wide as their text and sit at the left: make them as
   wide as the bar, and their "align": 0.5 centres the text */
#custom-layout, #custom-caffeine, #custom-dnd, #custom-nightlight, #custom-power, #custom-wifi, #custom-bluetooth, #custom-battery { min-width: 44px; padding-left: 0; padding-right: 0; }
/* the icon font's characters have extra room on the left: 5 px on the right evens it */
#custom-caffeine, #custom-dnd, #custom-nightlight, #custom-power, #custom-wifi, #custom-bluetooth { min-width: 39px; padding: 4px 5px 4px 0; margin: 2px 0; }
#custom-battery { font-size: 12px; }
#custom-record { min-width: 44px; padding: 4px 0; margin: 2px 0; font-size: 11px; }
#privacy { min-width: 44px; padding: 4px 0; margin: 2px 0; }
#custom-notifications, #custom-updates, #custom-timer, #custom-btbattery, #custom-netspeed, #custom-kblayout { min-width: 44px; padding: 4px 0; margin: 2px 0; font-size: 12px; }
#tray { margin: 8px 0; }
#custom-battery, #clock { padding: 2px 0; margin: 6px 0; }
#clock { margin-bottom: 10px; }
]] or "")):gsub("@(%w+)@", function(k) return c[k] or c.fg end)
    -- the coloured line under a block sits on the screen-edge side of the bar
    :gsub("inset 0 %-2px", ({ bottom = "inset 0 -2px", top = "inset 0 2px", left = "inset 2px 0", right = "inset -2px 0" })[bar_pos]))

-- running waybar re-reads style.css on SIGUSR2 (config changes need a restart)
if bar_config_changed then
    -- scripts/restart-bar: one restart at a time, and only one bar left running
    os.execute("pgrep -u $(id -u) -x waybar >/dev/null && setsid -f " .. home .. "/.config/hypr/scripts/restart-bar >/dev/null 2>&1")
elseif style_changed then
    os.execute("pkill -u $(id -u) -USR2 -x waybar >/dev/null 2>&1 &")
end
-- a running bar re-reads the start button image (a new theme colour) on signal 10
if not bar_config_changed and bar_start ~= "off" then
    os.execute("pkill -u $(id -u) -RTMIN+10 -x waybar >/dev/null 2>&1 &")
end

----------------------------------------------------------------------------
-- foot (terminal): same colours as kitty, read back from the kitty theme that
-- theme.lua just wrote. foot.ini includes this file last. New windows only.
----------------------------------------------------------------------------
do
    local f = io.open(home .. "/.config/kitty/themes/dithershell.conf", "r")
    local kc = {}
    if f then
        for line in f:lines() do
            local k, v = line:match("^(%S+)%s+#(%x%x%x%x%x%x)$")
            if k then kc[k] = v end
        end
        f:close()
    end
    local lines = {
        "# " .. header,
        "font=Terminess Nerd Font Mono:size=12",
        "[cursor]",
        "style=block",
        "[colors-dark]",
        "alpha=1.0",
        "background=" .. c.bg:sub(2),
        "foreground=" .. c.fg:sub(2),
        "cursor=" .. c.bg:sub(2) .. " " .. c.blue:sub(2),
        "selection-background=" .. c.dark:sub(2),
        "selection-foreground=" .. c.fg:sub(2),
    }
    for i = 0, 15 do
        local v = kc["color" .. i]
        if v then
            lines[#lines + 1] = (i < 8 and "regular" .. i or "bright" .. (i - 8)) .. "=" .. v
        end
    end
    write(home .. "/.config/foot/dithershell.ini", table.concat(lines, "\n") .. "\n")
end

----------------------------------------------------------------------------
-- Launcher / menus: rofi, square and framed
----------------------------------------------------------------------------
write(home .. "/.config/rofi/config.rasi", "/* " .. header .. " */\n" .. ([[
configuration {
    font: "Terminus Bold 12";
    show-icons: false;
    display-drun: "run";
    display-dmenu: "";
    drun-display-format: "{name}";
    /* one click runs an entry (rofi's default is one click to select, two to run) */
    me-select-entry: "";
    me-accept-entry: "MousePrimary";
}
* {
    bg: @bg@;
    fg: @fg@;
    dark: @dark@;
    background-color: transparent;
    text-color: @fg;
}
window {
    width: 560px;
    background-color: @bg;
    border: 6px;
    border-color: @fg;
    padding: 3px;
}
mainbox {
    border: 2px;
    border-color: @fg;
    padding: 12px;
    spacing: 10px;
}
inputbar { children: [prompt, entry]; spacing: 10px; }
prompt { text-color: @bg; background-color: @fg; padding: 0 6px; }
entry { placeholder: ""; cursor: text; text-color: @fg; } /* rofi's default theme colours the typed text otherwise */
listview { lines: 10; scrollbar: false; spacing: 0; fixed-height: false; }
element { padding: 2px 6px; }
element normal.normal, element alternate.normal, element normal.active, element alternate.active,
element normal.urgent, element alternate.urgent { background-color: @bg; text-color: @fg; }
element selected.normal, element selected.active, element selected.urgent { background-color: @fg; text-color: @bg; }
element-text, element-icon { background-color: transparent; text-color: inherit; }
element-icon { size: 1.2em; }
message { border: 2px 0 0 0; border-color: @fg; padding: 6px 0 0 0; }
textbox { text-color: @fg; background-color: transparent; }
]]):gsub("@(%w+)@", function(k) return c[k] or c.fg end))

----------------------------------------------------------------------------
-- Screenshot editor (satty, opened from the screenshot notification)
----------------------------------------------------------------------------
do
    -- the theme's own colours first (each once), then plain bright ones, since
    -- two-colour themes have no real red for marking things up
    local pal, seen = {}, {}
    for _, k in ipairs({ "fg", "red", "yellow", "green", "blue", "purple", "cyan", "bg" }) do
        local v = c[k] and c[k]:sub(1, 7):lower()
        if v and not seen[v] then seen[v] = true; pal[#pal + 1] = '"' .. v .. '"' end
    end
    -- marks start out red: the theme's red when it has one, else a bright one
    local red = 2
    if #pal < 4 then   -- a two-colour theme: its "red" is just a grey
        pal[#pal + 1] = '"#e03131"'
        red = #pal
    end
    write(home .. "/.config/satty/config.toml", "# " .. header .. "\n" .. [[
[general]
early-exit = true
initial-tool = "arrow"
copy-command = "wl-copy"
actions-on-enter = ["save-to-clipboard", "save-to-file", "exit"]
actions-on-escape = ["exit"]
no-window-decoration = true

[style]
color = ]] .. red .. [[

corner-radius = 0

[font]
family = "Terminess Nerd Font"

[color-palette]
palette = []] .. table.concat(pal, ", ") .. [[]
custom = ["#f08c00", "#ffd43b", "#2f9e44", "#1971c2", "#ffffff", "#000000"]
]])
end

----------------------------------------------------------------------------
-- Lock screen (hyprlock) and idle (hypridle)
----------------------------------------------------------------------------
local function rgba(hex, a) return "rgba(" .. hex:sub(2) .. (a or "ff") .. ")" end
-- lock screen dither (bin/dithershell-lockfade, a Hyprland plugin): built = in use
local lockfade = io.open((os.getenv("XDG_DATA_HOME") or home .. "/.local/share") .. "/dithershell/dithershell-lockfade.so") ~= nil
    and io.open(home .. "/.config/dithershell/off-lockfade") == nil

-- no wallpaper yet (fresh install): the one that ships with dithershell
os.execute('w="' .. home .. '/.config/dithershell/wallpaper"; [ -e "$w" ] || { mkdir -p "${w%/*}"; ' ..
    'ln -sfn "$(realpath -m "$(readlink -f "' .. home .. '/.config/hypr")/../../share/wallpapers/dithershell.png")" "$w"; }')

-- lock screen wallpaper: its own link (settings menu > lock screen wallpaper);
-- starts out matching the desktop (a relative link to the desktop's link)
os.execute('l="' .. home .. '/.config/dithershell/lock-wallpaper"; [ -e "$l" ] || [ -L "$l" ] || ln -s wallpaper "$l"')

-- Wallpaper recolouring (palettize, settings window > wallpaper): after a theme change the
-- wallpaper is recoloured to the new theme. Does nothing when recolouring is off or the
-- recoloured copy is already showing.
os.execute('[ -f "' .. home .. '/.config/dithershell/palettize" ] && setsid -f ' .. home ..
    '/.local/bin/dithershell-wallpaper apply >/dev/null 2>&1')

-- snow (scripts/snow, settings window > effects): starts it at login when it's on, and
-- after a theme change brings theme-coloured snow back in the new colour
os.execute('[ -f "' .. home .. '/.config/dithershell/snow" ] && setsid -f ' .. home ..
    '/.config/hypr/scripts/snow start >/dev/null 2>&1')

-- login screen (dithershell-sddm install): new theme colours and clock format for SDDM
os.execute('[ -w /var/lib/dithershell/sddm ] && setsid -f ' .. home ..
    '/.local/bin/dithershell-sddm sync >/dev/null 2>&1')
-- two layouts: dithershell-lock picks hyprlock-media.conf (a taller box, with what's
-- playing under the password field) when something is playing as the screen locks
-- a status line at the bottom of the box (scripts/lock-status: battery, weather, and
-- notifications that came in while locked); the box grows 34 px for it
local status_row = true
local function lock_conf(media)
    local at = media and { BOX = 260, INNER = 234, CLOCK = 65, DATE = 20, INPUT = -35, MEDIA_Y = -88 }
                      or { BOX = 220, INNER = 194, CLOCK = 45, DATE = 0, INPUT = -55 }
    if status_row then
        for _, k in ipairs({ "CLOCK", "DATE", "INPUT", "MEDIA_Y" }) do
            if at[k] then at[k] = at[k] + 17 end
        end
        at.BOX, at.INNER = at.BOX + 34, at.INNER + 34
        at.STATUS_Y = math.floor(-(at.INNER / 2) + 24)
    end
    at.BG, at.FG, at.RED = rgba(c.bg), rgba(c.fg), rgba(c.red)
    -- caps lock: the password box's frame changes colour. The first accent that isn't
    -- the text, background or wrong-password colour; two-colour themes have none, so a
    -- mix between the wrong-password red (60%) and the unfocused grey (20%).
    local caps = mix(c.bg, c.fg, 0.4)
    for _, k in ipairs({ "yellow", "purple", "cyan", "green", "blue" }) do
        local v = c[k]
        if v and v:lower() ~= c.fg:lower() and v:lower() ~= c.bg:lower() and v:lower() ~= c.red:lower() then
            caps = v
            break
        end
    end
    at.CAPS = rgba(caps)
    at.STATUS = status_row and ([[
# battery, weather, notifications while away
label {
    text = cmd[update:10000] ]] .. home .. [[/.config/hypr/scripts/lock-status
    color = ]] .. rgba(c.fg) .. [[

    font_family = Terminess Nerd Font
    font_size = 12
    position = 0, ]] .. at.STATUS_Y .. [[

    halign = center
    valign = center
}]]) or ""
    at.MEDIA = media and ([[
# what's playing
label {
    text = cmd[update:2000] ]] .. home .. [[/.config/hypr/scripts/lock-media
    color = ]] .. rgba(c.fg) .. [[

    font_family = Terminess Nerd Font
    font_size = 12
    position = 0, ]] .. at.MEDIA_Y .. [[

    halign = center
    valign = center
}]]) or ""
    return "# " .. header .. "\n" .. ([[
general {
    hide_cursor = true
    grace = 0
}

auth {
    fingerprint {
        enabled = true
        ready_message = scan fingerprint
        present_message = scanning...
    }
}

background {
    path = ~/.config/dithershell/lock-wallpaper
    color = @BG@
}

# framed box in the middle, like a window
shape {
    size = 460, @BOX@
    color = @BG@
    rounding = 0
    border_size = 6
    border_color = @FG@
    position = 0, 0
    halign = center
    valign = center
}
shape {
    size = 434, @INNER@
    color = @BG@
    rounding = 0
    border_size = 2
    border_color = @FG@
    position = 0, 0
    halign = center
    valign = center
}

label {
    text = cmd[update:1000] date +']] .. (clock12 and "%-I:%M %p" or "%H:%M") .. [['
    color = @FG@
    font_family = Terminess Nerd Font Bold
    font_size = 48
    position = 0, @CLOCK@
    halign = center
    valign = center
}
label {
    text = cmd[update:60000] date +'%a %b %d'
    color = @FG@
    font_family = Terminess Nerd Font
    font_size = 14
    position = 0, @DATE@
    halign = center
    valign = center
}

input-field {
    size = 340, 36
    outline_thickness = 2
    rounding = 0
    outer_color = @FG@
    inner_color = @BG@
    font_color = @FG@
    check_color = @FG@
    fail_color = @RED@
    capslock_color = @CAPS@
    font_family = Terminess Nerd Font
    placeholder_text = password
    fail_text = $FAIL
    dots_rounding = 0
    dots_size = 0.25
    fade_on_empty = false
    position = 0, @INPUT@
    halign = center
    valign = center
}
@MEDIA@
@STATUS@
]]):gsub("@(%u+)@", at) .. (lockfade and [[

# the lockfade plugin fades the lock screen (as a dither); hyprlock's own fade would stack on it
animations {
    enabled = false
}
]] or "")
end
write(home .. "/.config/hypr/hyprlock.conf", lock_conf(false))
write(home .. "/.config/hypr/hyprlock-media.conf", lock_conf(true))

-- dithershell-lock runs hyprlock and builds the windows back in on unlock
-- idle steps, minutes (0 = never), from ~/.config/dithershell/idle ("DIM LOCK OFF SLEEP",
-- set in the settings window's idle page)
local idle = {}
for n in (read_first(home .. "/.config/dithershell/idle") or ""):gmatch("%d+") do idle[#idle + 1] = tonumber(n) end
local dim_m, lock_m, off_m, sleep_m = idle[1] or 0, idle[2] or 10, idle[3] or 0, idle[4] or 0
local function listener(minutes, comment, on_timeout, on_resume)
    if minutes <= 0 then return "" end
    return "\n# " .. comment .. "\nlistener {\n    timeout = " .. minutes * 60 ..
        "\n    on-timeout = " .. on_timeout ..
        (on_resume and ("\n    on-resume = " .. on_resume) or "") .. "\n}\n"
end
local scripts = home .. "/.config/hypr/scripts"
local idle_changed = write(home .. "/.config/hypr/hypridle.conf",
    "# Written by ~/.config/hypr/hyprland/look.lua. Edits are overwritten.\n" .. [[
general {
    lock_cmd = pidof hyprlock || ]] .. home .. [[/.local/bin/dithershell-lock
    before_sleep_cmd = loginctl lock-session
    after_sleep_cmd = pkill -USR2 -x hyprlock; hyprctl dispatch 'hl.dsp.dpms({ action = "on" })'; sleep 1; pkill -USR2 -x hyprlock
}
]] .. listener(dim_m, "dim the screen", scripts .. "/idle-dim", scripts .. "/idle-dim undo")
   .. listener(lock_m, "lock", "loginctl lock-session")
   .. listener(off_m, "screen off", [[hyprctl dispatch 'hl.dsp.dpms({ action = "off" })']],
                [[hyprctl dispatch 'hl.dsp.dpms({ action = "on" })']])
   .. listener(sleep_m, "sleep", "systemctl suspend"))
-- after_sleep_cmd: SIGUSR2 makes hyprlock refresh its labels at once, so the clock
-- shows the time on waking instead of catching up a second or two later.
-- hypridle reads its config once: restart it (through Hyprland, so it can be stopped
-- later; things started from here can't be) when it's running and the times changed
if idle_changed then
    os.execute("pgrep -u $(id -u) -x hypridle >/dev/null && { pkill -u $(id -u) -x hypridle; " ..
        "hyprctl dispatch 'hl.dsp.exec_cmd(\"hypridle\")' >/dev/null; } &")
end

----------------------------------------------------------------------------
-- Session programs
----------------------------------------------------------------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("swaybg -m fill -i " .. home .. "/.config/dithershell/wallpaper")
    hl.exec_cmd("waybar")
    hl.exec_cmd("mako")
    hl.exec_cmd("hypridle")
    hl.exec_cmd(home .. "/.config/hypr/scripts/hotcorners") -- top-right settings, bottom-right system
    hl.exec_cmd(home .. "/.local/bin/dithershell-dither login")   -- fades build in / dissolve out as a dither
    hl.exec_cmd(home .. "/.local/bin/dithershell-lockfade login") -- lock screen too (rebuilds after Hyprland updates)
end)

-- waybar's workspaces go blank when a screen is plugged in or out: restart the bar once
-- the new layout has settled (restart-bar takes one restart at a time)
local function bar_after_hotplug()
    hl.exec_cmd("sleep 1; " .. home .. "/.config/hypr/scripts/restart-bar")
end
hl.on("monitor.added", bar_after_hotplug)
hl.on("monitor.removed", bar_after_hotplug)

----------------------------------------------------------------------------
-- Game mode (scripts/gamemode): while its flag is there, no animations, frames or
-- gaps, and tearing is allowed (for the rules' `game` tag). Last, so it wins; turning it
-- off is a reload without the flag.
----------------------------------------------------------------------------
do
    local gf = io.open((os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/dithershell-game", "r")
    if gf then
        gf:close()
        hl.config({
            animations = { enabled = false },
            general = { gaps_in = 0, gaps_out = 0, gaps_workspaces = 0, border_size = 0, allow_tearing = true },
            decoration = { shadow = { enabled = false }, glow = { enabled = false } },
        })
        hl.workspace_rule({ workspace = "w[tv1]s[false]", gaps_out = 0 })
        hl.workspace_rule({ workspace = "f[1]s[false]", gaps_out = 0 })
    end
end
