# Momiji's fish config. Your ~/.config/fish/config.fish loads it, and what you write there wins.
status is-interactive; or return
set -g momiji_home (path dirname (path dirname (path resolve (status filename))))
set -l config ~/.config; set -q XDG_CONFIG_HOME; and set config $XDG_CONFIG_HOME

# What a new terminal says: the falling leaf. Your own: a fish_greeting function in your config.fish or functions folder
if not test -e $config/fish/functions/fish_greeting.fish
    function fish_greeting
        test -x $momiji_home/terminal/hello; and $momiji_home/terminal/hello
    end
end

# Tools that hook into fish, if you have them: the prompt, a cd that learns, per-folder settings
if type -q starship
    # Your ~/.config/starship.toml if you made one, else Momiji's
    if test -e $config/starship.toml
        string match -q '*/momiji/starship.toml' -- "$STARSHIP_CONFIG"; and set -e STARSHIP_CONFIG
    else if not set -q STARSHIP_CONFIG
        set -gx STARSHIP_CONFIG $momiji_home/starship.toml
    end
    starship init fish | source
end
if type -q zoxide               # cd also jumps: cd mus goes to ~/Music once you've been there. cdi picks from a list
    zoxide init fish --cmd cd | source
    alias z cd
end
type -q direnv; and direnv hook fish | source

# What you type, in the theme's colours: blue is the accent, bright black the quiet grey
set -g fish_color_command blue
set -g fish_color_keyword red
set -g fish_color_param normal
set -g fish_color_option magenta
set -g fish_color_quote green
set -g fish_color_redirection yellow
set -g fish_color_end yellow
set -g fish_color_operator yellow
set -g fish_color_escape yellow
set -g fish_color_error red
set -g fish_color_comment brblack --italics
set -g fish_color_autosuggestion brblack
set -g fish_color_valid_path cyan
set -g fish_color_selection --reverse
set -g fish_color_search_match --background=black
set -g fish_pager_color_prefix blue --bold
set -g fish_pager_color_completion normal
set -g fish_pager_color_description brblack
set -g fish_pager_color_progress brblack
set -g fish_pager_color_selected_background --background=black
# The same colours in other tools
set -q FZF_DEFAULT_OPTS; or set -gx FZF_DEFAULT_OPTS '--layout=reverse --height=50% --info=inline-right --pointer=❯ --prompt="❯ " --color=16,fg+:-1,bg+:0,hl:4,hl+:4,info:8,prompt:4,pointer:4,marker:2,border:8,header:8'
set -q BAT_THEME; or set -gx BAT_THEME ansi

# Files. One colour for each letter of the permissions: r green, w yellow, x red; a folder's d is blue, a link's l cyan
if type -q eza
    set -gx EZA_COLORS (string join : {ur,gr,tr}=32 {uw,gw,tw}=33 {ux,ue,gx,tx}=31 {su,sf}='1;35' xa=90 xx=90 \
        di='1;34' ln=36 or=31 ex='1;32' {sn,sb}=36 {uu,gu}=35 {uR,gR}='1;31' {un,gn}=33 da=34 hd='1;37' \
        bu=33 sc=33 im=35 vi=35 mu=36 lo=36 do=32 co=31 cr='1;32' tm=90 cm=90 ga=32 gm=33 gd=31 gv=36 gi=90 gc='1;31')
    # Permissions, size, owner, date, name; then where a link leads (→), or the drive that is mounted there (󰋊)
    function ls --wraps eza --description 'List files'
        if isatty stdout
            set -l home (string escape --style=regex -- $HOME)
            command eza --long --mounts --icons=always --color=always --group-directories-first $argv \
                | string replace -r '\e\[(31|90)m->\e\[0m ((?:\e\[[0-9;]*m)*)' \e'[$1m→'\e'[0m $2' \
                | string replace -r "(→\e\[0m (?:\e\[[0-9;]*m)*)$home(?=/|\e|\$)" '$1~' \
                | string replace -r '\e\[0m \[(\S*[/:]\S*) \((\S+)\)\]$' \e'[0m '\e'[90m󰋊 $1 $2'\e'[0m' \
                | string replace -r '\e\[0m \[(\S+) \((\S+)\)\]$' \e'[0m'       # /proc and such aren't drives
            return $pipestatus[1]
        end
        command ls $argv     # into a pipe or file: the plain one, only names
    end
    alias la 'ls --all'                                                                         # hidden ones too
    alias ll 'ls --all --header --git'                                                          # and git, with a header
    alias lla ll
    alias l 'eza --icons=auto --group-directories-first'                                        # only names, side by side
    alias lt 'eza --tree --level=2 --icons=auto --group-directories-first'                      # as a tree
end

# drives: every drive, how full it is, and where it's mounted (nothing there: not mounted)
function drives --description 'Drives and where they are mounted'
    lsblk -e 7 -o NAME,LABEL,SIZE,FSUSE%,FSTYPE,MOUNTPOINTS $argv | string match -rv '^zram'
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
alias reshell "qs -p $momiji_home/shell ipc call shell restart"

# Where older versions kept your additions. Still read
test -f $config/fish/local.fish; and source $config/fish/local.fish
