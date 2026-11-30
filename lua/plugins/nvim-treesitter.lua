-- 代码高亮插件
return {
    "nvim-treesitter/nvim-treesitter",
    main = "nvim-treesitter.configs",
    branch = "master", -- 详见本系列的附录
    event = "VeryLazy",
    opts = {
        ensure_installed = { "lua", "toml", "css", "json", "javascript", "html", "bash", "markdown", "vue" },
        highlight = { enable = true }
    },
}

