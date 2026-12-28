-- Anything else for Hyprland. This file is ~/.config/momiji/extra.lua: yours, updates never touch it.
-- It runs last, so it wins over Momiji's config. Hyprland's docs: https://wiki.hypr.land

-- A screen of its own size and place (names: hyprctl monitors)
-- hl.monitor({ output = "DP-1", mode = "2560x1440@144", position = "0x0", scale = 1 })

-- Start a program at login
-- hl.on("hyprland.start", function() hl.exec_cmd("syncthing --no-browser") end)

-- How one app's window behaves (its class: hyprctl clients)
-- hl.window_rule({ match = { class = "org.gnome.Calculator" }, float = true })
