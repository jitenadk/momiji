-- Momiji's Hyprland config. Your ~/.config/hypr/hyprland.lua loads it. Each file below has one job; see docs/GUIDE.md.
local here = debug.getinfo(1, "S").source:match("^@(.*/)") or (os.getenv("HOME") .. "/.config/hypr/")
package.path = here .. "?.lua;" .. package.path

require("env")
require("look")
require("input")
require("rules")
require("keybinds")     -- and your own keys: ~/.config/momiji/keys.lua
require("autostart")

-- extra.lua: where older versions kept your screens, window rules and programs. Still read
local s = require("settings")
local f = io.open(s.mine .. "extra.lua")
local problem = s.problem
if f then
    f:close()
    local ok, why = pcall(dofile, s.mine .. "extra.lua")
    if not ok then problem = tostring(why) end
end
if problem then hl.exec_cmd("sleep 2; notify-send -u critical 'Momiji: a mistake in your settings' '" .. problem:gsub("'", "") .. "'") end
