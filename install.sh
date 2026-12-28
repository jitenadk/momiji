#!/usr/bin/env bash
# ./install.sh          use these dotfiles (anything they replace is kept)
# ./install.sh --undo   put back what was there before
set -e
repo="$(dirname "$(realpath "$0")")"
c="${XDG_CONFIG_HOME:-$HOME/.config}"
# what in the repo  ->  where it goes
links=(
    "hypr                          $c/hypr"
    "foot                          $c/foot"
    "fastfetch                     $c/fastfetch"
    "fish/config.fish              $c/fish/config.fish"
    "fish/functions/fish_greeting.fish $c/fish/functions/fish_greeting.fish"
)
undo=false; [ "$1" = --undo ] && undo=true

for pair in "${links[@]}"; do
    read -r from to <<< "$pair"
    from="$repo/$from"; backup="$to.before-dotfiles"
    if $undo; then
        if [ -L "$to" ] && [ "$(realpath -m "$to")" = "$from" ]; then
            rm "$to"
            [ -e "$backup" ] || [ -L "$backup" ] && mv "$backup" "$to"
            echo "restored $to"
        fi
        continue
    fi
    if [ "$(realpath -m "$to")" = "$from" ]; then echo "already linked: $to"; continue; fi
    if [ -e "$to" ] || [ -L "$to" ]; then
        if [ -e "$backup" ] || [ -L "$backup" ]; then echo "skipped $to: $backup already exists"; continue; fi
        mv "$to" "$backup"
    fi
    mkdir -p "$(dirname "$to")"
    ln -s "$from" "$to"
    echo "linked $to"
done

if $undo; then echo "Done. Log out and in again."; exit; fi
# foot reads this before the shell has first written it
state="${XDG_STATE_HOME:-$HOME/.local/state}/myshell"
mkdir -p "$state"; [ -e "$state/foot-colors.ini" ] || : > "$state/foot-colors.ini"
missing=()
for p in qs hyprctl hyprlock hypridle hyprsunset hyprpicker matugen cliphist wl-copy wtype grim slurp swappy qalc \
    brightnessctl powerprofilesctl notify-send gdbus foot fish wpctl; do command -v "$p" >/dev/null || missing+=("$p"); done
[ ${#missing[@]} -eq 0 ] || echo "Not installed (what uses them won't work): ${missing[*]}"
if timeout 5 qs -p "$repo/no-such-shell" 2>&1 | grep -q "without rebuilding"; then
    echo "Quickshell was built for another Qt version and may crash. Rebuild it first (from the AUR: yay -S --rebuild quickshell-git)."
fi
echo "Done. Log out and in again to start it. Undo with: $0 --undo"
echo "If the screen is ever stuck: Ctrl+Alt+F3, log in, then $repo/rescue.sh"
echo "Don't run 'caelestia update' while this is installed: it would write into this repo."
