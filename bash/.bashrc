#!/bin/bash

case $- in
    *i*) ;;
    *) return ;;
esac

# Load shared and Bash-specific fragments by prefix; Bash-specific wins ties.
for _dotfiles_prefix in {00..99}; do
    for _dotfiles_config in \
        "$HOME/.config/sh/${_dotfiles_prefix}".*.sh \
        "$HOME/.config/bash/${_dotfiles_prefix}".*.sh
    do
        [ -f "$_dotfiles_config" ] || continue
        source "$_dotfiles_config"
    done
done
unset _dotfiles_config _dotfiles_prefix

if command -v maybe_start_tmux_loop >/dev/null 2>&1; then
    maybe_start_tmux_loop
fi
