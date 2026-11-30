return {
    {
        "mason-org/mason.nvim",
        opts = {},
    },
    {
        "mason-org/mason-lspconfig.nvim",
        opts = {

            automatic_enable = {
                exclude = {
                    "rust_analyzer",
                },
            },
        },
        dependencies = {
            { "mason-org/mason.nvim", opts = {} },
            "neovim/nvim-lspconfig",
        },
    },
    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        opts = {
            ensure_installed = {
                "lua_ls",
                "codespell",
                "basedpyright",
                "biome",
                "clang-format",
                "csharpier",
                "debugpy",
                "emmet-language-server",
                "eslint_d",
                "html-lsp",
                "ruff",
                "stylua",
                "tailwindcss-language-server",
                "typescript-language-server",
                "vue-language-server",
            },
        },
        dependencies = {
            "mason-org/mason-lspconfig.nvim"
        }
    },
    {
        "folke/lazydev.nvim",
        ft = "lua", -- only load on lua files
        opts = {
            library = {
                -- See the configuration section for more details
                -- Load luvit types when the `vim.uv` word is found
                { path = "${3rd}/luv/library", words = { "vim%.uv" } },
            },
        },
    },
    -- LSP
    {
        "neovim/nvim-lspconfig",
        cmd = { "LspInfo", "LspInstall", "LspStart" },
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            -- This is where all the LSP shenanigans will live_grep
            --
            local wk = require("which-key")

            wk.add({
                -- buffer = bufnr,
                silent = true,
                { "g",          group = "Jump" },
                { "gd",         Snacks.picker.lsp_definitions,       desc = "Jump to definition" },
                { "gD",         Snacks.picker.lsp_declarations,      desc = "Jump to declaration" },
                { "go",         Snacks.picker.lsp_type_definitions,  desc = "Jump to type definition" },
                { "gri",        Snacks.picker.lsp_implementations,   desc = "Jump to implementation" },
                { "grr",        Snacks.picker.lsp_references,        desc = "Jump to references" },

                { "gs",         vim.lsp.buf.signature_help,          desc = "Jump to signature help" },
                { "<leader>ss", Snacks.picker.lsp_symbols,           desc = "LSP Symbols" },
                { "<leader>sS", Snacks.picker.lsp_workspace_symbols, desc = "LSP Workspace Symbols" },
            })
            local servers = require("plugins.lsp.servers")
            for server, opts in pairs(servers) do
                vim.lsp.config(server, opts)
            end
            vim.lsp.inlay_hint.enable()
            vim.api.nvim_set_hl(0, "LspInlayHint", { bg = "none", fg = "#545C7E" })
        end,
    },
}
