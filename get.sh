#!/usr/bin/env bash
# Install Momiji with one line:
#   curl -fsSL https://raw.githubusercontent.com/jitenadk/momiji/main/get.sh | bash
# With  | bash -s -- --extras  the terminal too (fish, its prompt, a welcome). It downloads Momiji, installs the packages it
# needs (pacman asks first), and keeps your old configs as *.before-momiji. Later: momiji --update
set -e
main() {
    local source="${MOMIJI_SOURCE:-https://github.com/jitenadk/momiji}" src="${XDG_CACHE_HOME:-$HOME/.cache}/momiji/repo"
    if [ "$(id -u)" = 0 ]; then echo "Run this as yourself, not as root."; exit 1; fi
    if ! command -v git >/dev/null; then
        if command -v pacman >/dev/null; then sudo pacman -S --needed git; else echo "Install git first."; exit 1; fi
    fi
    echo "Downloading Momiji..."
    rm -rf "$src"; mkdir -p "$(dirname "$src")"
    git clone -q --branch main "$source" "$src"
    "$src/install.sh" --deps "$@" || echo "Some packages are not installed. Going on with what is there."
    echo; "$src/install.sh" "$@"
}
# Piped into bash, the questions pacman asks must come from the keyboard, not from the pipe
if ! [ -t 0 ] && (: < /dev/tty) 2>/dev/null; then main "$@" < /dev/tty; else main "$@"; fi
