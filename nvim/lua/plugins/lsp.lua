return {
    "neovim/nvim-lspconfig",
    dependencies = {
        -- LSP Support
        "williamboman/mason.nvim",
        "williamboman/mason-lspconfig.nvim",
        -- Autocompletion
        "hrsh7th/nvim-cmp",
        "hrsh7th/cmp-buffer",
        "hrsh7th/cmp-path",
        "hrsh7th/cmp-nvim-lsp",
        "hrsh7th/cmp-nvim-lua",
        -- Snippets
        "L3MON4D3/LuaSnip",
        "rafamadriz/friendly-snippets",
        "rust-lang/rust.vim",
    },
    config = function()
        print('running lsp config...')
        local luasnip = require('luasnip')
        local cmp = require('cmp')
        local cmp_lsp = require('cmp_nvim_lsp')
        local cmp_select = { behavior = cmp.SelectBehavior.Select }
        local capabilities = vim.tbl_deep_extend(
            "force",
            {},
            vim.lsp.protocol.make_client_capabilities(),
            cmp_lsp.default_capabilities()
        )

        require('mason').setup({})
        require('mason-lspconfig').setup({
            ensure_installed = {
                "lua_ls",
                "clangd",
                "rust_analyzer",
                "zls",
                "ols",
                "wgsl_analyzer",
                "denols",
            },
            handlers = {
                function(server_name) end,
            }
        })

        local on_attach = function(client, bufnr)
            vim.notify(client.name .. ' attached to buffer ' .. bufnr, vim.log.levels.INFO)
        end

        -- lua_ls
        vim.lsp.config("lua_ls", {
            capabilities = capabilities,
            settings = {
                Lua = {
                    diagnostics = {
                        globals = { 'vim' }
                    }
                }
            },
            root_markers = { ".luarc.json", "luarc.jsonc", ".git", "lua", "init.lua" },
        })
        vim.lsp.enable("lua_ls")

        -- rust_analyzer
        vim.lsp.config("rust_analyzer", {
            capabilities = capabilities,
            on_attach = on_attach,
            settings = {
                ["rust-analyzer"] = {
                    checkOnSave = true,
                    check = { command = "clippy" },
                }
            }
        })
        vim.lsp.enable("rust_analyzer")

        -- clangd
        vim.lsp.config("clangd", {
            capabilities = capabilities,
            on_attach = on_attach,
            cmd = {
                "clangd",
                "--clang-tidy",
            },
        })
        vim.lsp.enable("clangd")

        -- ols
        vim.lsp.config("ols", {
            capabilities = capabilities,
            on_attach = on_attach,
        })
        vim.lsp.enable("ols")

        -- zls
        vim.lsp.config("zls", {
            capabilities = capabilities,
            on_attach = on_attach,
        })
        vim.lsp.enable("zls")

        -- wgsl_analyzer
        vim.lsp.config("wgsl_analyzer", {
            capabilities = capabilities,
            on_attach = on_attach,
            cmd = {
                "wgsl-analyzer",
            },
        })
        vim.lsp.enable("wgsl_analyzer")

        -- denols
        vim.lsp.config("denols", {
            capabilities = capabilities,
            on_attach = on_attach,
            init_options = {
                enable = true,
                lint = true,
                unstable = true,
            },
            root_markers = { "deno.json", "deno.jsonc", ".git" },
            suggest = {
                imports = {
                    hosts = {
                        ["https://deno.land"] = true,
                        ["https://jsr.io"] = true,
                        ["https://esm.sh"] = true,
                    },
                },
            },
        })
        vim.lsp.enable("denols")

        cmp.setup({
            mapping = cmp.mapping.preset.insert({
                ['<C-p>'] = cmp.mapping.select_prev_item(cmp_select),
                ['<C-n>'] = cmp.mapping.select_next_item(cmp_select),
                ['<Tab>'] = cmp.mapping.confirm({
                    behavior = cmp.ConfirmBehavior.Insert,
                    select = true,
                }),
                ['<CR>'] = cmp.mapping.abort(),
                ['<C-Space>'] = cmp.mapping.complete(),
            }),
            sources = cmp.config.sources({
                { name = 'nvim_lsp' },
                { name = 'luasnip' },
            }, {
                { name = 'buffer' },
                { name = 'path' },
            }),
            snippet = {
                expand = function(args)
                    luasnip.lsp_expand(args.body)
                end,
            },
        })

        vim.diagnostic.config({
            virtual_text = true,
            float = {

                focusable = false,
                style = "minimal",
                border = "rounded",
                source = "always",
                header = "",
                prefix = "",
            },
        })
    end
}
