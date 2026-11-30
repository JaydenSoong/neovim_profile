-- 当前输入法组件：读取 input-method 模块的缓存，显示「中 / 英」
local function im_component()
    local im = require("core.input-method")
    if im.is_chinese() then
        return "中"
    end
    return "英"
end

local im_component_color = function()
    local im = require("core.input-method")
    if im.is_chinese() then
        return { fg = "#ff9e64" } -- 橙色：中文
    end
    return { fg = "#7aa2f7" } -- 蓝色：英文
end

return {
    "nvim-lualine/lualine.nvim",
    dependencies = {
        "nvim-tree/nvim-web-devicons",
    },
    event = "VeryLazy",
    opts = {
        options = {
            theme = "auto",
            component_separators = { left = "", right = "" },
            section_separators = { left = "", right = "" },
        },
        extensions = { "nvim-tree" },
        sections = {
            lualine_b = { "branch", "diff" },
            lualine_x = {
                { im_component, color = im_component_color },
                "filesize",
                "encoding",
                "filetype",
            },
        },
    },
}

