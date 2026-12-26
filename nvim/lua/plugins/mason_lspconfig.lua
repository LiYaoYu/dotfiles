return {
    'williamboman/mason-lspconfig.nvim',
    dependencies = {
        'neovim/nvim-lspconfig',
        'hrsh7th/cmp-nvim-lsp',
    },
    config = function()
        require('mason-lspconfig').setup {
            ensure_installed = {
                'bashls',
                'clangd',
                'jsonls',
                'rust_analyzer',
                'pyright',
                'ruff',
                'lua_ls'
            }
        }

        local capabilities = require('cmp_nvim_lsp').default_capabilities()

        local common_config = {
            capabilities = capabilities,
        }

        vim.lsp.config('bashls', common_config)
        vim.lsp.config('clangd', common_config)
        vim.lsp.config('jsonls', common_config)

        -- rust-analyzer with semantic tokens for syntax highlighting
        vim.lsp.config('rust_analyzer', vim.tbl_deep_extend('force', common_config, {
            settings = {
                ['rust-analyzer'] = {
                    -- enable semantic tokens for better syntax highlighting
                    semanticHighlighting = {
                        enable = true,
                    },
                    check = { command = 'clippy' },
                },
            },
        }))

        -- ruff sorts imports, so pyright does not
        vim.lsp.config('pyright', vim.tbl_deep_extend('force', common_config, {
            settings = { pyright = { disableOrganizeImports = true } },
        }))
        -- pyright already reports these, so hide ruff's copy in the editor
        vim.lsp.config('ruff', vim.tbl_deep_extend('force', common_config, {
            init_options = { settings = { lint = { ignore = {
                'F821', 'F822', 'PLE0117', 'PLE0118',
                'F701', 'F702', 'F704', 'F706', 'F622', 'PLE1142',
                'F631', 'W605', 'B015', 'B018', 'N805', 'PLE0643',
            } } } },
        }))

        -- lua LSP with specific settings
        vim.lsp.config('lua_ls', vim.tbl_deep_extend('force', common_config, {
            settings = {
                Lua = {
                    runtime = { version = 'LuaJIT' },
                    diagnostics = { globals = { 'vim' } },
                    workspace = {
                        library = vim.api.nvim_get_runtime_file('', true),
                        checkThirdParty = false,
                    },
                    telemetry = { enable = false },
                },
            },
        }))

        vim.lsp.enable({ 'bashls', 'clangd', 'jsonls', 'rust_analyzer', 'pyright', 'ruff', 'lua_ls' })
    end
}
