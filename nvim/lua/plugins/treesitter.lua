local parsers = {
    "bash",
    "c",
    "cpp",
    "cmake",
    "glsl",
    "html",
    "javascript",
    "json",
    "lua",
    "markdown",
    "markdown_inline",
    "odin",
    "proto",
    "python",
    "query",
    "rust",
    "vim",
    "zig",
    "wgsl",
}

return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
        local treesitter = require("nvim-treesitter")
        treesitter.setup({})
        vim.treesitter.language.register("glsl", { "fs", "vs" })
        treesitter.install(parsers)

        vim.opt.foldmethod = "expr"
        vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
        vim.opt.foldenable = true
        vim.opt.foldlevel = 99
        vim.opt.foldlevelstart = 99
    end,
}
