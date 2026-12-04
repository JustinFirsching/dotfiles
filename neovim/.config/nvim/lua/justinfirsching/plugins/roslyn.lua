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
            settings = {
                projects = {
                    dotnet_enable_file_based_programs = false,
                },
            },
            handlers = {
                ["razor/provideDynamicFileInfo"] = function()
                    return vim.NIL
                end,
            },
        })
    end,
}
