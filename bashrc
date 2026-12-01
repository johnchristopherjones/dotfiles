# ~/.bashrc: interactive bash, set up to match zsh/zshrc.

export PATH="$HOME/.dotfiles/bin:$HOME/.local/bin:$PATH"

# Everything below is for interactive shells only; scp and friends must see no output.
[[ $- != *i* ]] && return

shopt -s checkwinsize histappend
HISTCONTROL=ignorespace

# mise first: on Linux it provides starship, eza, fzf and zoxide below.
command -v mise >/dev/null && eval "$(mise activate bash)"
command -v starship >/dev/null && eval "$(starship init bash)"
command -v fzf >/dev/null && eval "$(fzf --bash)"
command -v zoxide >/dev/null && eval "$(zoxide init --cmd cd bash)"

if command -v eza >/dev/null; then
    alias ls="eza"
    alias ll="eza -l"
    alias la="eza -a"
    alias lla="eza -la"
    alias tree="eza -T"
fi

alias e='emacsclient -t'
alias ec='emacsclient -c'
export GPG_TTY=$(tty)
