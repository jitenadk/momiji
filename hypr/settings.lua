-- The values Hyprland's config uses. These are the defaults for everyone: to change one, put it
-- in ~/.config/momiji/hypr.lua instead (yours, outside the repo, so updates never touch it).
local home = os.getenv("HOME")
local here = debug.getinfo(1, "S").source:match("^@(.*/)")

-- The first program of a list that is installed
local function first(names)
    for _, name in ipairs(names) do
        for dir in (os.getenv("PATH") or "/usr/local/bin:/usr/bin:/bin"):gmatch("[^:]+") do
            local f = io.open(dir .. "/" .. name)
            if f then f:close() return name end
        end
    end
    return names[1]
end

-- Where this repo really is (~/.local/share/momiji can be a link to it). Asked once.
if not momiji_repo then
    local p = io.popen('readlink -f "' .. here .. '.."')
    momiji_repo = p and p:read("l") or here .. ".."
    if p then p:close() end
end

local s = {
    -- Apps: the first one you have
    terminal      = first({ "foot", "kitty", "alacritty", "ghostty", "wezterm", "konsole", "gnome-terminal" }),
    browser       = first({ "firefox", "zen-browser", "brave", "chromium", "google-chrome-stable", "vivaldi", "librewolf" }),
    editor        = first({ "codium", "code", "zeditor", "kate", "gnome-text-editor", "gedit" }),
    files         = first({ "dolphin", "nautilus", "thunar", "nemo", "pcmanfm-qt" }),
    audio         = first({ "pwvucontrol", "pavucontrol", "pavucontrol-qt" }),

    -- Look
    gaps_in       = 5,
    gaps_out      = 10,
    gaps_single   = 20,    -- when a workspace has only one window
    bar_gap       = 5,     -- between the bar and the windows (the shell sets it: gaps.lua)
    rounding      = 12,
    border        = 0,
    opacity       = 0.95,
    blur          = true,
    accent        = "b4befe",
    surface       = "313244",
    on_accent     = "1e1e2e",
    scale         = "auto",  -- every screen's size: "auto", 1, 1.25, 2...

    -- Input
    keyboard      = "us",   -- layouts, like "us" or "us,de"
    keyboard_variant = "",
    natural_scroll = false,
    touchpad_speed = 0.3,  -- scrolling

    cursor        = "",     -- a cursor theme's name; empty leaves the one you have
    cursor_size   = 24,
    qt_theme      = "auto", -- what themes Qt apps: "auto" (qtengine or qt6ct, if installed), a name, or ""

    empty_trash   = 0,      -- days; at login, delete trash older than this (needs trash-cli). 0 = never

    -- Where things are
    shell         = momiji_repo .. "/shell",
    scripts       = momiji_repo .. "/hypr/scripts",
    mine          = (os.getenv("XDG_CONFIG_HOME") or home .. "/.config") .. "/momiji/",
    first         = first,
}

-- Your own values on top. A mistake in the file is shown and the defaults are used.
local f = io.open(s.mine .. "hypr.lua")
if f then
    f:close()
    local ok, yours = pcall(dofile, s.mine .. "hypr.lua")
    if ok and type(yours) == "table" then
        for k, v in pairs(yours) do s[k] = v end
    elseif not ok then
        s.problem = tostring(yours)
    end
end
return s
