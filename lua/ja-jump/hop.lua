local M = {}

---@param opts { forward: boolean, current_line_only: boolean }
function M.jump(opts)
    local hop = require('hop')
    local directions = require('hop.hint').HintDirection
    local ok, c = pcall(vim.fn.getcharstr)
    if not ok or c == '\27' then return end
    local before = vim.api.nvim_win_get_cursor(0)
    hop.hint_patterns({
        direction = opts.forward and directions.AFTER_CURSOR or directions.BEFORE_CURSOR,
        current_line_only = opts.current_line_only,
    }, require('ja-jump.pattern').get(c))
    -- hop は operator-pending で終端を 1 バイト右にずらすので，日本語だと文字の途中で切れる．文字末尾の次へ補正
    local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    if vim.api.nvim_get_mode().mode == 'no' and opts.forward and (row ~= before[1] or col ~= before[2]) then
        local line = vim.api.nvim_get_current_line()
        if col <= #line then vim.api.nvim_win_set_cursor(0, { row, col + vim.str_utf_end(line, col) }) end
    end
end

return M
