#!/usr/bin/env sh

if command -v direnv >/dev/null 2>&1; then
    export DIRENV_LOG_FORMAT=""

    if [ -n "${BASH_VERSION:-}" ]; then
        eval "$(direnv hook bash)"
    elif [ -n "${ZSH_VERSION:-}" ]; then
        eval "$(direnv hook zsh)"
    fi
fi
