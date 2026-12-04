local map_key = require("justinfirsching.utils").map_key
local buf = vim.api.nvim_get_current_buf()

map_key("n", "<leader>md", require("justinfirsching.mdrender"), { buffer = buf, desc = "Open Markdown in mdrender" })
