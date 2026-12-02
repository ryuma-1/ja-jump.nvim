local M = {}

local config = { backend = 'hop' }

---@param opts? { backend?: 'hop'|'flash' }
function M.setup(opts)
    config = vim.tbl_extend('force', config, opts or {})
    if config.backend ~= 'hop' and config.backend ~= 'flash' then
        error(("ja-jump: backend must be 'hop' or 'flash', got %s"):format(vim.inspect(config.backend)))
    end
end

---@param opts? { forward?: boolean, current_line_only?: boolean }
function M.jump(opts)
    opts = vim.tbl_extend('force', { forward = true, current_line_only = false }, opts or {})
    require('ja-jump.' .. config.backend).jump(opts)
end

return M
