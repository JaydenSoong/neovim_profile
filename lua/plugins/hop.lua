-- 快速跳转插件
return {
    "smoka7/hop.nvim",
    opts = {
        hint_position = 3
    },
    keys = {
        {"<leader>hp", "<Cmd>HopWord<CR>", desc = "hop word", silent = true },
    },
}
