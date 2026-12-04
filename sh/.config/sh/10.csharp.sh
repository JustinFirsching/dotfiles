if [ -n "${DOTNET_ROOT:-}" ] && [ -d "${DOTNET_ROOT}" ]; then
    path_prepend "$DOTNET_ROOT"
elif [ -x "${HOME}/.dotnetup/dotnetup" ]; then
    eval "$("${HOME}/.dotnetup/dotnetup" env script)"
fi

if [ -n "${DOTNET_ROOT:-}" ] && [ -d "${DOTNET_ROOT}/tools" ]; then
    path_append "$DOTNET_ROOT/tools"
fi

if [ -d "${HOME}/.dotnet/tools" ]; then
    path_append "${HOME}/.dotnet/tools"
fi
