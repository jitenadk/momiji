#!/usr/bin/env bash
# Momiji's installer. It never deletes your files: whatever it replaces is kept as *.before-momiji
#   ./install.sh            use Momiji. Copies it to ~/.local/share/momiji and links hypr and foot from there
#                           into ~/.config. You can delete this folder afterwards. Run it again to update
#   ./install.sh --extras   the same, plus the terminal: fish, its prompt (starship) and fastfetch
#   ./install.sh --link     for changing Momiji itself: use this folder instead of a copy (keep the folder!)
#   ./install.sh --check    only say what is missing on this computer
#   ./install.sh --deps     install the missing packages (Arch and its relatives; asks first)
#   ./install.sh --undo     put back what was there before
set -e
repo="$(dirname "$(realpath "$0")")"
c="${XDG_CONFIG_HOME:-$HOME/.config}"
home="${XDG_DATA_HOME:-$HOME/.local/share}/momiji"      # where Momiji is installed
case "$repo$c$home" in *" "*) echo "Put Momiji in a folder without spaces in its path (now: $repo)."; exit 1 ;; esac
state="${XDG_STATE_HOME:-$HOME/.local/state}/momiji"
how="" extras_on=false
for a in "$@"; do if [ "$a" = --extras ]; then extras_on=true; else how="$a"; fi; done
if [ -e "$state/extras" ]; then extras_on=true; fi
core=("hypr $c/hypr" "foot $c/foot")
extras=("fastfetch $c/fastfetch" "starship.toml $c/starship.toml" "fish/config.fish $c/fish/config.fish"
        "fish/functions/fish_greeting.fish $c/fish/functions/fish_greeting.fish")

# The packages file, for the groups you use. Sets missing (Arch) and aur; says what each is for
have() { case "$1" in font:*) ! command -v fc-list >/dev/null || [ -n "$(fc-list "${1#font:}" family)" ] ;; *) command -v "$1" >/dev/null ;; esac; }
check() {
    missing=(); aur=(); local must=false said=false prog pkg group why
    while IFS='|' read -r prog pkg group why; do
        prog="$(echo $prog)"; pkg="$(echo $pkg)"; group="$(echo $group)"; why="${why# }"
        case "$prog" in ""|"#"*) continue ;; esac
        if [ "$group" = extras ] && ! $extras_on; then continue; fi
        if have "$prog"; then continue; fi
        said=true
        [ "$group" = needed ] && must=true
        case "$pkg" in
            -) echo "  by hand   ${prog#font:}: $why"; continue ;;
            *"(AUR)") aur+=("${pkg% (AUR)}") ;;
            *) missing+=("$pkg") ;;
        esac
        printf '  %-9s %s: %s\n' "$group" "$pkg" "$why"
    done < "$repo/packages"
    if command -v qs >/dev/null && timeout 5 qs -p "$repo/no-such-shell" 2>&1 | grep "without rebuilding" >/dev/null; then
        said=true; echo "  rebuild   Quickshell was built for another Qt version and may crash. Reinstall it (from the AUR: yay -S --rebuild quickshell-git)"
    fi
    $said || echo "  nothing"
    ! $must
}

# Install packages, and remember which ones Momiji brought in, so an update only ever removes those
install_packages() {
    [ -n "${missing[*]}${aur[*]}" ] || return 0
    if ! command -v pacman >/dev/null; then echo "Install these with your system's package manager (the names above are Arch's)."; return 1; fi
    local p new=() helper ok=true
    for p in "${missing[@]}" "${aur[@]}"; do pacman -Qq "$p" >/dev/null 2>&1 || new+=("$p"); done
    if [ -n "${missing[*]}" ]; then sudo pacman -S --needed "${missing[@]}" || ok=false; fi
    if [ -n "${aur[*]}" ]; then
        helper="$(command -v yay || command -v paru || true)"
        if [ -n "$helper" ]; then "$helper" -S --needed "${aur[@]}" || ok=false
        else
            for p in "${aur[@]}"; do    # no AUR helper: build it the plain way
                local d; d="$(mktemp -d)"
                { git clone -q --depth 1 "https://aur.archlinux.org/$p.git" "$d/$p" && (cd "$d/$p" && makepkg -si); } \
                    || { ok=false; echo "Couldn't build $p. It needs: sudo pacman -S base-devel git"; }
                rm -rf "$d"
            done
        fi
    fi
    mkdir -p "$state"
    for p in "${new[@]}"; do
        if pacman -Qq "$p" >/dev/null 2>&1 && ! grep -qxF "$p" "$state/packages" 2>/dev/null; then echo "$p" >> "$state/packages"; fi
    done
    $ok
}

is_momiji() { [ -e "$1/shell/shell.qml" ] && [ -e "$1/rescue.sh" ]; }

# Is the link $1 one of ours? It points to $2 (like hypr) in some Momiji folder, maybe one deleted since
ours() {
    [ -L "$1" ] || return 1
    local to; to="$(readlink "$1")"
    [ "${to%/"$2"}" != "$to" ] || return 1
    to="${to%/"$2"}"
    [ "$to" = "$home" ] || is_momiji "$to" || { [ ! -e "$1" ] && [ "$(basename "$to")" = momiji ]; }
}

