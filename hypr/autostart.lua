-- Runs once when you log in. Your own: hl.on("hyprland.start", ...) in ~/.config/hypr/hyprland.lua
local s = require("settings")

-- Only if the program is installed
local function try(program, args) return "command -v " .. program .. " >/dev/null && exec " .. program .. " " .. (args or "") end

local commands = {
    "qs -n -p " .. s.shell,
    try("gnome-keyring-daemon", "--start --components=secrets"),
    -- Password prompts: the first agent this computer has
    [[for a in /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 /usr/libexec/polkit-gnome-authentication-agent-1 ]]
        .. [[/usr/lib/policykit-1-gnome/polkit-gnome-authentication-agent-1 /usr/lib/hyprpolkitagent/hyprpolkitagent /usr/libexec/hyprpolkitagent ]]
        .. [[/usr/lib/polkit-kde-authentication-agent-1 /usr/libexec/kf6/polkit-kde-authentication-agent-1; do [ -x "$a" ] && exec "$a"; done]],
    "wl-paste --type text --watch cliphist store",               -- clipboard history
    "wl-paste --type image --watch cliphist store",
    -- Lock and screen off: your ~/.config/hypr/hypridle.conf if you made one, else Momiji's
    try("hypridle", '-c "$(ls "${XDG_CONFIG_HOME:-$HOME/.config}/hypr/hypridle.conf" 2>/dev/null || echo ' .. s.scripts .. '/../hypridle.conf)"'),
    try("mpris-proxy"),                                          -- Bluetooth headset buttons
}
if s.empty_trash > 0 then commands[#commands + 1] = try("trash-empty", "-f " .. s.empty_trash) end
if s.cursor ~= "" then
    commands[#commands + 1] = "hyprctl setcursor " .. s.cursor .. " " .. s.cursor_size
    commands[#commands + 1] = "gsettings set org.gnome.desktop.interface cursor-theme " .. s.cursor
    commands[#commands + 1] = "gsettings set org.gnome.desktop.interface cursor-size " .. s.cursor_size
end

hl.on("hyprland.start", function()
    for _, command in ipairs(commands) do hl.exec_cmd(command) end
end)
