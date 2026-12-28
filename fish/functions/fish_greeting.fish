# What a new terminal says: the falling leaf (terminal/hello in Momiji's folder). It stays quiet in small windows
function fish_greeting
    set -l data ~/.local/share; set -q XDG_DATA_HOME; and set data $XDG_DATA_HOME
    test -x $data/momiji/terminal/hello; and $data/momiji/terminal/hello
end
