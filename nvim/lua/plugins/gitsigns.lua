return {
    'lewis6991/gitsigns.nvim',
    opts = {
        signs = {
            add          = { text = '' },
            change       = { text = '' },
            delete       = { text = '' },
            topdelete    = { text = '' },
            changedelete = { text = '' },
            untracked    = { text = '' },
        },
        signs_staged_enable = false,
        numhl = false,
        linehl = false,
        word_diff = false,
        current_line_blame = false,
        on_attach = function(bufnr)
            local gs = require('gitsigns')
            local function map(mode, l, r, desc)
                vim.keymap.set(mode, l, r, { buffer = bufnr, silent = true, desc = desc })
            end
            map('v', 'a', function()
                gs.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })
            end, 'Toggle stage/unstage selected hunks')
        end,
    },
}
