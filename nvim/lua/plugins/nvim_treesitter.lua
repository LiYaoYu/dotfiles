return {
    'nvim-treesitter/nvim-treesitter',
    build = ':TSUpdate',
    config = function()
        require('nvim-treesitter.configs').setup {
            -- specify parsers to prevent runtime installation delays
            ensure_installed = {
                'lua', 'python', 'rust', 'c', 'cpp', 'bash', 'json', 'yaml',
                'markdown', 'markdown_inline', 'html', 'css', 'javascript',
                'typescript', 'vim', 'vimdoc', 'query'
            },

            highlight = {
                enable = true,
                -- disable vim regex highlighting for better performance
                additional_vim_regex_highlighting = false,
                -- treesitter highlighting makes opening .rs files slow;
                -- use LSP semantic tokens for Rust instead
                disable = { "rust" },
            },
            auto_install = false,

            -- disable resource-intensive features
            incremental_selection = { enable = false },
            indent = { enable = false },
        }
    end
}
