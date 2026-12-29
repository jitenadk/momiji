#!/usr/bin/env bash
# Lock the screen with the shell's lock screen. hyprlock is only for when the shell isn't
# running, or doesn't answer for two seconds and the screen is still open.
shell="$(realpath "$(dirname "$(realpath "$0")")/../../shell")"
running() { pgrep -u "$(id -u)" -f "^(qs|quickshell) .*-p $shell( |\$)" >/dev/null; }
for _ in 1 2 3 4 5 6 7 8 9 10; do
    qs -p "$shell" ipc call lock lock >/dev/null 2>&1 && exit
    running || break
    sleep 0.2
done
if running && [ "$(hyprctl locked)" = true ]; then exit; fi
pidof hyprlock >/dev/null || exec "$(dirname "$(realpath "$0")")/spare-lock.sh"
