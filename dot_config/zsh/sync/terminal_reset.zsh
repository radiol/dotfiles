# ---------------------------------------------------------
# Reset terminal keyboard protocols before each prompt
# ---------------------------------------------------------
# Remote apps (e.g. nvim over ssh) enable the kitty keyboard protocol or
# xterm modifyOtherKeys. If the connection drops, they never restore it, and
# the terminal keeps sending keys like Ctrl+D as "\e[100;5u". The leading ESC
# then switches zle's vi keymap into normal mode.
_reset_terminal_keyboard_protocol() {
    [[ -t 1 ]] || return 0
    # kitty keyboard protocol: pop all pushed flags (empties the stack)
    printf '\e[<99u'
    # xterm modifyOtherKeys: back to default
    printf '\e[>4m'
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _reset_terminal_keyboard_protocol
