path_prepend() {
    __prepend_entry=${1%/}
    [ -n "${__prepend_entry:-}" ] || return

    case ":${PATH:-}:" in
        *":$__prepend_entry:"*) path_remove "$__prepend_entry" ;;
    esac

    PATH="${__prepend_entry}${PATH:+:${PATH}}"
    unset __prepend_entry
    export PATH
}

path_append() {
    __append_entry=${1%/}
    [ -n "${__append_entry:-}" ] || return

    case ":${PATH:-}:" in
        *":$__append_entry:"*) path_remove "$__append_entry" ;;
    esac

    PATH="${PATH:+${PATH}:}${__append_entry}"
    unset __append_entry
    export PATH
}

path_remove() {
    __remove_entry=${1%/}
    [ -n "${__remove_entry:-}" ] || return

    # Split PATH into one entry per line.
    # Remove exact, non-regex matches for the requested entry.
    # Join the remaining entries back into a colon-separated PATH.
    PATH=$(printf "%s\n" "${PATH:-}" | tr ":" "\n" |
        grep -Fvx -e "$__remove_entry" -e "$__remove_entry/" |
        command paste -s -d ":" -)
    unset __remove_entry
    export PATH
}

path_replace() {
    __old=${1%/}
    __new=${2%/}
    [ -n "${__old:-}" ] && [ -n "${__new:-}" ] || return
    [ "$__old" != "$__new" ] || return

    # Split PATH into exact entries, replace exact matches, and rejoin.
    PATH=$(printf "%s\n" "${PATH:-}" | tr ":" "\n" |
        awk -v old="$__old" -v new="$__new" '
            $0 == old { print new; next }
            { print }
        ' |
        command paste -s -d ":" -)
    unset __old __new
    export PATH
}
