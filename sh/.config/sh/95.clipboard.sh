# Cross-platform clipboard functions.
# ccopy reads stdin; cpaste writes stdout.

_clipboard_has() {
    while [ "$#" -gt 0 ]; do
        command -v "$1" >/dev/null 2>&1 || return 1
        shift
    done
}

_clipboard_backend() {
    if [ -n "${TMUX:-}" ] && _clipboard_has tmux; then
        printf '%s\n' tmux
        return
    fi

    case $(uname -s) in
        Darwin)
            _clipboard_has pbcopy pbpaste && {
                printf '%s\n' mac
                return
            }
            ;;
        Linux)
            if _clipboard_has powershell.exe &&
                { [ -n "${WSL_DISTRO_NAME:-}" ] ||
                    grep -qi microsoft /proc/version 2>/dev/null; }; then
                printf '%s\n' wsl
                return
            fi

            if [ -n "${WAYLAND_DISPLAY:-}" ] &&
                _clipboard_has wl-copy wl-paste; then
                printf '%s\n' wayland
                return
            fi

            if [ -n "${DISPLAY:-}" ]; then
                _clipboard_has xclip && {
                    printf '%s\n' xclip
                    return
                }
                _clipboard_has xsel && {
                    printf '%s\n' xsel
                    return
                }
            fi
            ;;
    esac
    return 0
}

_clipboard() {
    [ "$#" -eq 1 ] || {
        printf 'clipboard: expected copy or paste\n' >&2
        return 2
    }

    case "$(_clipboard_backend):$1" in
        mac:copy) pbcopy ;;
        mac:paste) pbpaste ;;
        wayland:copy) wl-copy --type text/plain ;;
        wayland:paste) wl-paste --type text ;;
        xclip:copy) xclip -selection clipboard -in ;;
        xclip:paste) xclip -selection clipboard -out ;;
        xsel:copy) xsel --clipboard --input ;;
        xsel:paste) xsel --clipboard --output ;;
        tmux:copy) tmux load-buffer - ;;
        tmux:paste) tmux save-buffer - ;;
        wsl:copy)
            powershell.exe -NoProfile -NonInteractive -Command '
                $ErrorActionPreference = "Stop"
                $utf8 = [Text.UTF8Encoding]::new($false, $true)
                $reader = [IO.StreamReader]::new([Console]::OpenStandardInput(), $utf8, $false)
                Set-Clipboard -Value ($reader.ReadToEnd())
            '
            ;;
        wsl:paste)
            powershell.exe -NoProfile -NonInteractive -Command '
                $ErrorActionPreference = "Stop"
                $bytes = [Text.Encoding]::UTF8.GetBytes([string](Get-Clipboard -Raw))
                [Console]::OpenStandardOutput().Write($bytes, 0, $bytes.Length)
            '
            ;;
        *)
            printf 'clipboard: no backend available\n' >&2
            return 1
            ;;
    esac
}

_clipboard_help() {
    [ "$#" -eq 1 ] || return 2

    case "$(_clipboard_backend):$1" in
        mac:copy) pbcopy --help ;;
        mac:paste) pbpaste --help ;;
        wayland:copy) wl-copy --help ;;
        wayland:paste) wl-paste --help ;;
        xclip:copy|xclip:paste) xclip --help ;;
        xsel:copy|xsel:paste) xsel --help ;;
        tmux:copy|tmux:paste) tmux -h ;;
        wsl:copy|wsl:paste) powershell.exe -Help ;;
        *) return 1 ;;
    esac
}

ccopy() {
    case "$#" in
        0) _clipboard copy ;;
        1)
            case "$1" in
                -h|--help)
                    printf 'Usage: ccopy [file ...]\nCopy stdin or one or more files to the clipboard.\n'
                    _clipboard_help copy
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
                    printf 'Usage: cpaste [file]\nWrite the clipboard to stdout or one file.\n'
                    _clipboard_help paste
                    ;;
                *) _clipboard paste > "$1" ;;
            esac
            ;;
        *)
            printf 'cpaste: expected at most one file\n' >&2
            return 2
            ;;
    esac
}
