-- 自动切换输入法：离开 insert 模式切回英文，进入 insert 模式恢复之前的输入法。
--
-- 依赖 fcitx5（命令 fcitx5-remote），配合 rime 输入法使用。
-- 常用命令：
--   fcitx5-remote -n          # 查看当前输入法名
--   fcitx5-remote -s <名字>   # 切换到指定输入法
--   fcitx5-remote             # 状态码：0=已关闭 1=英文 2=中文
--
-- 注意：FocusGained / FocusLost 需要终端支持 focus 事件；
--       tmux 用户需在 tmux.conf 中加 `set -g focus-events on`。

local M = {}

-- 英文输入法与中文输入法在 fcitx5 中的名字（请用 `fcitx5-remote -n` 核对）
local english_im = "keyboard-us" -- 普通模式下固定使用
local fallback_im = "rime"        -- 第一次进入 insert 模式（无历史）时默认使用

-- 是否在失去焦点时也切回英文（默认关闭，避免影响别的应用）
local switch_on_focus_lost = false

local saved_im = nil      -- 离开 insert 模式前保存的输入法
local in_insert = false   -- 当前是否处于 insert / replace 模式
local current_im = nil    -- 缓存的当前输入法，供状态栏显示（避免每次刷新都跑子进程）

local function set_im(im)
    if not im or im == "" then
        return
    end
    -- 传入 list 时不经过 shell，直接执行；fcitx5-remote 是 dbus 调用，阻塞时间极短
    vim.fn.system({ "fcitx5-remote", "-s", im })
    current_im = im
end

local function get_im()
    if vim.fn.executable("fcitx5-remote") == 0 then
        return nil
    end
    local out = vim.fn.system({ "fcitx5-remote", "-n" })
    if vim.v.shell_error == 0 then
        return vim.trim(out)
    end
    return nil
end

local function switch_to_english()
    set_im(english_im)
end

local function restore_insert_im()
    set_im(saved_im or fallback_im)
end

-- 按当前模式校正输入法：insert 模式恢复中文，其它模式切英文
local function apply_im_by_mode()
    if in_insert then
        restore_insert_im()
    else
        switch_to_english()
    end
end

-- 读取实际输入法并更新缓存；变化时刷新状态栏
local function refresh_current_im()
    local im = get_im()
    if im and im ~= current_im then
        current_im = im
        vim.cmd("redrawstatus")
    end
end

-- 供状态栏读取的接口（直接返回缓存，开销极小）
function M.get_current_im()
    return current_im
end

-- 判断当前是否为中文（非英文即视为中文，适配 rime / keyboard-us 二选一）
function M.is_chinese()
    return current_im ~= nil and current_im ~= english_im
end

function M.setup(opts)
    opts = opts or {}
    english_im = opts.english_im or english_im
    fallback_im = opts.fallback_im or fallback_im
    if opts.switch_on_focus_lost ~= nil then
        switch_on_focus_lost = opts.switch_on_focus_lost
    end

    local augroup = vim.api.nvim_create_augroup("AutoSwitchInputMethod", { clear = true })

    vim.api.nvim_create_autocmd("InsertLeave", {
        group = augroup,
        callback = function()
            in_insert = false
            saved_im = get_im() -- 记住当前输入法（可能是 rime，也可能是手动切到的英文）
            switch_to_english() -- 普通模式下切英文，方便敲命令
        end,
    })

    vim.api.nvim_create_autocmd("InsertEnter", {
        group = augroup,
        callback = function()
            in_insert = true
            restore_insert_im()
        end,
    })

    -- 切回 Neovim 时按模式校正输入法（解决切到别的应用再切回来时输入法跑偏的问题）
    vim.api.nvim_create_autocmd("FocusGained", {
        group = augroup,
        callback = apply_im_by_mode,
    })

    -- 可选：失去焦点时也切回英文，避免把中文「带」到别的应用
    if switch_on_focus_lost then
        vim.api.nvim_create_autocmd("FocusLost", {
            group = augroup,
            callback = switch_to_english,
        })
    end

    -- 定时同步实际输入法（捕获用户手动切换），供状态栏显示
    local poll_interval = opts.poll_interval or 500
    refresh_current_im() -- 启动时立即同步一次
    local timer = vim.uv.new_timer()
    timer:start(poll_interval, poll_interval, vim.schedule_wrap(refresh_current_im))
end

return M
