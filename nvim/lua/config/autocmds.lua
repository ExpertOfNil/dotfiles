local augroup = vim.api.nvim_create_augroup
local mygroup = augroup('heavymetalgeek', {})

local autocmd = vim.api.nvim_create_autocmd
local yank_group = augroup('HighlightYank', {})

function R(name)
    require("plenary.reload").reload_module(name)
end

autocmd('TextYankPost', {
    group = yank_group,
    pattern = '*',
    callback = function()
        vim.highlight.on_yank({
            higroup = 'IncSearch',
            timeout = 40,
        })
    end,
})

autocmd({ "BufWritePre" }, {
    group = mygroup,
    pattern = "*",
    callback = function()
        local pos = vim.api.nvim_win_get_cursor(0) -- save cursor
        vim.cmd([[%s/\s\+$//e]])                   -- strip trailing whitespace
        pcall(vim.api.nvim_win_set_cursor, 0, pos) -- restore cursor
    end,
})

autocmd('LspAttach', {
    group = mygroup,
    callback = function(e)
        local opts = { buffer = e.buf }

        local client = vim.lsp.get_client_by_id(e.data.client_id)
        if client then
            vim.notify(client.name .. ' attached to buffer ' .. e.buf, vim.log.levels.INFO)
        end
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
        vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
        vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
        vim.keymap.set("n", "<leader>vws", vim.lsp.buf.workspace_symbol, opts)
        vim.keymap.set("n", "<leader>vd", vim.diagnostic.open_float, opts)
        vim.keymap.set("n", "[d", vim.diagnostic.goto_next, opts)
        vim.keymap.set("n", "]d", vim.diagnostic.goto_prev, opts)
        vim.keymap.set("n", "<leader>vca", vim.lsp.buf.code_action, opts)
        vim.keymap.set("n", "<leader>vrn", vim.lsp.buf.rename, opts)
        vim.keymap.set("i", "<C-h>", vim.lsp.buf.signature_help, opts)
    end
})

autocmd({ "BufNewFile", "BufRead" }, {
    pattern = "*.wgsl",
    callback = function()
        vim.bo.filetype = "wgsl"
    end,
})

vim.api.nvim_create_user_command('Gitk', function(opts)
    local cmd = 'git log --graph --oneline --decorate'
    if opts.args == '--all' then
        cmd = cmd .. ' --all'
    elseif opts.args ~= '' then
        cmd = cmd .. ' ' .. opts.args
    end
    vim.cmd('vertical terminal ' .. cmd)
end, { nargs = '*' })

autocmd("FileType", {
    group = mygroup,
    callback = function(args)
        local ok = pcall(vim.treesitter.start, args.buf)
        if ok then
            vim.bo[args.buf].indentexpr =
                "v:lua.require'nvim-treesitter'.indentexpr()"
        end
    end,
})

autocmd("FileType", {
    group = mygroup,
    pattern = "markdown",
    callback = function(args)
        vim.bo[args.buf].syntax = "markdown"
    end,
})
