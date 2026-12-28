# The fish shell. Your own additions go in ~/.config/fish/local.fish: it loads last, and updates
# never touch it.
status is-interactive; or exit

# Tools that hook into fish, if you have them: the prompt, a cd that learns, per-folder settings
type -q starship; and starship init fish | source
type -q zoxide; and zoxide init fish | source          # z name: jump to a folder you use
type -q direnv; and direnv hook fish | source

# Files. eza shows the names in colour and everything around them in quiet grey
if type -q eza
    set -q EZA_COLORS; or set -gx EZA_COLORS (string join : {ur,uw,ux,ue,gr,gw,gx,tr,tw,tx,uu,un,gu,gn,da,xx}=90 {sn,sb}=37)
    alias ls 'eza --icons=auto --group-directories-first'
    alias ll 'ls --long --no-user --time-style=relative'
    alias la 'll --all'
    alias lt 'ls --tree --level=2'
end

# Short git: type it, press space, and it becomes the full command
for pair in 'gs status --short --branch' 'gd diff' 'ga add' 'gc commit' 'gl log --oneline --graph -20' \
        'gp push' 'gpl pull' 'gsw switch' 'gb branch'
    set -l words (string split -m 1 ' ' $pair)
    abbr --add $words[1] git $words[2]
end
type -q lazygit; and abbr --add lg lazygit

# update: everything on this computer
for manager in 'yay -Syu' 'paru -Syu' 'sudo pacman -Syu' 'sudo dnf upgrade' 'sudo zypper dup'
    set -l program (string replace 'sudo ' '' $manager | string split -f 1 ' ')
    if type -q $program
        alias update $manager
        break
    end
end

# reshell: start Momiji again
alias reshell 'qs -p ~/.local/share/momiji/shell ipc call shell restart'

test -f ~/.config/fish/local.fish; and source ~/.config/fish/local.fish
