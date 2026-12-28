# What a new terminal says (fastfetch/config.jsonc). Small windows and terminals inside editors stay quiet
function fish_greeting
    type -q fastfetch; and test "$COLUMNS" -ge 60 -a "$LINES" -ge 16; and fastfetch
end
