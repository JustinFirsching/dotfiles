#!/bin/sh

if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

if [ -d /opt/homebrew/bin ]; then
    path_prepend "/opt/homebrew/bin"
fi

if [ -d /opt/homebrew/sbin ]; then
    path_prepend "/opt/homebrew/sbin"
fi

apply_homebrew_gnubin_paths() {
    if [ -n "${ZSH_VERSION:-}" ]; then
        setopt localoptions nonomatch
    fi
    for __gnubin in /opt/homebrew/opt/*/libexec/gnubin; do
        if [ -d "$__gnubin" ]; then
            "$1" "$__gnubin"
        fi
    done
    unset __gnubin
}

apply_homebrew_gnubin_paths path_prepend

with_build_path() (
    apply_homebrew_gnubin_paths path_remove
    "$@"
)

brew() {
    with_build_path command brew "$@"
}

if [ -d /opt/homebrew/opt/python/libexec/bin ]; then
    path_prepend "/opt/homebrew/opt/python/libexec/bin"
fi
