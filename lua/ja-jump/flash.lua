local M = {}

local active_mode -- ja-jump のジャンプ中の search.mode．それ以外の flash の動作には触れない

-- flash は「打ち足すと候補が残る文字」をラベルから外すが，判定はバッファ上の直後の文字でしかしない．
-- ローマ字は直後が日本語なので判定できず，続きの入力がラベル扱いされる．
-- また元の判定はバッファ全体を何度も検索するので，migemo の巨大な正規表現だと t/T で秒単位かかる．
-- ja-jump のジャンプ中は「その文字を打ち足したら画面内に候補が残るか」を直接調べる判定に差し替える
-- shortcut: flash の内部関数 Labeler.skip を上書きしている．flash 更新で壊れたらここを見直す
local patched = false
local function patch_labeler()
    if patched then return end
    patched = true
    local Labeler = require('flash.labeler')
    local orig_skip = Labeler.skip
    function Labeler:skip(win, labels)
        if not active_mode then return orig_skip(self, win, labels) end
        local str = self.state.pattern()
        if str == '' then return {} end
        return vim.api.nvim_win_call(win, function()
            local range = ('\\%%>%dl\\%%<%dl'):format(vim.fn.line('w0') - 1, vim.fn.line('w$') + 1)
            local ok, ret = pcall(vim.tbl_filter, function(l)
                return vim.fn.search(range .. active_mode(str .. l), 'cnw') == 0
            end, labels)
            -- 打ちかけの正規表現などで search が失敗したら，元の実装と同じく全ラベルを外す
            return ok and ret or {}
        end)
    end
end

---@param opts { forward: boolean, current_line_only: boolean }
function M.jump(opts)
    patch_labeler()
    local pattern = require('ja-jump.pattern')
    local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    active_mode = function(str)
        -- カーソル位置そのものは候補にしない (flash は検索中にカーソルを動かすので \%# は使えない)
        local pat = ('\\%%(\\%%%dl\\%%%dc\\)\\@!'):format(row, col + 1) .. pattern.get(str)
        return opts.current_line_only and ('\\%' .. row .. 'l' .. pat) or pat
    end
    local ok, err = pcall(require('flash').jump, {
        search = { forward = opts.forward, wrap = false, multi_window = false, mode = active_mode },
        -- 後ろ向きは組み込みの F/T と同じく exclusive (dFx でカーソル位置の文字を消さない)
        jump = { autojump = true, inclusive = opts.forward },
    })
    active_mode = nil
    if not ok then error(err, 0) end
end

return M
