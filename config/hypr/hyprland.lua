local home   = os.getenv("HOME")
local hypr   = home .. "/.config/hypr"

-- Create a file if it doesn't exist, optionally with initial content
local function maybe_create(file, content)
    local f = io.open(file)

    if f then
        f:close()
        return
    end

    f = io.open(file, "w")
    if f then
        if content then f:write(content) end
        f:close()
    end
end

-- Copy src to dst, but only if dst doesn't already exist
local function maybe_copy(src, dst)
    local out = io.open(dst)
    if out then
        out:close()
        return
    end

    local input = io.open(src, "r")
    if not input then return end

    out = io.open(dst, "w")
    if out then
        out:write(input:read("*a"))
        out:close()
    end
    input:close()
end

-- Maybe set current colours to defaults
maybe_copy(hypr .. "/scheme/default.lua", hypr .. "/scheme/current.lua")

-- Default monitor conf
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

-- Per-host monitor layout written by nwg-displays (settings menu > displays); not in git
local monitors = io.open(hypr .. "/monitors.lua")
if monitors then monitors:close(); dofile(hypr .. "/monitors.lua") end

-- Configs
require("hyprland.env")
require("hyprland.general")
require("hyprland.input")
require("hyprland.misc")
require("hyprland.animations")
require("hyprland.decoration")
require("hyprland.group")
require("hyprland.execs")
require("hyprland.rules")
require("hyprland.gestures")
require("hyprland.keybinds")

-- Your own settings: hyprland/user.lua if it exists (not in git; see user.example.lua)
local user_cfg = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/hypr/hyprland/user.lua"
local f = io.open(user_cfg, "r")
if f then f:close(); require("hyprland.user") end

-- HyprMod managed settings
require("hyprland-gui")

-- dithershell look (theme from ~/.config/dithershell/theme.lua); last so it wins
require("hyprland.look")
