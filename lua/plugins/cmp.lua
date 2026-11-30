return {
    {
        "saghen/blink.compat",
        version = "2.*",
        lazy = true,
        opts = {},
    },
    {
        "saghen/blink.cmp",
        dependencies = {
            {
                "L3MON4D3/LuaSnip",
                version = "v2.*",
                dependencies = { "rafamadriz/friendly-snippets" },
                config = function()
                    -- Load snippets from friendly-snippets
                    require("luasnip.loaders.from_vscode").lazy_load()
                end,
            },
            { "Kaiser-Yang/blink-cmp-avante" },
            { "hrsh7th/cmp-calc" },
            { "moyiz/blink-emoji.nvim" },
            { "MahanRahmati/blink-nerdfont.nvim" },
            { "onsails/lspkind.nvim" },
        },

        version = "1.*",

        ---@module 'blink.cmp'
        ---@type blink.cmp.Config
        opts = {
            --
            enabled = function()
                return not vim.tbl_contains({ "markdown", "AvanteInput" }, vim.bo.filetype)
            end,

            -- 'default' (recommended) for mappings similar to built-in completions (C-y to accept)
            -- 'super-tab' for mappings similar to vscode (tab to accept)
            -- 'enter' for enter to accept
            -- 'none' for no mappings
            --
            -- All presets have the following mappings:
            -- C-space: Open menu or open docs if already open
            -- C-n/C-p or Up/Down: Select next/previous item
            -- C-e: Hide menu
            -- C-k: Toggle signature help (if signature.enabled = true)
            --
            -- See :h blink-cmp-config-keymap for defining your own keymap
            keymap = {
                preset = "super-tab",
                ["<CR>"] = { "accept", "fallback" },
            },
            cmdline = (function()
                -- Hacky stuff to mitigate the badly implemented API
                local function get_selected_blink_item(cmp)
                    local items = cmp.get_items and cmp.get_items() or nil
                    if not items or #items == 0 then
                        return nil
                    end

                    local idx = cmp.get_selected_item_idx and cmp.get_selected_item_idx() or nil

                    -- blink cmdline may preselect item 1; ghost_text itself also falls back
                    -- to items[selection_idx or 1].
                    return items[idx or 1]
                end

                local function get_item_insert_text(item)
                    if not item then
                        return nil
                    end

                    -- Prefer blink's own item -> textEdit conversion when available.
                    local ok, text_edits = pcall(require, "blink.cmp.lib.text_edits")
                    if ok then
                        local edit = text_edits.get_from_item(item)
                        if edit and edit.newText then
                            return edit.newText, edit
                        end
                    end

                    return item.textEdit and item.textEdit.newText
                        or item.insertText
                        or item.label
                end

                local function has_real_cmdline_ghost_text(cmp)
                    if vim.fn.getcmdtype() == "" then
                        return false
                    end

                    local item = get_selected_blink_item(cmp)
                    local new_text, edit = get_item_insert_text(item)

                    if not new_text or new_text == "" then
                        return false
                    end

                    -- Optional: match blink's snippet handling well enough for command-line use.
                    if item ~= nil and item.insertTextFormat == vim.lsp.protocol.InsertTextFormat.Snippet then
                        local ok, snippets_utils = pcall(require, "blink.cmp.sources.snippets.utils")
                        if ok then
                            local expanded = snippets_utils.safe_parse(new_text)
                            if expanded then
                                new_text = tostring(expanded)
                            end
                        end
                    end

                    local cmdline = vim.fn.getcmdline()

                    local typed_text
                    if edit and edit.range and edit.range.start and edit.range["end"] then
                        -- blink's ghost-text code compares the text in the edit range against
                        -- textEdit.newText, then renders only the remaining suffix.
                        local start_col = edit.range.start.character
                        local end_col = edit.range["end"].character

                        -- Lua string indexes are 1-based; LSP/range columns are 0-based.
                        typed_text = cmdline:sub(start_col + 1, end_col)
                    else
                        -- Fallback for items without a usable textEdit.
                        -- For cmdline this is usually good enough: compare the current token
                        -- before the cursor with the candidate text.
                        local cursor_col = vim.fn.getcmdpos() - 1
                        local before_cursor = cmdline:sub(1, cursor_col)
                        typed_text = before_cursor:match("(%S+)$") or before_cursor
                    end

                    local typed_len = math.max(
                        0,
                        math.min(vim.fn.strchars(typed_text), vim.fn.strchars(new_text))
                    )

                    local untyped_text = vim.fn.strcharpart(new_text, typed_len)

                    return untyped_text ~= ""
                end

                return {

                    keymap = {
                        preset = "none",
                        ["<Tab>"] = {
                            function(cmp)
                                if cmp.is_menu_visible() then
                                    if has_real_cmdline_ghost_text(cmp) then
                                        -- First Tab: materialize the ghost-text / first item.
                                        return cmp.select_next({ count = 0 })
                                    else
                                        return cmp.select_next()
                                    end
                                end

                                return cmp.show_and_insert()
                            end,
                            "fallback",
                        },

                        ["<Down>"] = {
                            function(cmp)
                                if cmp.is_menu_visible() then
                                    return cmp.select_next()
                                end

                                return cmp.show_and_insert()
                            end,
                            "fallback",
                        },


                        ["<S-Tab>"] = {
                            function(cmp)
                                if cmp.is_menu_visible() then
                                    return cmp.select_prev()
                                end
                                return cmp.show()
                            end,
                            "fallback",
                        },
                        ["<Up>"] = {
                            function(cmp)
                                if cmp.is_menu_visible() then
                                    return cmp.select_prev()
                                end
                                return cmp.show()
                            end,
                            "fallback",
                        },

                    }
                }
            end)(),
            appearance = {
                -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
                -- Adjusts spacing to ensure icons are aligned
                nerd_font_variant = "mono",
            },

            completion = {
                documentation = {
                    auto_show = true,
                    auto_show_delay_ms = 500,
                },
                trigger = { show_in_snippet = false },
                list = {
                    selection = {
                        preselect = function(ctx)
                            return not require("blink.cmp").snippet_active({ direction = 1 })
                        end,
                    },
                },
            },

            snippets = { preset = "luasnip" },

            -- Default list of enabled providers defined so that you can extend it
            -- elsewhere in your config, without redefining it, due to `opts_extend`
            sources = {
                default = { "lazydev", "lsp", "path", "snippets", "buffer", "avante", "emoji", "nerdfont", "calc" },
                providers = {
                    lazydev = {
                        name = "LazyDev",
                        module = "lazydev.integrations.blink",
                        score_offset = 100,
                        opts = {},
                    },
                    calc = {
                        name = "calc",
                        module = "blink.compat.source",
                        opts = {},
                    },
                    emoji = {
                        module = "blink-emoji",
                        name = "Emoji",
                        opts = {
                            score_offset = 15,
                            opts = {
                                insert = true,
                                ---@type string|table|fun():table
                                trigger = function()
                                    return { ":" }
                                end,
                                should_show_items = function()
                                    return vim.tbl_contains({ "gitcommit", "markdown" }, vim.o.filetype)
                                end,
                            },
                        },
                    },
                    avante = {
                        module = "blink-cmp-avante",
                        name = "Avante",
                        opts = {},
                    },
                    nerdfont = {
                        module = "blink-nerdfont",
                        name = "Nerd Fonts",
                        opts = {
                            score_offset = 15,
                            opts = {
                                insert = true,
                                ---@type string|table|fun():table
                                trigger = function()
                                    return { ":" }
                                end,
                                should_show_items = function()
                                    return vim.tbl_contains({ "gitcommit", "markdown" }, vim.o.filetype)
                                end,
                            },
                        },
                    },
                },
            },

            -- (Default) Rust fuzzy matcher for typo resistance and significantly better performance
            -- You may use a lua implementation instead by using `implementation = "lua"` or fallback to the lua implementation,
            -- when the Rust fuzzy matcher is not available, by using `implementation = "prefer_rust"`
            --
            -- See the fuzzy documentation for more information
            fuzzy = { implementation = "prefer_rust_with_warning" },
        },
        opts_extend = { "sources.default" },
    },
}
