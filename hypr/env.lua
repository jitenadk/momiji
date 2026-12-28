-- Environment variables for every program started from the desktop
local s = require("settings")

-- Qt apps look odd without a theme plugin, and complain about one that isn't installed
local function qt_theme()
    if s.qt_theme ~= "auto" then return s.qt_theme end
    local dirs = { "/usr/lib/qt6", "/usr/lib64/qt6", "/usr/lib/x86_64-linux-gnu/qt6", "/usr/lib/aarch64-linux-gnu/qt6" }
    for _, theme in ipairs({ "qtengine", "qt6ct" }) do
        for _, dir in ipairs(dirs) do
            local f = io.open(dir .. "/plugins/platformthemes/lib" .. theme .. ".so")
            if f then f:close() return theme end
        end
    end
    return ""
end

local vars = {
    QT_QPA_PLATFORM                     = "wayland;xcb",
    QT_QPA_PLATFORMTHEME                = qt_theme(),
    QT_WAYLAND_DISABLE_WINDOWDECORATION = 1,
    GDK_BACKEND                         = "wayland,x11",
    SDL_VIDEODRIVER                     = "wayland,x11,windows",
    ELECTRON_OZONE_PLATFORM_HINT        = "auto",
    _JAVA_AWT_WM_NONREPARENTING         = 1,
    XDG_CURRENT_DESKTOP                 = "Hyprland",
    XDG_SESSION_DESKTOP                 = "Hyprland",
    XDG_SESSION_TYPE                    = "wayland",
    XCURSOR_SIZE                        = s.cursor_size,
    XCURSOR_THEME                       = s.cursor,
}
-- The momiji command is in ~/.local/bin, which isn't on every system's PATH
local path, bin = os.getenv("PATH") or "", (os.getenv("HOME") or "") .. "/.local/bin"
if not (":" .. path .. ":"):find(":" .. bin .. ":", 1, true) then vars.PATH = path .. ":" .. bin end

for name, value in pairs(vars) do
    if value ~= "" then hl.env(name, tostring(value)) end
end
