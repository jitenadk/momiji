# The fish shell. Your own additions go in ~/.config/fish/local.fish: it loads last, and updates
# never touch it.
status is-interactive; or exit

# Tools that hook into fish, if you have them: the prompt, a cd that learns, per-folder settings
if type -q starship
    starship init fish | source
    # Once a command runs, its prompt shrinks to a small arrow and the time, so the page stays calm
    function starship_transient_prompt_func; set_color brblack; printf '❯ '; set_color normal; end
    function starship_transient_rprompt_func; set_color brblack; date +%H:%M; set_color normal; end
    enable_transience
end
type -q zoxide; and zoxide init fish | source          # z name: jump to a folder you use
type -q direnv; and direnv hook fish | source

# What you type, in the theme's colours: blue is the accent, bright black the quiet grey
set -g fish_color_command blue
set -g fish_color_keyword magenta
set -g fish_color_param normal
set -g fish_color_option cyan
set -g fish_color_quote green
set -g fish_color_redirection yellow
set -g fish_color_end yellow
set -g fish_color_operator yellow
set -g fish_color_escape yellow
set -g fish_color_error red
set -g fish_color_comment brblack --italics
set -g fish_color_autosuggestion brblack
set -g fish_color_valid_path --underline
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
