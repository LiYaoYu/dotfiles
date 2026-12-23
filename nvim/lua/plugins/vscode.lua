return {
    'Mofiqul/vscode.nvim',

    -- Make sure vscode.nvim is loaded as highest priority
    priority = 1000,

    config = function()
        local colors = require('vscode.colors').get_colors()

        require('vscode').setup {
            -- enable italic comment
            italic_comments = true,

            -- disable nvim-tree background color
            disable_nvimtree_bg = true,

            -- transparent editor background
            transparent = true,

            -- override colors (see ./lua/vscode/colors.lua)
            color_overrides = {
                d_black_20 = '#323232', -- popup menu background
                d_black_30 = '#202020', -- cursor line / column
            },
        }

        require('vscode').load()

        -- UI highlights
        vim.api.nvim_set_hl(0, 'ModeMsg', { bg = 'NONE', ctermbg = 'NONE' })
        vim.api.nvim_set_hl(0, 'MoreMsg', { bg = 'NONE', ctermbg = 'NONE' })

        -- custom highlights
        vim.api.nvim_set_hl(0, 'Whitespace',  { fg = '#ff8282' })
        vim.api.nvim_set_hl(0, 'ColumnGuide', { fg = '#303030', ctermfg = 236 })

        -- diff mode highlights
        vim.api.nvim_set_hl(0, 'DiffLeftLine',  { bg = '#26171c' })
        vim.api.nvim_set_hl(0, 'DiffLeftText',  { bg = '#782d2d' })
        vim.api.nvim_set_hl(0, 'DiffRightLine', { bg = '#13261d' })
        vim.api.nvim_set_hl(0, 'DiffRightText', { bg = '#206036' })

        -- plugin highlights
        vim.api.nvim_set_hl(0, 'NormalFloat',    { bg = 'none' })
        vim.api.nvim_set_hl(0, 'BufferLineFill', { bg = 'none' })
        vim.api.nvim_set_hl(0, 'FloatBorder',    { fg = '#606060', bg = 'none' })
    end
}
