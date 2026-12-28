#!/usr/bin/env bash
# Momiji's installer. It never deletes your files: whatever it replaces is kept as *.before-momiji
#   ./install.sh            use Momiji: links hypr and foot into ~/.config
#   ./install.sh --extras   the same, plus the fish and fastfetch config
#   ./install.sh --check    only say what is missing on this computer
#   ./install.sh --deps     install what is missing (Arch and its relatives; asks first)
#   ./install.sh --undo     put back what was there before
set -e
repo="$(dirname "$(realpath "$0")")"
c="${XDG_CONFIG_HOME:-$HOME/.config}"
case "$repo$c" in *" "*) echo "Put Momiji in a folder without spaces in its path (now: $repo)."; exit 1 ;; esac
core=("hypr $c/hypr" "foot $c/foot")
extras=("fastfetch $c/fastfetch" "fish/config.fish $c/fish/config.fish"
        "fish/functions/fish_greeting.fish $c/fish/functions/fish_greeting.fish")

# What Momiji runs: program, Arch package, what it is for. A * means it can't do without it.
needs=(
    "hyprctl hyprland *the desktop itself"           "qs quickshell *draws the shell"
    "hyprlock hyprlock *the spare lock screen"       "hypridle hypridle locks and turns the screen off by itself"
    "gdbus glib2 *locks before sleep"                "notify-send libnotify *messages"
    "wl-copy wl-clipboard *copying"                  "cliphist cliphist clipboard history"
    "foot foot the terminal (or your own: ~/.config/momiji/hypr.lua)"
    "brightnessctl brightnessctl screen brightness"  "wpctl wireplumber sound keys"
    "grim grim screenshots"                          "slurp slurp choosing an area"
    "swappy swappy editing screenshots"              "hyprpicker hyprpicker colour picker"
    "gpu-screen-recorder gpu-screen-recorder screen recording" "jq jq screen recording"
    "hyprsunset hyprsunset night light"              "matugen matugen colours from the wallpaper"
    "qalc libqalculate the launcher's calculator"    "wtype wtype typing emoji"
    "powerprofilesctl power-profiles-daemon power profiles" "xdg-user-dir xdg-user-dirs your Pictures and Videos folders"
)
fonts=("Material Symbols Rounded|ttf-material-symbols-variable-git (AUR)|every icon: without it you see words instead"
       "JetBrainsMono Nerd Font|ttf-jetbrains-mono-nerd|the terminal"
       "Google Sans Flex|ttf-google-sans-flex-variable (AUR)|the shell's text (any font works: Settings > Look)"
       "Anurati|not packaged|the lock screen's day (docs/FEATURES.md, Lock screen)")

check() {
    missing=(); local must=false n prog pkg why f
    for n in "${needs[@]}"; do
        read -r prog pkg why <<< "$n"
        command -v "$prog" >/dev/null && continue
        missing+=("$pkg")
        if [ "${why:0:1}" = "*" ]; then must=true; echo "  needed    $pkg: ${why:1}"; else echo "  optional  $pkg: $why"; fi
    done
    for n in "${fonts[@]}"; do
        IFS='|' read -r f pkg why <<< "$n"
        # (not grep -q: closing the pipe early would make fc-list fail under pipefail)
        if command -v fc-list >/dev/null && [ -z "$(fc-list "$f" family)" ]; then
            echo "  font      $f: $why. Package: $pkg"
            case "$pkg" in *"(AUR)") aur+=("${pkg% (AUR)}") ;; "not packaged") ;; *) missing+=("$pkg") ;; esac
        fi
    done
    if command -v qs >/dev/null && timeout 5 qs -p "$repo/no-such-shell" 2>&1 | grep "without rebuilding" >/dev/null; then
        echo "  rebuild   Quickshell was built for another Qt version and may crash. Reinstall it (from the AUR: yay -S --rebuild quickshell-git)"
    fi
    [ -n "${missing[*]}${aur[*]}" ] || echo "  Everything is here."
    ! $must
}
aur=()

