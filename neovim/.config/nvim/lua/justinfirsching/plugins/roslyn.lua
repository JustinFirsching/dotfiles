return {
    "seblyng/roslyn.nvim",
    dependencies = {
        "mason-org/mason.nvim",
    },
    opts = {
        filewatching = "roslyn",
        lock_target = true,
    },
    init = function()
        vim.lsp.config("roslyn", {
            handlers = {
                ["razor/provideDynamicFileInfo"] = function()
                    return vim.NIL
                end,
            },
        })
    end,
}
