-- Hyprland colour names (from caelestia's Material scheme) mapped onto the dithershell
-- theme in ~/.config/dithershell/theme.lua. Values are hex without '#'.
local c = dofile(os.getenv("HOME") .. "/.config/dithershell/theme.lua").colors
local function h(x) return x:sub(2) end
local s = {
    background = h(c.bg), surface = h(c.bg), surfaceContainer = h(c.bg),
    onBackground = h(c.fg), onSurface = h(c.fg), onSurfaceVariant = h(c.grey),
    primary = h(c.blue), onPrimary = h(c.bg), inversePrimary = h(c.bg),
    secondary = h(c.dark), outline = h(c.grey), error = h(c.red),
}
-- anything else falls back to the foreground colour
return setmetatable(s, { __index = function() return h(c.fg) end })