do_links() {    # do_links link|undo "from to"...
    local how=$1 pair from to backup; shift
    for pair in "$@"; do
        read -r from to <<< "$pair"
        from="$repo/$from"; backup="$to.before-momiji"
        if [ "$how" = undo ]; then
            if [ -L "$to" ] && [ "$(realpath -m "$to")" = "$from" ]; then
                rm "$to"
                if [ -e "$backup" ] || [ -L "$backup" ]; then mv "$backup" "$to"; echo "restored $to"; else echo "removed $to"; fi
            fi
            continue
        fi
        if [ "$(realpath -m "$to")" = "$from" ]; then echo "already linked: $to"; continue; fi
        if [ -L "$to" ] && [ ! -e "$to" ]; then rm "$to"; fi     # a link to nowhere, like a moved repo
        if [ -e "$to" ] || [ -L "$to" ]; then
            if [ -e "$backup" ] || [ -L "$backup" ]; then echo "skipped $to: $backup already exists"; continue; fi
            mv "$to" "$backup"; echo "kept your $to as $backup"
        fi
        mkdir -p "$(dirname "$to")"
        ln -s "$from" "$to"; echo "linked $to"
    done
}

# Bars and notification programs that start by themselves would run beside Momiji
others() {
    local u
    for u in $(systemctl --user list-unit-files --state=enabled --no-legend 2>/dev/null | awk '{print $1}' \
            | grep -E '^(waybar|swaync|dunst|mako|hyprpanel|ags|eww|noctalia.*|caelestia.*|quickshell.*|dms|hypridle|hyprpaper|swww.*)\.service$' || true); do
        echo "Note: $u starts at login and would run beside Momiji. To stop that: systemctl --user disable $u"
    done
}

case "${1:-}" in
    --undo)
        do_links undo "${core[@]}" "${extras[@]}"
        echo "Done. Log out and in again. Your Momiji settings are still in $c/momiji."; exit ;;
    --check) echo "Missing:"; check || exit 1; others; exit ;;
    --deps)
        echo "Missing:"; check || true
        [ -n "${missing[*]}${aur[*]}" ] || exit 0
        if ! command -v pacman >/dev/null; then echo "Install these with your system's package manager (the names above are Arch's)."; exit 1; fi
        # shellcheck disable=SC2207
        missing=($(printf '%s\n' "${missing[@]}" | sort -u))
        if [ -n "${missing[*]}" ]; then sudo pacman -S --needed "${missing[@]}"; fi
        if [ -n "${aur[*]}" ]; then
            helper="$(command -v yay || command -v paru || true)"
            if [ -n "$helper" ]; then "$helper" -S --needed "${aur[@]}"; else echo "From the AUR, by hand or with yay: ${aur[*]}"; fi
        fi
        exit ;;
    ""|--extras) ;;
    *) sed -n '2,7s/^# \?//p' "$0"; exit 1 ;;
esac

if ! command -v Hyprland >/dev/null; then echo "Momiji needs Hyprland. See: ./install.sh --check"; exit 1; fi
echo "Missing:"; check || { echo "Install what is marked needed first (./install.sh --deps)."; exit 1; }
# Never leave you with a desktop that can't start
if ! out="$(Hyprland --verify-config --config "$repo/hypr/hyprland.lua" 2>&1)"; then
    echo "$out" | tail -5
    echo "Your Hyprland can't read Momiji's config. It needs a version with Lua configs (made with 0.57)."; exit 1
fi
do_links link "${core[@]}"
if [ "${1:-}" = --extras ]; then do_links link "${extras[@]}"; fi
# Your own files, outside the repo. Never overwritten.
mkdir -p "$c/momiji"
for f in hypr keys extra; do [ -e "$c/momiji/$f.lua" ] || cp "$repo/examples/$f.lua" "$c/momiji/$f.lua"; done
# foot reads this before the shell has first written it
state="${XDG_STATE_HOME:-$HOME/.local/state}/momiji"
mkdir -p "$state"; [ -e "$state/foot-colors.ini" ] || : > "$state/foot-colors.ini"
others
echo
echo "Done. Log out, and log in to Hyprland. SUPER + / shows every key, SUPER + K the settings."
echo "Your own settings, keys and screens: $c/momiji/"
echo "Go back any time: $repo/install.sh --undo"
echo "If the screen is ever stuck: Ctrl+Alt+F3, log in, then $repo/rescue.sh"
