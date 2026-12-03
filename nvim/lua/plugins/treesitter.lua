return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
        local ts = require("nvim-treesitter")
        ts.setup({})
        vim.treesitter.language.register("glsl", { "fs", "vs" })
        ts.install({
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
        })
    end
}
