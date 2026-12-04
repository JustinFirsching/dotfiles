return function()
    local file = vim.api.nvim_buf_get_name(0)
    if vim.fn.filereadable(file) == 0 then
        vim.notify("Save this Markdown file before opening it in mdrender", vim.log.levels.WARN)
        return
    elseif vim.fn.executable("mdrender") == 0 then
        vim.notify("mdrender is not on PATH", vim.log.levels.ERROR)
        return
    end

    local job = vim.fn.jobstart({ "mdrender", "open", "--fallback-root", vim.fn.getcwd(), "--", file }, {
        on_exit = function(_, code)
            if code ~= 0 and vim.v.exiting == vim.NIL then
                vim.notify("mdrender exited with status " .. code, vim.log.levels.ERROR)
            end
        end,
    })
    if job <= 0 then
        vim.notify("Could not start mdrender", vim.log.levels.ERROR)
    end
end
