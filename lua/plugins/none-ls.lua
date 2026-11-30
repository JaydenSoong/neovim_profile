-- 格式化插件
return {
    "nvimtools/none-ls.nvim",
    dependencies = {
        "nvim-lua/plenary.nvim"
    },
    event = "User MasonLoaded",
    config = function ()
        local registry = require("mason-registry")
        local function install(name)
            local success, package = pcall(registry.get_package, name)
            if success and not package:is_installed() then
                package:install()
            end
        end
        install("stylua")
        install("prettier")
        local null_ls = require("null-ls")
        null_ls.setup({
            sources = {
                null_ls.builtins.formatting.stylua
            }
        })
    end,
    keys = {
        {
            "<leader>lf",
            function ()
                vim.lsp.buf.format()
            end,
        }
    },
}
