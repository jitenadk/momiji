#!/usr/bin/env bash
# Lock the screen: the shell's lock screen, or hyprlock if the shell isn't running
qs -p "$(realpath "$(dirname "$(realpath "$0")")/../../shell")" ipc call lock lock || pidof hyprlock || exec hyprlock
