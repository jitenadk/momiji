-- YOUR Hyprland config. The installer made it once; updates never change it.
-- First it loads Momiji's defaults. Whatever you write at the end wins over them.
-- Simple things have an easier place: SUPER + K for the look, ~/.config/momiji/hypr.lua for your apps and
-- keyboard, ~/.config/momiji/keys.lua for your keys.
local momiji = os.getenv("HOME") .. "/.local/share/momiji"
local ok, why = pcall(dofile, momiji .. "/hypr/hyprland.lua")

-- Momiji is gone or broken: a plain desktop, so you can still work and repair it
if not ok then
    local function key(k, action) pcall(hl.unbind, k); hl.bind(k, action) end
    local terminal = "foot -c /dev/null || kitty || alacritty || ghostty || wezterm || konsole || xterm"
    key("SUPER + Return", hl.dsp.exec_cmd(terminal))
    key("SUPER + Q", hl.dsp.window.close())
    key("SUPER + SHIFT + E", hl.dsp.exit())
    for i = 1, 9 do key("SUPER + " .. i, hl.dsp.focus({ workspace = i })) end
    print("Momiji didn't load: " .. tostring(why))
    hl.exec_cmd("sleep 1; hyprctl notify 3 60000 0 ' Momiji did not load. SUPER+Return: terminal, SUPER+Q: close, SUPER+SHIFT+E: log out. To repair it, run the install line from its README again.'")
end

-- ---- Yours, from here on. Hyprland's docs: https://wiki.hypr.land

-- A screen of its own size and place (names: hyprctl monitors)
-- hl.monitor({ output = "DP-1", mode = "2560x1440@144", position = "0x0", scale = 1 })

-- Start a program at login
-- hl.on("hyprland.start", function() hl.exec_cmd("syncthing --no-browser") end)

-- How one app's window behaves (its class: hyprctl clients)
-- hl.window_rule({ match = { class = "org.gnome.Calculator" }, float = true })
