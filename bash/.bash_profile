trap 'printf "\033]0;%s\007" "${BASH_COMMAND//[^[:print:]]/}"' DEBUG

# Login shells don't read .bashrc unless it is sourced explicitly.
case $- in
    *i*) [[ -f "$HOME/.bashrc" ]] && source "$HOME/.bashrc" ;;
esac
