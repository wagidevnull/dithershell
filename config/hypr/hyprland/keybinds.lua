local vars = require("variables")
local fn   = require("utils.functions")


-- Flags
local locked           = { locked = true }
local mouse            = { mouse = true }
local release          = { release = true }
local repeating        = { repeating = true }
local locked_repeating = { locked = true, repeating = true }

local function normalise_keybind(key)
    return key:gsub("%s+", ""):lower()
end

local function repeating_unless_mouse(key)
    return not normalise_keybind(key):find("mouse", 1, true) and repeating or nil
end

local function flatten_keybinds(keybinds, keys)
    keys = keys or {}

    if type(keybinds) == "table" then
        for _, keybind in ipairs(keybinds) do
            flatten_keybinds(keybind, keys)
        end
    elseif keybinds ~= nil then
        keys[#keys + 1] = keybinds
    end

    return keys
end

local function create_bind(keybinds, action, flags)
    local get_flags = type(flags) == "function" and flags or function()
        return flags
    end

    for _, key in ipairs(flatten_keybinds(keybinds)) do
        hl.bind(key, action, get_flags(key))
    end
end

-- Launcher
local launcher_default = normalise_keybind("SUPER + SUPER_L")
create_bind(
    vars.kbLauncher,
    -- apps, plus typed commands (/theme, /wallpaper, /settings: scripts/launcher-commands)
    hl.dsp.exec_cmd("pkill -u $(id -u) -x rofi || rofi -show combi -modi 'combi,cmd:" .. os.getenv("HOME") ..
        "/.config/hypr/scripts/launcher-commands' -combi-modes 'cmd,drun' -combi-display-format '{text}' -display-combi run"),
    function(key)
        return normalise_keybind(key) == launcher_default and release or nil
    end
)

-- Misc
create_bind(vars.kbSession, hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/session-menu"))
create_bind(vars.kbKeybinds, hl.dsp.exec_cmd("pkill -u $(id -u) -x rofi || " .. os.getenv("HOME") .. "/.config/hypr/scripts/keybinds"))
create_bind(vars.kbLogout, hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/session-menu 'log out'"))
create_bind(vars.kbOverview, hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/overview")) -- again closes it
create_bind(vars.kbSwitcher, hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/switcher")) -- again: next window
create_bind(vars.kbSwitcherBack, hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/switcher prev"))
create_bind(vars.kbQuickNote, hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/widgets note")) -- the sticky note in front (again sends it back)
create_bind(vars.kbShowSidebar, hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/bar-popup notifications")) -- the list (again closes it)
create_bind(vars.kbClearNotifs, hl.dsp.exec_cmd("makoctl dismiss --all"), locked)
create_bind(vars.kbShowPanels, hl.dsp.exec_cmd("pkill -u $(id -u) -USR1 -x waybar")) -- toggle the bar
create_bind(vars.kbLock, hl.dsp.exec_cmd("loginctl lock-session"))

-- Restore lock
create_bind(vars.kbRestoreLock, hl.dsp.exec_cmd("pidof hyprlock || hyprlock"))

-- Kill/restart the bar
create_bind("CTRL + SUPER + SHIFT + R", hl.dsp.exec_cmd("pkill -u $(id -u) -x waybar"), release)
create_bind("CTRL + SUPER + ALT + R", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/restart-bar"), release)

-- mod + the number row. Bound by key position (code:10 is 1 ... code:19 is 0), because
-- Shift turns 1 into ! (and AZERTY keyboards type symbols there), so "SUPER + SHIFT + 1"
-- would never match.
local function with_digit(mods, i)
    local out = {}
    for _, mod in ipairs(flatten_keybinds(mods)) do out[#out + 1] = mod .. " + code:" .. (9 + i) end
    return out
end

for i = 1, 10 do -- 10 is the 0 key
    create_bind(with_digit(vars.kbGoToWs, i), fn.wsaction("focus", "", i))
    create_bind(with_digit(vars.kbMoveWinToWs, i), fn.wsaction("move", "", i))
    create_bind(with_digit(vars.kbGoToWsGroup, i), fn.wsaction("focus", "group", i))
    create_bind(with_digit(vars.kbMoveWinToWsGroup, i), fn.wsaction("move", "group", i))
end

-- cheat sheet: "mod + 1-0" for each mod
local function digit_row(mods)
    local out = {}
    for _, mod in ipairs(flatten_keybinds(mods)) do out[#out + 1] = mod .. " + 1-0" end
    return out
end

-- Go to workspace -1/+1
create_bind(vars.kbPrevWs, hl.dsp.focus({ workspace = "-1" }), repeating_unless_mouse)
create_bind(vars.kbNextWs, hl.dsp.focus({ workspace = "+1" }), repeating_unless_mouse)

-- Go to workspace group -1/+1
create_bind(vars.kbPrevWsGroup, hl.dsp.focus({ workspace = "-10" }), repeating_unless_mouse)
create_bind(vars.kbNextWsGroup, hl.dsp.focus({ workspace = "+10" }), repeating_unless_mouse)

-- Move window to workspace -1/+1
create_bind(vars.kbMoveWinToWsNext, hl.dsp.window.move({ workspace = "+1" }), repeating_unless_mouse)
create_bind(vars.kbMoveWinToWsPrev, hl.dsp.window.move({ workspace = "-1" }), repeating_unless_mouse)

-- Move window to/from special workspace
create_bind(vars.kbMoveWinToWsSpecial, hl.dsp.window.move({ workspace = "special:special" }))
create_bind(vars.kbMoveWinFromWsSpecial, hl.dsp.window.move({ workspace = "e+0" }))

-- Window groups
create_bind(vars.kbWindowCycleNext, hl.dsp.window.cycle_next(), repeating)
create_bind(vars.kbWindowCyclePrev, hl.dsp.window.cycle_next({ next = false }), repeating)
create_bind(vars.kbWindowGroupCycleNext, hl.dsp.group.next(), repeating)
create_bind(vars.kbWindowGroupCyclePrev, hl.dsp.group.prev(), repeating)
create_bind(vars.kbToggleGroup, hl.dsp.group.toggle())
create_bind(vars.kbUngroup, hl.dsp.window.move({ out_of_group = true }))
create_bind(vars.kbGroupLockActive, hl.dsp.group.lock())

-- Window actions
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    create_bind("SUPER + " .. dir, hl.dsp.focus({ direction = dir }))
    create_bind("SUPER + SHIFT + " .. dir, hl.dsp.window.move({ direction = dir }))
end

create_bind(vars.kbWindowDecreaseWidth, fn.resize_active_window(-10, 0), repeating)
create_bind(vars.kbWindowIncreaseWidth, fn.resize_active_window(10, 0), repeating)
create_bind(vars.kbWindowDecreaseHeight, fn.resize_active_window(0, -10), repeating)
create_bind(vars.kbWindowIncreaseHeight, fn.resize_active_window(0, 10), repeating)

create_bind({ vars.kbMoveWindow, "SUPER + mouse:272" }, hl.dsp.window.drag(), mouse)
create_bind({ vars.kbResizeWindow, "SUPER + mouse:273" }, hl.dsp.window.resize(), mouse)
create_bind(vars.kbCenterWindow, hl.dsp.window.center())
create_bind(vars.kbNormalizeWindow, function()
    hl.dispatch(hl.dsp.window.resize(fn.resize_by_screen(55, 70)))
    hl.dispatch(hl.dsp.window.center())
end)
create_bind(vars.kbWindowPip, function()
    local a = hl.get_active_window()
    if a then
        local pip = fn.move_actions(a) or {}
        if not a.floating then table.insert(pip, 1, hl.dsp.window.float()) end
        table.insert(pip, hl.dsp.window.pin({ action = "on", window = "address:" .. a.address }))

        for _, x in ipairs(pip) do
            hl.dispatch(x)
        end
    end
end)
create_bind(vars.kbPinWindow, hl.dsp.window.pin())
create_bind(vars.kbWindowFullscreen, hl.dsp.window.fullscreen({ mode = "fullscreen" }))
create_bind(vars.kbWindowBorderedFullscreen, hl.dsp.window.fullscreen({ mode = "maximized" }))
create_bind(vars.kbToggleWindowFloating, hl.dsp.window.float())
-- closes an open rofi menu first (it has the keyboard, so this would otherwise close
-- the window behind it), else the focused window
create_bind(vars.kbCloseWindow, hl.dsp.exec_cmd("pkill -u $(id -u) -x rofi || hyprctl dispatch 'hl.dsp.window.close()'"))

-- Special workspace toggles
create_bind(vars.kbSpecialWs, fn.toggle("specialws"))
create_bind(vars.kbSystemMonitorWs, fn.toggle("sysmon"))
create_bind(vars.kbMusicWs, fn.toggle("music"))
create_bind(vars.kbCommunicationWs, fn.toggle("communication"))
create_bind(vars.kbTodoWs, fn.toggle("todo"))

-- Apps
create_bind(vars.kbTerminal, hl.dsp.exec_cmd(vars.terminal))
create_bind(vars.kbBrowser, hl.dsp.exec_cmd(vars.browser))
create_bind(vars.kbEditor, hl.dsp.exec_cmd(vars.editor))
create_bind(vars.kbFileExplorer, hl.dsp.exec_cmd(vars.fileExplorer))
create_bind(vars.kbAudioSettings, hl.dsp.exec_cmd(vars.audioSettings))

-- Utilities
create_bind(vars.kbScreenshot, hl.dsp.exec_cmd("dithershell-screenshot"), locked)
create_bind(vars.kbScreenshotFreeze, hl.dsp.exec_cmd("dithershell-screenshot freeze"))
create_bind(vars.kbScreenshotRegion, hl.dsp.exec_cmd("dithershell-screenshot region"))
create_bind(vars.kbRecord, hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/record"))
create_bind(vars.kbRecordSound, hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/record -s"))
create_bind(vars.kbRecordRegion, hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/record -r"))
create_bind(vars.kbReplaySave, hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/record replay save"))
create_bind(vars.kbColorPicker, hl.dsp.exec_cmd("hyprpicker -a"))

-- popup showing the new level (scripts/osd)
local osd = "; ~/.config/hypr/scripts/osd "

-- Brightness
create_bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -q set 5%+" .. osd .. "brightness"), locked)
create_bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -q set 5%-" .. osd .. "brightness"), locked)

-- Media
create_bind({ vars.kbMediaToggle, "XF86AudioPlay", "XF86AudioPause" }, hl.dsp.exec_cmd("playerctl play-pause"), locked)
create_bind({ vars.kbMediaNext, "XF86AudioNext" }, hl.dsp.exec_cmd("playerctl next"), locked)
create_bind({ vars.kbMediaPrev, "XF86AudioPrev" }, hl.dsp.exec_cmd("playerctl previous"), locked)
create_bind({ vars.kbMediaStop, "XF86AudioStop" }, hl.dsp.exec_cmd("playerctl stop"), locked)

-- Volume
-- volume and mic: the popup makes the change itself, so a held key doesn't fall behind
local osd_cmd = "~/.config/hypr/scripts/osd "
create_bind({ vars.kbVolumeMute, "XF86AudioMute" }, hl.dsp.exec_cmd(osd_cmd .. "volume mute"), locked)
-- caps lock: the popup says on or off (the key still works). Hyprland counts caps lock
-- as a held modifier while the key is down, so the bind needs CAPS; on release, the
-- state has already changed.
create_bind("CAPS + Caps_Lock", hl.dsp.exec_cmd(osd_cmd .. "caps"), { non_consuming = true, release = true, locked = true })
create_bind("XF86AudioMicMute", hl.dsp.exec_cmd(osd_cmd .. "mic mute"), locked)
create_bind(
    "XF86AudioRaiseVolume",
    hl.dsp.exec_cmd(osd_cmd .. "volume up " .. math.floor(vars.volumeStep) .. " " .. math.floor(vars.volumeMax)),
    locked_repeating
)
create_bind(
    "XF86AudioLowerVolume",
    hl.dsp.exec_cmd(osd_cmd .. "volume down " .. math.floor(vars.volumeStep)),
    locked_repeating
)

-- Sleep
create_bind(vars.kbSleep, hl.dsp.exec_cmd(vars.sleepGestureCmd), locked)

-- Clipboard and emoji picker
-- the clipboard history (scripts/clipboard): Enter copies, Delete removes; again closes it
create_bind({ vars.kbClipboard, vars.kbClipboardDel }, hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/clipboard"))
create_bind(vars.kbEmoji, hl.dsp.exec_cmd("pkill -u $(id -u) -x rofi || rofi -modi emoji -show emoji"))
create_bind(
    vars.kbClipboardPasteLatest,
    hl.dsp.exec_cmd('sleep 0.5s && ydotool type -d 1 "$(cliphist list | head -1 | cliphist decode)"'),
    locked
)

-- Testing
create_bind(
    "SUPER + ALT + F12",
    hl.dsp.exec_cmd(
        "notify-send -u low -i dialog-information-symbolic 'Test notification' " ..
        [["Here's a really long message to test truncation and wrapping\nYou can middle click or flick this notification to dismiss it!"]] ..
        " -a 'Shell' -A 'Test1=I got it!' -A 'Test2=Another action'"
    )
)


-- Keybind list (Super+/, scripts/keybinds): written to ~/.cache/dithershell/keybinds at
-- every reload. Labels live here, keys come from variables.lua, so a changed bind shows
-- its new keys. Add a row here when adding a bind.
local help = {
    "apps",
    { "launcher",                     vars.kbLauncher },
    { "terminal",                     vars.kbTerminal },
    { "browser",                      vars.kbBrowser },
    { "editor",                       vars.kbEditor },
    { "files",                        vars.kbFileExplorer },
    { "audio settings",               vars.kbAudioSettings },
    { "clipboard (Delete removes one)", { vars.kbClipboard, vars.kbClipboardDel } },
    { "type latest clipboard entry",  vars.kbClipboardPasteLatest },
    { "emoji",                        vars.kbEmoji },
    { "colour picker",                vars.kbColorPicker },
    "windows",
    { "close window or menu",         vars.kbCloseWindow },
    { "focus window",                 "SUPER + arrows" },
    { "move window",                  "SUPER + SHIFT + arrows" },
    { "next / previous window",       { vars.kbWindowCycleNext, vars.kbWindowCyclePrev } },
    { "fullscreen",                   vars.kbWindowFullscreen },
    { "maximise",                     vars.kbWindowBorderedFullscreen },
    { "float",                        vars.kbToggleWindowFloating },
    { "pin on all workspaces",        vars.kbPinWindow },
    { "picture in picture",           vars.kbWindowPip },
    { "centre",                       vars.kbCenterWindow },
    { "default size, centred",        vars.kbNormalizeWindow },
    { "drag to move",                 { vars.kbMoveWindow, "SUPER + mouse:272" } },
    { "drag to resize",               { vars.kbResizeWindow, "SUPER + mouse:273" } },
    { "narrower / wider",             { vars.kbWindowDecreaseWidth, vars.kbWindowIncreaseWidth } },
    { "shorter / taller",             { vars.kbWindowDecreaseHeight, vars.kbWindowIncreaseHeight } },
    { "group windows",                vars.kbToggleGroup },
    { "take window out of group",     vars.kbUngroup },
    { "lock group",                   vars.kbGroupLockActive },
    { "next / previous in group",     { vars.kbWindowGroupCycleNext, vars.kbWindowGroupCyclePrev } },
    "workspaces",
    { "workspace 1-10",               digit_row(vars.kbGoToWs) },
    { "move window to workspace",     digit_row(vars.kbMoveWinToWs) },
    { "workspace group 1-10",         digit_row(vars.kbGoToWsGroup) },
    { "move window to group",         digit_row(vars.kbMoveWinToWsGroup) },
    { "next workspace",               vars.kbNextWs },
    { "previous workspace",           vars.kbPrevWs },
    { "next / previous group",        { vars.kbNextWsGroup, vars.kbPrevWsGroup } },
    { "move window to next",          vars.kbMoveWinToWsNext },
    { "move window to previous",      vars.kbMoveWinToWsPrev },
    { "scratchpad",                   vars.kbSpecialWs },
    { "move window to scratchpad",    vars.kbMoveWinToWsSpecial },
    { "move window out of it",        vars.kbMoveWinFromWsSpecial },
    { "system monitor",               vars.kbSystemMonitorWs },
    { "music",                        vars.kbMusicWs },
    { "chat",                         vars.kbCommunicationWs },
    { "todo",                         vars.kbTodoWs },
    "screen",
    { "screenshot",                   vars.kbScreenshot },
    { "region or window screenshot",  vars.kbScreenshotRegion },
    { "the same, screen frozen",      vars.kbScreenshotFreeze },
    { "record",                       vars.kbRecord },
    { "record with sound",            vars.kbRecordSound },
    { "record region",                vars.kbRecordRegion },
    { "save instant replay",          vars.kbReplaySave },
    "media",
    { "play / pause",                 vars.kbMediaToggle },
    { "next / previous track",        { vars.kbMediaNext, vars.kbMediaPrev } },
    { "stop",                         vars.kbMediaStop },
    { "mute",                         vars.kbVolumeMute },
    "session",
    { "keybinds (this list)",         vars.kbKeybinds },
    { "workspace overview",           vars.kbOverview },
    { "window switcher",              vars.kbSwitcher },
    { "session menu",                 vars.kbSession },
    { "log out",                      vars.kbLogout },
    { "lock",                         vars.kbLock },
    { "show lock screen again",       vars.kbRestoreLock },
    { "sleep",                        vars.kbSleep },
    { "toggle bar",                   vars.kbShowPanels },
    { "restart bar",                  "CTRL + SUPER + ALT + R" },
    { "notifications",                vars.kbShowSidebar },
    { "sticky note",                  vars.kbQuickNote },
    { "clear notifications",          vars.kbClearNotifs },
}

local key_names = {
    super = "Super", super_l = "", shift = "Shift", ctrl = "Ctrl", control = "Ctrl", alt = "Alt",
    mouse_down = "scroll down", mouse_up = "scroll up", ["mouse:272"] = "left drag",
    ["mouse:273"] = "right drag", page_down = "PgDn", page_up = "PgUp", minus = "-",
    equal = "=", comma = ",", period = ".", backslash = "\\", slash = "/", escape = "Esc",
    arrows = "arrows", space = "Space", tab = "Tab", backspace = "Backspace", delete = "Del", print = "Print",
}

local function pretty(keys)
    if type(keys) == "table" then
        local out = {}
        for _, k in ipairs(keys) do out[#out + 1] = pretty(k) end
        return table.concat(out, "  ")
    end
    local parts = {}
    for raw in tostring(keys):gmatch("[^+]+") do
        local part = raw:match("^%s*(.-)%s*$")
        local name = key_names[part:lower()]
        if name == nil then name = #part == 1 and part:upper() or (part:sub(1, 1):upper() .. part:sub(2)) end
        if name ~= "" then parts[#parts + 1] = name end
    end
    return table.concat(parts, "+")
end

do
    local function esc(t) return (t:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
    local lines = {}
    for _, row in ipairs(help) do
        if type(row) == "string" then
            lines[#lines + 1] = "<b>" .. row .. "</b>"
        elseif row[2] and #flatten_keybinds(row[2]) > 0 then   -- rows for unset keys are left out
            lines[#lines + 1] = esc(string.format("  %-30s %s", row[1], pretty(row[2])))
        end
    end
    local dir = (os.getenv("XDG_CACHE_HOME") or os.getenv("HOME") .. "/.cache") .. "/dithershell"
    os.execute('mkdir -p "' .. dir .. '"')
    local f = io.open(dir .. "/keybinds", "w")
    if f then
        f:write(table.concat(lines, "\n"), "\n")
        f:close()
    end
end
