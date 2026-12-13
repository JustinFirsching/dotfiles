# Completion script installed by `bun completions`.
_bun_completion="${BUN_INSTALL:-$HOME/.bun}/_bun"
if [[ -s "$_bun_completion" ]]; then
    source "$_bun_completion"
fi
unset _bun_completion