do_links() {    # do_links link|undo "from to"...
    local how=$1 pair from to backup; shift
    for pair in "$@"; do
        read -r from to <<< "$pair"
        backup="$to.before-momiji"
        if [ "$how" = undo ]; then
            if ours "$to" "$from"; then
                rm "$to"
                if [ -e "$backup" ] || [ -L "$backup" ]; then mv "$backup" "$to"; echo "restored $to"; else echo "removed $to"; fi
            fi
            continue
        fi
        if [ "$(readlink "$to")" = "$home/$from" ]; then echo "already linked: $to"; continue; fi
        if ours "$to" "$from"; then rm "$to"; fi                 # from an older install
        # An update never moves your own files away
        if [ "$how" = refresh ] && { [ -e "$to" ] || [ -L "$to" ]; }; then echo "left your own $to"; continue; fi
        if [ -L "$to" ] && [ ! -e "$to" ]; then rm "$to"; fi     # a link to nowhere
        if [ -e "$to" ] || [ -L "$to" ]; then
            if [ -e "$backup" ] || [ -L "$backup" ]; then echo "skipped $to: $backup already exists"; continue; fi
            mv "$to" "$backup"; echo "kept your $to as $backup"
        fi
        mkdir -p "$(dirname "$to")"
        ln -s "$home/$from" "$to"; echo "linked $to"
    done
}

# Put Momiji in $home: a copy, or (--link) a link to this folder. The version before is kept beside it.
put() {
    if ! [ -L "$home" ] && [ "$repo" = "$(realpath -m "$home")" ]; then return; fi    # run from the installed one
    if [ -e "$home" ] && ! [ -L "$home" ] && ! is_momiji "$home"; then
        echo "$home exists and isn't Momiji. Move it away first."; exit 1
    fi
    mkdir -p "$(dirname "$home")"
    if [ "$1" = --link ]; then
        if [ -L "$home" ]; then rm "$home"; elif [ -e "$home" ]; then rm -rf "$home.previous"; mv "$home" "$home.previous"; fi
        ln -s "$repo" "$home"; echo "using $repo itself: keep this folder"; return
    fi
    rm -rf "$home.new"; mkdir "$home.new"
    git -C "$repo" rev-parse HEAD > "$home.new/.commit" 2>/dev/null || true      # which version this is
    tar -C "$repo" --exclude=./.git --exclude=./.commit -cf - . | tar -C "$home.new" -xf -
    if [ -L "$home" ]; then rm "$home"; elif [ -e "$home" ]; then rm -rf "$home.previous"; mv "$home" "$home.previous"; fi
    mv "$home.new" "$home"; echo "installed in $home"
}

# Links to something a newer version no longer has: remove them, and put back what was there before
stale() {
    local l
    find "$c" -maxdepth 4 -type l -lname "$home/*" 2>/dev/null | while read -r l; do
        [ -e "$l" ] && continue
        rm "$l"; echo "removed $l (not part of Momiji any more)"
        if [ -e "$l.before-momiji" ]; then mv "$l.before-momiji" "$l"; echo "restored $l"; fi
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

case "$how" in
    --undo)
        do_links undo "${core[@]}" "${extras[@]}"; rm -f "$state/extras"
        if [ "$(readlink "$HOME/.local/bin/momiji")" = "$home/bin/momiji" ]; then rm "$HOME/.local/bin/momiji"; fi
        echo "Done. Log out and in again. Then you can delete $home; your Momiji settings are still in $c/momiji."
        if [ -s "$state/packages" ]; then echo "Packages Momiji installed, if you don't need them: sudo pacman -Rs $(tr '\n' ' ' < "$state/packages")"; fi
        exit ;;
    --check) echo "Missing:"; check || exit 1; others; exit ;;
    --deps) echo "Missing:"; check || true; install_packages; exit ;;
    ""|--link|--refresh) ;;
    *) sed -n '2,/^set -e/{/^#/s/^# \?//p}' "$0"; exit 1 ;;
esac

if ! command -v Hyprland >/dev/null; then echo "Momiji needs Hyprland. Run: ./install.sh --deps"; exit 1; fi
echo "Missing:"; check || { echo "Install what is marked needed first: ./install.sh --deps"; exit 1; }
# Never leave you with a desktop that can't start
if ! out="$(Hyprland --verify-config --config "$repo/hypr/hyprland.lua" 2>&1)"; then
    echo "$out" | tail -5
    echo "Your Hyprland can't read Momiji's config. It needs a version with Lua configs (made with 0.57)."; exit 1
fi
put "$how"
if [ "$how" = --refresh ]; then how=refresh; else how=link; fi
do_links $how "${core[@]}"
if $extras_on; then mkdir -p "$state"; : > "$state/extras"; do_links $how "${extras[@]}"; fi
stale
# The momiji command
if [ "$(readlink "$HOME/.local/bin/momiji")" != "$home/bin/momiji" ]; then
    if [ -e "$HOME/.local/bin/momiji" ]; then echo "skipped the momiji command: ~/.local/bin/momiji is something else"
    else mkdir -p "$HOME/.local/bin"; ln -sfn "$home/bin/momiji" "$HOME/.local/bin/momiji"; fi
fi
# Your own files, outside the repo. Never overwritten.
mkdir -p "$c/momiji"
for f in hypr keys extra; do [ -e "$c/momiji/$f.lua" ] || cp "$repo/examples/$f.lua" "$c/momiji/$f.lua"; done
# foot reads this before the shell has first written it
mkdir -p "$state"; [ -e "$state/foot-colors.ini" ] || : > "$state/foot-colors.ini"
others
echo
# An update while Momiji runs: show it at once
if qs -p "$home/shell" ipc call lock isLocked >/dev/null 2>&1; then
    hyprctl reload >/dev/null || true
    qs -p "$home/shell" ipc call shell restart >/dev/null 2>&1 || true
    echo "Done. Momiji $(cat "$home/VERSION") is running. If something is wrong: momiji --rollback"; exit
fi
echo "Done. Log out, and log in to Hyprland. SUPER + / shows every key, SUPER + K the settings."
echo "Your own settings, keys and screens: $c/momiji/"
echo "Update: momiji --update      Everything else: momiji --help"
echo "If the screen is ever stuck: Ctrl+Alt+F3, log in, then $home/rescue.sh"
