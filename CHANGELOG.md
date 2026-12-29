# What changed

## 1.3.0 (29 December 2026)
- Your config files are really yours: `~/.config/hypr/hyprland.lua`, `foot/foot.ini` and `fish/config.fish` are made once, load
  Momiji's defaults, and are never changed by an update. Before, they were links into Momiji's folder
- If Momiji's folder is missing or broken, Hyprland starts a plain desktop with a terminal instead of nothing
- `ls` shows where a link leads, and which drive is mounted on a folder
- `drives` shows every drive and where it's mounted
- `cd` jumps to folders you've been to, and the prompt shows stashed changes


## 1.2.0 (28 December 2026)
- `ls` lists permissions, size, owner, date and name, with a colour for each permission letter. `l` is the short list
- New prompt: three coloured arrows, and the folder's name, git and time on the right. No more blocks of background
- The welcome tells more, in Hardware and Software boxes that fit themselves to the window

## 1.1.0 (28 December 2026)
- A new terminal opens with a falling maple leaf, and facts that fade in beside it. Typing skips it
- Prompts shrink to a small arrow once their command runs
- Fish, fzf and bat use the theme's colours; the cursor is thinner and blinks
- fastfetch is no longer needed

## 1.0.1 (28 December 2026)
- After a sleep you can type the password at once: no more clicking the box first

## 1.0.0 (28 December 2026)
The first release.

- A bar of three glass islands that open into a launcher, dashboard, control center, settings and power menu
- Side panel with notifications, to-do list, notes, focus timer and system health
- Lock screen with its own styles, themes and fonts; it locks before sleep
- Colours from the wallpaper, or one of seven themes; they reach window borders and the terminal too
- Night light, game mode, power profiles, screenshots and screen recording
- 109 keys, with a searchable list (SUPER + /), and a settings panel
- One-line install, `momiji --update`, `--rollback` and `--uninstall`
- Your own settings, keys and screens in `~/.config/momiji`, apart from updates

Made and tested on Arch-based Linux with Hyprland 0.57 and Quickshell 0.3.2.
