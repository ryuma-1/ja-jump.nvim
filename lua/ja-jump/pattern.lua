local M = {}

local dict

--- 入力文字列を、日本語にもマッチする Vim の正規表現に変換する
---@param str string
---@return string
function M.get(str)
    if str:match('^%l%l+$') then
        -- kensaku は未インストール・denops 未起動・deno 無しだと失敗か '' になるので，その時は literal に落とす
        local ok, q = pcall(vim.fn['kensaku#query'], str)
        if ok and q ~= '' then return q end
    end
    if not str:match('^%l$') then return '\\V' .. str:gsub('\\', '\\\\') end
    -- shortcut: clever-f の内部関数から辞書を借りている．clever-f 更新で壊れたら辞書を同梱せず別の入手元を探す
    dict = dict or vim.fn['clever_f#migemo#utf8#load_dict']()
    -- clever-f と同じく，辞書の単語マッチを先頭1文字に絞る
    return '\\m\\%(' .. dict[str] .. '\\&\\%(' .. str .. '\\|\\A\\)\\)'
end

return M
