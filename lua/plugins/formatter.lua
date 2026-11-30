return {
    "stevearc/conform.nvim",
    event = { "BufReadPre" },
    cmd = { "ConformInfo" },
    keys = {
        {
            -- Customize or remove this keymap to your liking
            "<leader>=",
            function()
                require("conform").format({ async = true, lsp_format = "fallback" })
            end,
            mode = "",
            desc = "Format buffer",
        },
    },
    config = function()
        local get_ruff = function(bufnr)
            if require("conform").get_formatter_info("ruff_format", bufnr).available then
                return { "ruff_fix", "ruff_format", "ruff_organize_imports" }
            else
                return { "isort", "black" }
            end
        end
        require("conform").setup({
            formatters_by_ft = {
                javascript = { "biome" },
                typescript = { "biome" },
                javascriptreact = { "biome" },
                typescriptreact = { "biome" },
                vue = { "biome" },
                html = { "html_beautify" },
                css = { "biome" },
                scss = { "biome" },
                json = { "biome" },
                yaml = { "biome" },
                svelte = { "biome" },
                lua = { "stylua" },
                python = get_ruff,
                cs = { "csharpier" },
                cpp = { "clang-format" },
                rust = { "rustfmt" },
            },
            format_on_save = {
                timeout_ms = 500,
                lsp_format = "fallback",
            },
        })

        require("conform").formatters.clang_format = {
            prepend_args = { "--style=file:" .. vim.fn.expand("~/.config/nvim/default/editor-configs/.clang-format") },
        }
    end,
}
