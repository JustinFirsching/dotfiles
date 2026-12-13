export EDITOR=nvim
export TERMINAL=st
case "$(uname -s)" in
    Darwin) export BROWSER=open ;;
    Linux) export BROWSER=xdg-open ;;
esac
export GPG_TTY=$TTY
export JAVA_HOME=${JAVA_HOME:-/usr/lib/jvm/default-runtime}
