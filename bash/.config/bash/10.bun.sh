# Completion script installed by `bun completions`.
_bun_completion="/opt/homebrew/share/bash-completion/completions/bun.completion.bash"
if [ -r "$_bun_completion" ]; then
    source "$_bun_completion"
fi
unset _bun_completion
