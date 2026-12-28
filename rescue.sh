#!/usr/bin/env bash
# When the screen is stuck: press Ctrl+Alt+F3, log in, and run one of these.
#   ~/.local/share/momiji/rescue.sh          unlock the screen (you just proved who you are by logging in)
#   ~/.local/share/momiji/rescue.sh restart  start the shell again (a locked screen stays locked)
#   ~/.local/share/momiji/rescue.sh stop     stop the shell; ./try.sh then brings your own desktop back
# Then go back with Ctrl+Alt+F1 (or F2: the one your desktop is on).
repo="$(dirname "$(realpath "$0")")"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
shell_pids() { pgrep -u "$(id -u)" -f "^(qs|quickshell) .*-p $repo/shell\$"; }
desktop() {     # the graphical session's id
    for id in $(loginctl list-sessions --no-legend | awk -v u="$(id -un)" '$3 == u { print $1 }'); do
        [ "$(loginctl show-session "$id" -p Type --value)" = wayland ] && { echo "$id"; return; }
    done
}
back() { echo "Go back to the desktop: Ctrl+Alt+F$(loginctl show-session "$(desktop)" -p VTNr --value)"; }
start() { hyprctl -i 0 dispatch "hl.dsp.exec_cmd(\"$1\")" >/dev/null; }
stop_shell() {
    pids="$(shell_pids)"; [ -n "$pids" ] || return 1
    kill $pids; for _ in $(seq 30); do [ -n "$(shell_pids)" ] || return 0; sleep 0.1; done
    kill -9 $(shell_pids)
}
[ -n "$(desktop)" ] || { echo "No graphical session of yours is running."; exit 1; }
case "${1:-unlock}" in
    unlock)
        if [ -z "$(shell_pids)" ]; then echo "The shell isn't running. Try: $0 restart"; exit 1; fi
        loginctl unlock-session "$(desktop)"; sleep 1
        if [ "$(hyprctl -i 0 locked)" = true ]; then echo "Still locked. Try: $0 restart, then this again"; exit 1; fi
        echo "Unlocked."; back ;;
    restart)
        stop_shell; start "qs -n -p $repo/shell"; echo "The shell is starting again."; back ;;
    stop)
        stop_shell && echo "The shell is stopped." || echo "The shell isn't running."
        back ;;
    *) sed -n '2,6s/^# \?//p' "$0" ;;
esac
