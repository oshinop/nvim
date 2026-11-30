return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",

        config = function()
            local ts = require("nvim-treesitter")

            ts.setup()

            local parsers = {
                "bash",
                "c",
                "c_sharp",
                "cpp",
                "css",
                "diff",
                "gitcommit",
                "html",
                "javascript",
                "json",
                "latex",
                "lua",
                "markdown",
                "markdown_inline",
                "python",
                "query",
                "regex",
                "rust",
                "scss",
                "svelte",
                "toml",
                "tsx",
                "typescript",
                "vim",
                "vimdoc",
                "vue",
                "yaml",
            }

            -- Async install. No-op for already installed parsers.
            ts.install(parsers)

            vim.api.nvim_create_autocmd("FileType", {
                callback = function(args)
                    if not pcall(vim.treesitter.start, args.buf) then
                        return
                    end
                    local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
                    if lang and vim.treesitter.query.get(lang, "indents") then
                        vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                    end
                end,
            })
        end,
    },

    {
        "windwp/nvim-ts-autotag",
        lazy = false,
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        opts = {
            opts = {
                enable_close = true,
                enable_rename = true,
                enable_close_on_slash = true,
            },
        },
    },

    {
        "RRethy/nvim-treesitter-endwise",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
    },
}
