<h1 align="center">🍁 Momiji</h1>
<p align="center">A soft, leaf-shaped desktop shell for Hyprland, made with Quickshell.<br>
Easy to use, easy to change, and every part is explained.</p>

![The desktop](docs/images/desktop.jpg)

| Launcher | Control center |
|---|---|
| ![Launcher](docs/images/launcher.jpg) | ![Control center](docs/images/control.jpg) |
| **Settings** | **Lock screen** |
| ![Settings](docs/images/settings.jpg) | ![Lock screen](docs/images/lock.jpg) |

*Momiji* (紅葉) is Japanese for the maple leaf and its autumn colours. Every surface has that leaf's
shape: two corners round, two tight.

## What you get
- **A bar of three glass islands** that stretch into their panels: launcher, dashboard, control
  center, settings, power menu. Put it on any edge and choose the widgets.
- **A launcher** for apps, commands (`/`), clipboard (`;`), maths (`=`), emoji (`:`), windows (`#`) and the web (`?`).
- **A side panel** with notifications, a to-do list and notes, a focus timer and the computer's health.
- **A lock screen** that locks before sleep, with its own styles, themes and fonts.
- **Colours from your wallpaper**, or one of seven themes. Your own theme is one small file.
- **Night light, game mode, power profiles** that switch by themselves, screenshots, recording.
- **A settings panel for all of it**, and [docs](#docs) that show where every piece of code is.

## Install it
```sh
curl -fsSL https://raw.githubusercontent.com/jitenadk/momiji/main/get.sh | bash
```
On Arch and its relatives this installs what is missing (pacman asks first), then Momiji. Log out, and log in to
Hyprland. Press `SUPER + /` for every key. For the terminal below too (fish, a prompt and a welcome), end the line with
`| bash -s -- --extras`.

![The terminal](docs/images/terminal.gif)

**Nothing of yours is deleted.** Configs that were there are kept as `*.before-momiji`, and `momiji --uninstall` puts them back.
Your old shell doesn't start any more, since your old Hyprland config is set aside with its autostart. If it starts as a service, the
installer tells you how to turn it off. Move your screens, keys and window rules into [your own files](#make-it-yours).

**Only want to look?** Nothing is installed, and Ctrl+C brings your own desktop back:
```sh
git clone https://github.com/jitenadk/momiji && cd momiji
./install.sh --check     # what is missing on this computer
./try.sh
```

## Update it
| | |
|---|---|
| `momiji --update` | Get the newest version. Shows what changed, installs packages it now needs, removes ones it no longer needs (only those Momiji installed), restarts the shell |
| `momiji --rollback` | Go back to the version before |
| `momiji --version` / `--check` | Which version you have / what is missing |
| `momiji --restart` / `--log` | Start the shell again / see its messages |
| `momiji --uninstall` | Put back what you had before |

Momiji lives in `~/.local/share/momiji`. Your own settings are elsewhere, so updates never touch them.
What changed in each version: [CHANGELOG.md](CHANGELOG.md).

## Make it yours
| File | What for |
|---|---|
| `SUPER + K` | The settings panel. Saved in `~/.config/momiji/settings.json` |
| `~/.config/momiji/hypr.lua` | Your apps, keyboard layout, gaps, cursor, screen scale |
| `~/.config/momiji/keys.lua` | Your own keys; they replace Momiji's |
| `~/.config/hypr/hyprland.lua` | Anything else for Hyprland: screens, window rules, programs at login |
| `~/.config/foot/foot.ini` | The terminal: font, padding, colours |
| `~/.config/fish/config.fish` | Your aliases and shortcuts (with `--extras`) |
| `~/.config/starship.toml` | Your own prompt. Not there: Momiji's is used |

The installer makes these once, with examples inside, and never changes them again. Each loads Momiji's
defaults first, then your lines, so yours win and new things in an update still reach you. If Momiji's own
folder is ever missing or broken, Hyprland starts a plain desktop with a terminal, so you can repair it.
To change Momiji itself, start with [docs/GUIDE.md](docs/GUIDE.md).

## Keys to start with
| Keys | Does |
|---|---|
| `SUPER + /` | **every key, with search** |
| `SUPER + Space` | launcher |
| `SUPER + A` / `SUPER + N` / `SUPER + K` | control center / side panel / settings |
| `SUPER + SHIFT + W` | wallpapers |
| `SUPER + Return` `W` `E` | terminal, browser, files |
| `SUPER + Q` / `SUPER + F` / `SUPER + ALT + Space` | close / fullscreen / float |
| `SUPER + 1…0`, with `SHIFT` | go to a workspace, take the window there |
| `Print` / `SUPER + SHIFT + S` | screenshot of the screen / an area |
| `SUPER + L` / `SUPER + Esc` | lock / power menu |

The rule: `SUPER` opens or does the thing, `SHIFT` is its other version or moves something, `ALT` sizes
and places the window, `CTRL` is music, recording and the system. All of them: [docs/KEYS.md](docs/KEYS.md).

## If something goes wrong
- **The screen is stuck:** `Ctrl+Alt+F3`, log in, `~/.local/share/momiji/rescue.sh`. It unlocks the screen and says how to get back.
- **The desktop won't start:** `Ctrl+Alt+F3`, log in, `momiji --uninstall`.
- **Icons show as words:** the Material Symbols font is missing. `momiji --check` lists it.
- **It crashes after an update:** Quickshell must match your Qt version. Reinstall it.
- More: [docs/GUIDE.md](docs/GUIDE.md#when-something-breaks).

## Needs
- **Hyprland with Lua configs** (made and tested with 0.57) and **Quickshell** 0.3.2 or newer.
- hyprlock, wl-clipboard, libnotify, and glib2.
- Optional, each for one feature: hypridle, cliphist, brightnessctl, matugen, hyprsunset, libqalculate, grim,
  slurp, swappy, hyprpicker, gpu-screen-recorder, jq, wtype, power-profiles-daemon, a polkit agent, foot; and for `--extras` fish, starship, eza.
- Fonts: Material Symbols Rounded (the icons), and Google Sans Flex and JetBrainsMono Nerd Font if you like the same look.

Made and tested on Arch-based Linux with systemd. Other systems should work if they have these programs,
but nobody has tried yet: please open an issue and tell how it went.

## Docs
| Doc | For |
|---|---|
| [FEATURES](docs/FEATURES.md) | Everything it does and how to use it |
| [KEYS](docs/KEYS.md) | Every key |
| [SETTINGS](docs/SETTINGS.md) | Every setting and its default |
| [CODEMAP](docs/CODEMAP.md) | Where the code is for everything you see |
| [GUIDE](docs/GUIDE.md) | Making changes: QML in five minutes, recipes, fixing errors |

## Thanks
Momiji's code is its own. [Caelestia](https://github.com/caelestia-dots/shell) and
[Noctalia](https://github.com/noctalia-dev/noctalia-shell) showed how good a Quickshell desktop can be.
Theme colours come from [Catppuccin](https://catppuccin.com), [Gruvbox](https://github.com/morhetz/gruvbox),
[Nord](https://www.nordtheme.com) and [Rosé Pine](https://rosepinetheme.com). The emoji list is made from
[Unicode's emoji data](https://unicode.org/emoji/).

[MIT licence](LICENSE).
