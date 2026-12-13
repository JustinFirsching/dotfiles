# The following lines were added by compinstall

zstyle ':completion:*' completer _complete _ignored _approximate
zstyle :compinstall filename "$HOME/.zshrc"

autoload -Uz compinit bashcompinit
compinit
bashcompinit
# End of lines added by compinstall
if [[ -f ~/.zprofile ]]; then
    . ~/.zprofile
fi

# Load shared and zsh-specific fragments by prefix; zsh-specific wins ties.
for _dotfiles_prefix in {00..99}; do
    for _dotfiles_config in \
        "$HOME/.config/sh/${_dotfiles_prefix}".*.sh(N-.) \
        "$HOME/.config/zsh/${_dotfiles_prefix}".*.zsh(N-.)
    do
        source "$_dotfiles_config"
    done
done
unset _dotfiles_config _dotfiles_prefix

if command -v maybe_start_tmux_loop >/dev/null 2>&1; then
    maybe_start_tmux_loop
fi
