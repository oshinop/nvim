return {
    lua_ls = {
        settings = {
            Lua = {},
        },
    },
    tailwindcss = {
        filetypes = { "rust" },
        settings = {
            tailwindCSS = {
                includeLanguages = {
                    rust = "html",
                    ["*.rs"] = "html",
                },
            },
        },
    },
    emmet_language_server = {
        filetypes = { "rust" },
        init_options = {
            includeLanguages = {
                rust = "html",
                ["*.rs"] = "html",
            },
        },
    },
    ts_ls = {
        init_options = {
            plugins = {
                {
                    name = "@vue/typescript-plugin",
                    location = vim.fn.stdpath("data")
                        .. "/mason/packages/vue-language-server/node_modules/@vue/language-server",
                    languages = { "vue" },
                },
            },
            preferences = {
                typescript = {
                    inlayHints = {
                        includeInlayParameterNameHints = "all",
                        includeInlayParameterNameHintsWhenArgumentMatchesName = false,
                        includeInlayFunctionParameterTypeHints = true,
                        includeInlayVariableTypeHints = true,
                        includeInlayVariableTypeHintsWhenTypeMatchesName = false,
                        includeInlayPropertyDeclarationTypeHints = true,
                        includeInlayFunctionLikeReturnTypeHints = true,
                        includeInlayEnumMemberValueHints = true,
                    },
                },
                javascript = {
                    inlayHints = {
                        includeInlayParameterNameHints = "all",
                        includeInlayParameterNameHintsWhenArgumentMatchesName = false,
                        includeInlayFunctionParameterTypeHints = true,
                        includeInlayVariableTypeHints = true,
                        includeInlayVariableTypeHintsWhenTypeMatchesName = false,
                        includeInlayPropertyDeclarationTypeHints = true,
                        includeInlayFunctionLikeReturnTypeHints = true,
                        includeInlayEnumMemberValueHints = true,
                    },
                },
            },
        },
        filetypes = { "typescript", "javascript", "javascriptreact", "typescriptreact", "typescript.tsx", "vue" },
    },
    -- pylsp = {
    --     {
    --         settings = {
    --             pylsp = {
    --                 plugins = {
    --                     rope_autoimport = {
    --                         enabled = false,
    --                     },
    --                     ruff = {
    --                         enabled = true,
    --                         executable = "ruff",
    --                     },
    --                     pylint = {
    --                         enabled = true,
    --                         executable = "pylint",
    --                         args = { "--rcfile=~/.pylintrc" },
    --                     },
    --                     mccabe = {
    --                         enabled = false,
    --                     },
    --                     flake8 = {
    --                         enabled = true,
    --                     },
    --                     autopep8 = {
    --                         enabled = false,
    --                     },
    --                     black = {
    --                         enabled = false,
    --                     },
    --                     yapf = {
    --                         enabled = false,
    --                     },
    --                     pycodestyle = {
    --                         enabled = false,
    --                     },
    --                     pydocstyle = {
    --                         enabled = false,
    --                     },
    --                     pyflakes = {
    --                         enabled = false,
    --                     },
    --                 },
    --             },
    --         },
    --     },
    -- },
    clangd = {
        cmd = { "clangd", "--offset-encoding=utf-16" },
    },
    html = {},
    -- lspc.tsserver.setup({
    --     settings = {
    --         typescript = {
    --             inlayhints = {
    --                 includeinlayparameternamehints = "all",
    --                 includeinlayparameternamehintswhenargumentmatchesname = false,
    --                 includeinlayfunctionparametertypehints = true,
    --                 includeinlayvariabletypehints = true,
    --                 includeinlayvariabletypehintswhentypematchesname = false,
    --                 includeinlaypropertydeclarationtypehints = true,
    --                 includeinlayfunctionlikereturntypehints = true,
    --                 includeinlayenummembervaluehints = true,
    --             },
    --         },
    --         javascript = {
    --             inlayhints = {
    --                 includeinlayparameternamehints = "all",
    --                 includeinlayparameternamehintswhenargumentmatchesname = false,
    --                 includeinlayfunctionparametertypehints = true,
    --                 includeinlayvariabletypehints = true,
    --                 includeinlayvariabletypehintswhentypematchesname = false,
    --                 includeinlaypropertydeclarationtypehints = true,
    --                 includeinlayfunctionlikereturntypehints = true,
    --                 includeinlayenummembervaluehints = true,
    --             },
    --         },
    --     },
    -- })
    basedpyright = {
        root_markers = {
            "pyrightconfig.json",
            ".git",
        },
        settings = {
            basedpyright = {
                analysis = {
                    diagnosticMode = "workspace",
                },
            },
        },
        before_init = function(_, config)
            local venv_python = (config.root_dir or vim.fn.getcwd()) .. "/.venv/bin/python"
            if vim.uv.fs_stat(venv_python) then
                config.settings.python = { pythonPath = venv_python }
            end
        end,
    },
}
