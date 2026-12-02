-- 使い方: nvim --headless -u NONE -l tests/run.lua
-- 依存プラグインは $JA_JUMP_DEPS(デフォルトは lazy.nvim のインストール先)から読み込む
local deps = vim.env.JA_JUMP_DEPS or vim.fn.stdpath('data') .. '/lazy'
vim.g.clever_f_not_overwrites_standard_mappings = 1
vim.opt.rtp:prepend(vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':h:h'))
for _, p in ipairs({ 'hop.nvim', 'flash.nvim', 'clever-f.vim' }) do
    vim.opt.rtp:append(deps .. '/' .. p)
end
vim.cmd('runtime! plugin/**/*.vim plugin/**/*.lua')
require('hop').setup()
require('flash').setup({ modes = { char = { enabled = false } } })

local ja = require('ja-jump')
for _, k in ipairs({ { 'f', true, true }, { 'F', false, true }, { 't', true, false }, { 'T', false, false } }) do
    vim.keymap.set({ 'n', 'x', 'o' }, k[1], function() ja.jump({ forward = k[2], current_line_only = k[3] }) end)
end

local failed = 0
local function check(backend, line, cursor_col, keys, want_line, want_col)
    ja.setup({ backend = backend })
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { line })
    vim.api.nvim_win_set_cursor(0, { 1, cursor_col })
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), 'xt', false)
    local got_line = vim.api.nvim_get_current_line()
    local got_col = vim.api.nvim_win_get_cursor(0)[2]
    local ok = got_line == want_line and (want_col == nil or got_col == want_col)
    if not ok then failed = failed + 1 end
    io.write(('%s %-5s %-8s line=%q col=%d\n'):format(ok and 'ok  ' or 'FAIL', backend, keys, got_line, got_col))
end

for _, b in ipairs({ 'hop', 'flash' }) do
    -- 「あいう かきく」の「か」は 10 バイト目。fk は「か」「き」「く」で、最初のラベルが一番近い「か」
    check(b, 'あいう かきく', 0, 'fka', 'あいう かきく', 10)
    -- 演算子と組み合わせても日本語が途中で切れない
    check(b, 'あいう かきく', 0, 'dfka', 'きく', 0)
    -- 英小文字以外はそのまま検索する
    check(b, 'a.b.c', 0, 'f.a', 'a.b.c', 1)
    -- Esc で何もしない
    check(b, 'あいう かきく', 0, 'dfk<Esc>', 'あいう かきく', 0)
end

local ok = pcall(ja.setup, { backend = 'nope' })
if ok then failed = failed + 1 end
io.write((ok and 'FAIL' or 'ok  ') .. ' invalid backend rejected\n')

os.exit(failed == 0 and 0 or 1)
