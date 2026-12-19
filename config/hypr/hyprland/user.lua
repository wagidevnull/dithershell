if hl.plugin.hyprglass then
    local hg = hl.plugin.hyprglass

    hg.config({
        default_theme = "dark",
        default_preset = "clear",
        tint_color = 0x8899aa22,

        brightness = 0.9,
        dark = { brightness = 0.82 },
        light = { adaptive_boost = 0.5 },

        layers = { enabled = 1 },
    })

    -- Layer surfaces: each call whitelists the namespace and configures it
    hg.layer("waybar", { preset = "subtle", mask_threshold = 0.05 })
    hg.layer("swaync")
    hg.layer("quickshell:bezel", { preset = "ui", mask_threshold = 0.3 })
    hg.layer("debug-panel", { exclude = true })

    -- Presets
    hg.preset("clear", {
        glass_opacity = 0.8,
        blur_strength = 1.5,
        dark = { brightness = 0.7 },
        light = { brightness = 1.2 },
    })

    hg.preset("contrasted", {
        inherits = "high_contrast",
        contrast = 1.2,
        adaptive_dim = 1.5,
        dark = { tint_color = 0x02142aa9 },
    })
end

-- Send to workspace
for i = 1, 10 do
    hl.bind("SUPER + SHIFT + code:" .. (i + 9), hl.dsp.window.move({ workspace = i }))
end

-- Region screenshot (saved to ~/Pictures/Screenshots and copied)
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd("dithershell-screenshot region"))

-- Give the lock surface (hyprlock) time to draw after resume before Hyprland
-- shows its "lockscreen app died" fallback (default 1000ms flashes on lid open).
hl.config({
    misc = {
        lockdead_screen_delay = 5000,
    },
})

-- Wallpaper picker (rofi; offers to recolour with palettize). Super+W is the browser.
hl.bind("SUPER + SHIFT + W", hl.dsp.exec_cmd("dithershell-wallpaper"))
