#!/usr/bin/env bash
# Momiji's installer. It never deletes your files: whatever it replaces is kept as *.before-momiji
#   ./install.sh            use Momiji. Copies it to ~/.local/share/momiji, and makes small config files of your
#                           own in ~/.config that load it. Updates replace the first and never touch the second
#   ./install.sh --extras   the same, plus the terminal: fish, its prompt, and the falling leaf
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
# Your own config files, each made once from examples/: file, where it goes, and what is kept as *.before-momiji
core=("hyprland.lua $c/hypr/hyprland.lua $c/hypr" "foot.ini $c/foot/foot.ini $c/foot")
extras=("config.fish $c/fish/config.fish $c/fish/config.fish")
# With --extras the first time, these step aside so Momiji's prompt and welcome show. Make them again and yours are used
aside=("$c/starship.toml" "$c/fish/functions/fish_greeting.fish")
first=false; [ -e "$state/extras" ] || first=true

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

# Older versions linked these places into Momiji's folder. Is $1 such a link?
old_link() {
    [ -L "$1" ] || return 1
    case "$(readlink "$1")" in "$home"/*) return 0 ;; esac
    is_momiji "$(readlink "$1" | sed -E 's,/(hypr|foot|starship\.toml|fish/.*)$,,')"
}
exists() { [ -e "$1" ] || [ -L "$1" ]; }
loads_momiji() { [ -f "$1" ] && grep -qF "/momiji" "$1"; }

keep_aside() {      # move $1 to $1.before-momiji
    if exists "$1.before-momiji"; then
        echo "Can't keep your $1: $1.before-momiji already exists. Move one of them away, then run this again."; exit 1
    fi
    mv "$1" "$1.before-momiji"; echo "kept your $1 as $1.before-momiji"
}

make_yours() {      # make_yours install|refresh "file to whole"...
    local how=$1 set file to whole; shift
    for set in "$@"; do
        read -r file to whole <<< "$set"
        if old_link "$whole"; then rm "$whole"
        elif loads_momiji "$to"; then echo "yours, not changed: $to"; continue
        elif exists "$whole"; then
            if [ "$how" = refresh ]; then echo "left your own $whole"; continue; fi     # an update never moves your files
            keep_aside "$whole"
        fi
        mkdir -p "$(dirname "$to")"
        sed "s,~/.local/share/momiji,$home,g; s,os.getenv(\"HOME\") .. \"/.local/share/momiji\",\"$home\"," "$repo/examples/$file" > "$to"
        echo "made $to (yours to edit)"
    done
}

undo_yours() {
    local set file to whole
    for set in "$@"; do
        read -r file to whole <<< "$set"
        if old_link "$whole"; then rm "$whole"
        elif loads_momiji "$to"; then
            # Yours may have changes: never deleted, only moved
            local n=""; while exists "$whole.from-momiji$n"; do n=$((n + 1)); done
            mv "$whole" "$whole.from-momiji$n"; echo "kept $whole as $whole.from-momiji$n"
        fi
        put_back "$whole"
    done
}
put_back() { if exists "$1.before-momiji" && ! exists "$1"; then mv "$1.before-momiji" "$1"; echo "restored $1"; fi; }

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
        undo_yours "${core[@]}" "${extras[@]}"; rm -f "$state/extras"
        for f in "${aside[@]}"; do if old_link "$f"; then rm "$f"; fi; put_back "$f"; done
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
if [ "$how" = --refresh ]; then how=refresh; else how=install; fi
make_yours $how "${core[@]}"
if $extras_on; then
    for f in "${aside[@]}"; do if old_link "$f"; then rm "$f"; elif $first && [ $how = install ] && exists "$f"; then keep_aside "$f"; fi; done
    make_yours $how "${extras[@]}"; mkdir -p "$state"; : > "$state/extras"
fi
# The momiji command
if [ "$(readlink "$HOME/.local/bin/momiji")" != "$home/bin/momiji" ]; then
    if [ -e "$HOME/.local/bin/momiji" ]; then echo "skipped the momiji command: ~/.local/bin/momiji is something else"
    else mkdir -p "$HOME/.local/bin"; ln -sfn "$home/bin/momiji" "$HOME/.local/bin/momiji"; fi
fi
# Your Hyprland values and keys. Never overwritten.
mkdir -p "$c/momiji"
for f in hypr keys; do [ -e "$c/momiji/$f.lua" ] || cp "$repo/examples/$f.lua" "$c/momiji/$f.lua"; done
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
echo "Yours to edit: $c/hypr/hyprland.lua, $c/foot/foot.ini, and your settings and keys in $c/momiji/"
echo "Update: momiji --update      Everything else: momiji --help"
echo "If the screen is ever stuck: Ctrl+Alt+F3, log in, then $home/rescue.sh"
