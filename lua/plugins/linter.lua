return {
    "mfussenegger/nvim-lint",
    config = function()
        local lint = require("lint")
        lint.linters.eslint_d.args = {
            "--no-warn-ignored",
            "--format",
            "json",
            "--stdin",
            "--stdin-filename",
            function()
                return vim.api.nvim_buf_get_name(0)
            end,
        }
        lint.linters_by_ft = {
            javascript = { "eslint_d" },
            typescript = { "eslint_d" },
            svelte = { "eslint_d" },
            python = { "ruff" },
        }
        local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

        vim.api.nvim_create_autocmd(
            { "BufEnter", "BufWritePost", "InsertLeave", "TextChanged", "FileChangedShellPost" },
            {
                group = lint_augroup,
                callback = function()
                    lint.try_lint()
                    lint.try_lint("codespell")
                end,
            }
        )
    end,
}
