#!/usr/bin/env bash
# hyprlock, the spare lock screen: with your ~/.config/hypr/hyprlock.conf if you made one, else Momiji's
own="${XDG_CONFIG_HOME:-$HOME/.config}/hypr/hyprlock.conf"
[ -e "$own" ] || own="$(dirname "$(realpath "$0")")/../hyprlock.conf"
exec hyprlock -c "$own"
