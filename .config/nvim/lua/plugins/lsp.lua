-- Root on the nearest directory holding any of `markers`, falling back to the
-- file's own directory so loose files still get a server.
local function root_or_file_dir(markers)
    return function(bufnr, on_dir)
        on_dir(vim.fs.root(bufnr, { markers }) or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)))
    end
end

-- Root on the nearest directory holding any of `markers`, otherwise don't start.
local function root_only(markers)
    return function(bufnr, on_dir)
        local root = vim.fs.root(bufnr, { markers })
        if root then
            on_dir(root)
        end
    end
end

-- The program each kind of mason package is installed with.
local runtimes = { npm = "npm", pypi = "python3", golang = "go" }

-- mason.nvim has no `ensure_installed` of its own. Language servers are handled
-- by mason-lspconfig below; this covers the other tools. A package whose runtime
-- is missing (npm on a machine without Node) is skipped.
local function install_tools(names)
    local registry = require("mason-registry")
    registry.refresh(vim.schedule_wrap(function()
        for _, name in ipairs(names) do
            local found, pkg = pcall(registry.get_package, name)
            if found and not pkg:is_installed() and not pkg:is_installing() then
                local runtime = runtimes[pkg.spec.source.id:match("^pkg:(%a+)/")]
                if not runtime or vim.fn.executable(runtime) == 1 then
                    pkg:install()
                end
            end
        end
    end))
end

