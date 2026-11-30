return {
    "stevearc/oil.nvim",
    dependencies = {
        { "nvim-mini/mini.icons", version = "*" },
    },
    keys = {
        {
            "<leader>e",
            function()
                require("oil").toggle_float()
            end,
            mode = { "n", "v" },
            desc = "open oil at the current file",
        },
    },
    opts = {
        default_file_explorer = true,
        watch_for_changes = true,
        keymaps = {
            ["gd"] = {
                desc = "Toggle file detail view",
                callback = function()
                    detail = not detail
                    if detail then
                        require("oil").set_columns({ "icon", "permissions", "size", "mtime" })
                    else
                        require("oil").set_columns({ "icon" })
                    end
                end,
            },
            ["q"] = "actions.close",
        },
        view_options = {
            show_hidden = true,
        },
        win_options = {
            winbar = "%!v:lua.get_oil_winbar()",
        },
    },
    lazy = false,
    init = function()
        _G.get_oil_winbar = function()
            local bufnr = vim.api.nvim_win_get_buf(vim.g.statusline_winid)
            local dir = require("oil").get_current_dir(bufnr)
            if dir then
                return vim.fn.fnamemodify(dir, ":~")
            else
                -- If there is no current directory (e.g. over ssh), just show the buffer name
                return vim.api.nvim_buf_get_name(0)
            end
        end
    end,
}
