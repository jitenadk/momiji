#!/usr/bin/env bash
# Try Momiji inside your running Hyprland, without installing anything.
# It stops the bar, shell and notification program you have now, and puts Momiji's keys over yours.
# Ctrl+C brings everything back. If the screen is stuck, from another tty: ./rescue.sh stop
repo="$(dirname "$(realpath "$0")")"
if [ -z "$HYPRLAND_INSTANCE_SIGNATURE" ]; then echo "Run this inside Hyprland."; exit 1; fi
if [ "$(hyprctl eval 'return 1' 2>&1)" != ok ]; then
    echo "Your Hyprland uses the old config format (hyprland.conf), so Momiji's keys can't be added while it runs."
    echo "The shell will still start: use the mouse, or run  qs -p $repo/shell ipc call panel toggle launcher"
    echo "./install.sh gives you everything (and --undo goes back)."
fi

# Other shells, bars, notification programs and wallpapers running now. Each is kept as
# "unit:name" (a systemd service) or its full command, to start again afterwards.
again=()
stop_others() {
    local pid name unit cmd arg
    for pid in $(pgrep -u "$(id -u)" -x 'qs|quickshell|\.quickshell-wra.*|waybar|noctalia|ags|agsv1|gjs|eww|hyprpanel|ironbar|swaync|dunst|mako|hyprpaper|swww-daemon|awww-daemon|swaybg|mpvpaper|wpaperd'); do
        name="$(cat "/proc/$pid/comm" 2>/dev/null)" || continue
        cmd=""; while IFS= read -r -d '' arg; do cmd+="$(printf '%q ' "$arg")"; done < "/proc/$pid/cmdline"
        case "$cmd" in *"$repo/shell"*) continue ;; esac                    # Momiji itself
        # Only what draws on this desktop, not on another one you may have open
        tr '\0' '\n' < "/proc/$pid/environ" 2>/dev/null | grep -qxF "WAYLAND_DISPLAY=$WAYLAND_DISPLAY" || continue
        # gjs runs many things; only AGS and HyprPanel are shells
        if [ "$name" = gjs ]; then case "$cmd" in *ags*|*hyprpanel*) ;; *) continue ;; esac; fi
        unit="$(sed -n 's|.*/\([^/]*\.service\)$|\1|p' "/proc/$pid/cgroup" | head -1)"
        case "$unit" in ""|user@*|session*|app-*|run-*|wayland-*) unit="" ;; esac
        if [ -n "$unit" ]; then
            systemctl --user stop "$unit" 2>/dev/null && again+=("unit:$unit") && echo "Paused $unit"
        else
            kill "$pid" 2>/dev/null && again+=("$cmd") && echo "Paused $name"
        fi
    done
}
restore() {
    trap - EXIT
    # Stopped while the screen was locked: hyprlock takes the lock over, so you can still get in
    if [ "$(hyprctl locked)" = true ]; then setsid -f "$repo/hypr/scripts/spare-lock.sh" >/dev/null 2>&1; fi
    hyprctl reload >/dev/null          # your own keys again
    local a
    for a in "${again[@]}"; do
        case "$a" in unit:*) systemctl --user start "${a#unit:}" ;; *) setsid -f bash -c "exec $a" >/dev/null 2>&1 ;; esac
    done
    echo "Your own desktop is back."
}
trap restore EXIT
trap 'exit 130' INT TERM HUP
stop_others
hyprctl eval "dofile('$repo/hypr/shellbinds.lua')" >/dev/null
echo "This is Momiji. SUPER + / shows every key. Press Ctrl+C here to go back."
qs -n -p "$repo/shell"     # -n: not if it is already running