return {
    "neovim/nvim-lspconfig",
    dependencies = {
        "williamboman/mason.nvim",
        "williamboman/mason-lspconfig.nvim",
        "hrsh7th/cmp-nvim-lsp",
        "hrsh7th/cmp-buffer",
        "hrsh7th/cmp-path",
        "hrsh7th/cmp-cmdline",
        "hrsh7th/nvim-cmp",
        "L3MON4D3/LuaSnip",
        "saadparwaiz1/cmp_luasnip",
        "j-hui/fidget.nvim",
        "stevearc/conform.nvim",
    },

    config = function()
        require("fidget").setup({})
        require("mason").setup()
        install_tools({
            "svelte-language-server",
            "eslint-lsp",
            "prettier",
            "clang-format",
            "debugpy",
            "delve",
        })

        -- C# and Razor are configured by easy-dotnet (plugins/dotnet.lua, lsp/easy_dotnet.lua).
        vim.lsp.config("*", {
            capabilities = require("cmp_nvim_lsp").default_capabilities(),
        })

        vim.lsp.config("zls", {
            root_markers = { { ".git", "build.zig", "zls.json" } },
            settings = {
                zls = {
                    enable_inlay_hints = true,
                    enable_snippets = true,
                    warn_style = true,
                },
            },
        })
        vim.g.zig_fmt_parse_errors = 0
        vim.g.zig_fmt_autosave = 0

        vim.lsp.config("basedpyright", {
            root_dir = root_or_file_dir({ "pyproject.toml", "uv.lock", ".git" }),
            settings = {
                basedpyright = {
                    disableOrganizeImports = true,
                    analysis = {
                        typeCheckingMode = "strict",
                        diagnosticMode = "workspace",
                        autoImportCompletions = true,
                        autoSearchPaths = true,
                        useLibraryCodeForTypes = true,
                        inlayHints = {
                            variableTypes = true,
                            callArgumentNames = true,
                            functionReturnTypes = true,
                            genericTypes = true,
                        },
                    },
                },
            },
        })

        vim.lsp.config("ruff", {
            root_dir = root_or_file_dir({ "pyproject.toml", "ruff.toml", ".ruff.toml", "uv.lock", ".git" }),
        })

        vim.lsp.config("clangd", {
            capabilities = {
                offsetEncoding = { "utf-16" },
            },
            root_markers = {
                { "platformio.ini", "CMakeLists.txt", "compile_commands.json", ".clangd", ".git" },
            },
            cmd = {
                "clangd",
                "--background-index",
                "--clang-tidy",
                "--header-insertion=iwyu",
                "--completion-style=detailed",
                "--function-arg-placeholders=1",
            },
            init_options = {
                usePlaceholders = true,
                completeUnimported = true,
                clangdFileStatus = true,
            },
            settings = {
                clangd = {
                    inlayHints = {
                        enable = true,
                        parameterNames = true,
                        deducedTypes = true,
                    },
                },
            },
        })

        -- Enhanced Svelte configuration for SvelteKit
        vim.lsp.config("svelte", {
            root_dir = root_or_file_dir({
                "svelte.config.js",
                "svelte.config.mjs",
                "svelte.config.cjs",
                "package.json",
            }),
            settings = {
                svelte = {
                    plugin = {
                        svelte = {
                            enable = true,
                            compilerWarnings = {
                                ["a11y-accesskey"] = "ignore",
                                ["a11y-incorrect-aria-attribute-type"] = "ignore",
                                ["a11y-unknown-aria-attribute"] = "ignore",
                                ["a11y-hidden"] = "ignore",
                                ["a11y-misplaced-role"] = "ignore",
                                ["a11y-unknown-role"] = "ignore",
                                ["a11y-no-abstract-role"] = "ignore",
                                ["a11y-no-redundant-roles"] = "ignore",
                                ["a11y-role-has-required-aria-props"] = "ignore",
                                ["a11y-aria-props"] = "ignore",
                                ["a11y-no-interactive-element-to-noninteractive-role"] = "ignore",
                                ["a11y-positive-tabindex"] = "ignore",
                                ["a11y-invalid-attribute"] = "ignore",
                                ["a11y-missing-attribute"] = "ignore",
                                ["a11y-img-redundant-alt"] = "ignore",
                                ["a11y-label-has-associated-control"] = "ignore",
                                ["a11y-media-has-caption"] = "ignore",
                                ["a11y-distracting-elements"] = "ignore",
                                ["a11y-structure"] = "ignore",
                                ["a11y-mouse-events-have-key-events"] = "ignore",
                                ["a11y-missing-content"] = "ignore",
                            },
                        },
                        html = {
                            enable = true,
                            completions = {
                                emmet = true,
                            },
                        },
                        css = {
                            enable = true,
                            globals = true,
                            completions = {
                                emmet = true,
                            },
                        },
                        typescript = {
                            enable = true,
                            diagnostics = { enable = true },
                            hover = { enable = true },
                            completions = { enable = true },
                            codeActions = { enable = true },
                            selectionRange = { enable = true },
                            signatureHelp = { enable = true },
                            semanticTokens = { enable = true },
                        },
                    },
                },
            },
        })

        -- TypeScript configuration optimized for SvelteKit
        local ts_inlay_hints = {
            includeInlayParameterNameHints = "all",
            includeInlayParameterNameHintsWhenArgumentMatchesName = false,
            includeInlayFunctionParameterTypeHints = true,
            includeInlayVariableTypeHints = true,
            includeInlayPropertyDeclarationTypeHints = true,
            includeInlayFunctionLikeReturnTypeHints = true,
            includeInlayEnumMemberValueHints = true,
        }
        local ts_config = {
            root_dir = root_or_file_dir({ "package.json", "tsconfig.json", "jsconfig.json" }),
            filetypes = {
                "javascript",
                "javascriptreact",
                "javascript.jsx",
                "typescript",
                "typescriptreact",
                "typescript.tsx",
            },
            settings = {
                typescript = { inlayHints = ts_inlay_hints },
                javascript = { inlayHints = ts_inlay_hints },
            },
        }
        local vue_plugin = "/usr/local/lib/node_modules/@vue/typescript-plugin"
        if vim.uv.fs_stat(vue_plugin) then
            ts_config.init_options = {
                plugins = {
                    {
                        name = "@vue/typescript-plugin",
                        location = vue_plugin,
                        languages = { "javascript", "typescript", "vue" },
                    },
                },
            }
        end
        vim.lsp.config("ts_ls", ts_config)

        vim.lsp.config("eslint", {
            root_dir = root_only({
                ".eslintrc",
                ".eslintrc.js",
                ".eslintrc.cjs",
                ".eslintrc.yaml",
                ".eslintrc.yml",
                ".eslintrc.json",
                "eslint.config.js",
                "package.json",
            }),
            filetypes = {
                "javascript",
                "javascriptreact",
                "typescript",
                "typescriptreact",
                "svelte",
            },
            settings = {
                codeAction = {
                    disableRuleComment = {
                        enable = true,
                        location = "separateLine",
                    },
                    showDocumentation = {
                        enable = true,
                    },
                },
                codeActionOnSave = {
                    enable = false,
                    mode = "all",
                },
                experimental = {
                    useFlatConfig = false,
                },
                format = true,
                nodePath = "",
                onIgnoredFiles = "off",
                packageManager = "npm",
                problems = {
                    shortenToSingleLine = false,
                },
                quiet = false,
                rulesCustomizations = {},
                run = "onType",
                useESLintClass = false,
                validate = "on",
                workingDirectory = {
                    mode = "location",
                },
            },
        })

        local language_servers = { "lua_ls", "zls", "basedpyright", "ruff", "clangd" }
        if vim.fn.executable("npm") == 1 then
            -- html is used by easy-dotnet for the markup in Razor files
            vim.list_extend(language_servers, { "ts_ls", "html" })
        end

        require("mason-lspconfig").setup({
            ensure_installed = language_servers,
            automatic_enable = {
                exclude = { "html" },
            },
        })

        vim.diagnostic.config({
            -- update_in_insert = true,
            float = {
                focusable = false,
                style = "minimal",
                border = "rounded",
                source = "always",
                header = "",
                prefix = "",
            },
        })

        -- Formatting for these is left to conform (prettier, clang-format, ruff_format).
        local no_formatting = {
            documentFormattingProvider = false,
            documentRangeFormattingProvider = false,
        }

        local servers = {
            bashls = true,
            clangd = { server_capabilities = no_formatting },
            svelte = { server_capabilities = no_formatting },
            ts_ls = { server_capabilities = no_formatting },
            ruff = { server_capabilities = vim.tbl_extend("force", no_formatting, { hoverProvider = false }) },
        }

        vim.api.nvim_create_autocmd("LspAttach", {
            callback = function(args)
                local bufnr = args.buf
                local client = assert(vim.lsp.get_client_by_id(args.data.client_id), "must have valid client")

                local settings = servers[client.name]
                if type(settings) ~= "table" then
                    settings = {}
                end

                local builtin = require("telescope.builtin")

                vim.bo[bufnr].omnifunc = "v:lua.vim.lsp.omnifunc"
                vim.keymap.set("n", "gd", builtin.lsp_definitions, { buffer = bufnr })
                vim.keymap.set("n", "gi", builtin.lsp_implementations, { buffer = bufnr })
                vim.keymap.set("n", "gs", builtin.lsp_document_symbols, { buffer = bufnr })
                vim.keymap.set("n", "gS", builtin.lsp_workspace_symbols, { buffer = bufnr })
                vim.keymap.set("n", "gu", builtin.lsp_references, { buffer = bufnr })
                vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { buffer = bufnr })
                vim.keymap.set("n", "gy", vim.lsp.buf.type_definition, { buffer = bufnr })
                vim.keymap.set("n", "K", vim.lsp.buf.hover, { buffer = bufnr })
                vim.keymap.set({ "n", "i" }, "<C-k>", vim.lsp.buf.signature_help, { buffer = bufnr, desc = "Signature Help" })

                vim.keymap.set("n", "<space>cr", vim.lsp.buf.rename, { buffer = bufnr })
                vim.keymap.set({ "n", "v" }, "<space>ca", vim.lsp.buf.code_action, { buffer = bufnr })
                vim.keymap.set("x", "<space>ca", vim.lsp.buf.code_action, { buffer = bufnr })

                -- Override server capabilities
                if settings.server_capabilities then
                    for k, v in pairs(settings.server_capabilities) do
                        if v == vim.NIL then
                            ---@diagnostic disable-next-line: cast-local-type
                            v = nil
                        end

                        client.server_capabilities[k] = v
                    end
                end
            end,
        })

        -- Some language servers can lag behind new/changed files until restart.
        -- Explicitly notify attached clients on save so workspace symbols/imports refresh.
        vim.api.nvim_create_autocmd("BufWritePost", {
            callback = function(args)
                local name = vim.api.nvim_buf_get_name(args.buf)
                if name == "" or vim.bo[args.buf].buftype ~= "" then
                    return
                end

                local uri = vim.uri_from_fname(name)
                for _, client in ipairs(vim.lsp.get_clients({ bufnr = args.buf })) do
                    if client:supports_method("workspace/didChangeWatchedFiles") then
                        client:notify("workspace/didChangeWatchedFiles", {
                            changes = {
                                {
                                    uri = uri,
                                    type = 2, -- Changed
                                },
                            },
                        })
                    end
                end
            end,
        })
    end,
}
