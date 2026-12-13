# Shared autostart helper. Call after the shell's regular config has loaded.
maybe_start_tmux_loop() {
    if [ "${TERM_PROGRAM:-}" = "vscode" ] || [ -n "${REX_BLOCK:-}" ]; then
        return 0
    fi

    . tmux-loop
}
