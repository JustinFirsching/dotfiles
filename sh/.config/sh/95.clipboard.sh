# Cross-platform clipboard functions.
# ccopy reads stdin; cpaste writes stdout.

_clipboard_has() {
    while [ "$#" -gt 0 ]; do
        command -v "$1" >/dev/null 2>&1 || return 1
        shift
    done
}

_clipboard_backend() {
    case $(uname -s) in
        Darwin)
            _clipboard_has pbcopy pbpaste && {
                echo mac
                return
            }
            ;;
        Linux)
            if _clipboard_has win32yank.exe &&
                { [ -n "${WSL_DISTRO_NAME:-}" ] ||
                    grep -qi microsoft /proc/version 2>/dev/null; }; then
                echo wsl
                return
            fi

            if [ -n "${WAYLAND_DISPLAY:-}" ] &&
                _clipboard_has wl-copy wl-paste; then
                echo wayland
                return
            fi

            if [ -n "${DISPLAY:-}" ]; then
                _clipboard_has xclip && {
                    echo xclip
                    return
                }
                _clipboard_has xsel && {
                    echo xsel
                    return
                }
            fi
            ;;
    esac

    if [ -n "${TMUX:-}" ] && _clipboard_has tmux; then
        echo tmux
    fi
}

_clipboard() {
    [ "$#" -eq 1 ] || {
        echo 'clipboard: expected copy or paste' >&2
        return 2
    }

    case "$(_clipboard_backend):$1" in
        mac:copy) pbcopy ;;
        mac:paste) pbpaste ;;
        wayland:copy) wl-copy ;;
        wayland:paste) wl-paste ;;
        xclip:copy) xclip -selection clipboard -in ;;
        xclip:paste) xclip -selection clipboard -out ;;
        xsel:copy) xsel --clipboard --input ;;
        xsel:paste) xsel --clipboard --output ;;
        tmux:copy) tmux load-buffer - ;;
        tmux:paste) tmux save-buffer - ;;
        wsl:copy) win32yank.exe -i ;;
        wsl:paste) win32yank.exe -o ;;
        *)
            echo 'clipboard: no backend available' >&2
            return 1
            ;;
    esac
}

ccopy() {
    case "$#" in
        0) _clipboard copy ;;
        1)
            case "$1" in
                -h|--help)
                    echo 'Usage: ccopy [file ...]'
                    echo 'Copy stdin or one or more files to the clipboard.'
                    ;;
                *) cat "$1" | _clipboard copy ;;
            esac
            ;;
        *) cat "$@" | _clipboard copy ;;
    esac
}

cpaste() {
    case "$#" in
        0) _clipboard paste ;;
        1)
            case "$1" in
                -h|--help)
                    echo 'Usage: cpaste [file]'
                    echo 'Write the clipboard to stdout or one file.'
                    ;;
                *) _clipboard paste > "$1" ;;
            esac
            ;;
        *)
            echo 'cpaste: expected at most one file' >&2
            return 2
            ;;
    esac
}
