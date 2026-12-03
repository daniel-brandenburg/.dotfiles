local parsers = {
    "vimdoc",
    "c",
    "cpp",
    "lua",
    "python",
    "go",
    "gomod",
    "gowork",
    "gosum",
    "bash",
    "html",
    "css",
    "scss",
    "json",
    "json5", -- appsettings.json / launchSettings.json
    "xml",
    "markdown",
    "markdown_inline",
    "javascript",
    "typescript",
    "tsx",
    "svelte",
    "yaml",
    "toml",
    "dart",
    "c_sharp",
    "razor",
    "sql",
}

return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    config = function()
        -- The main branch has no `ensure_installed` or highlight module: parsers
        -- are installed explicitly and highlighting is started per buffer.
        local treesitter = require("nvim-treesitter")
        treesitter.install(parsers)

        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("TreesitterStart", { clear = true }),
            callback = function(args)
                local lang = vim.treesitter.language.get_lang(args.match)
                if not lang then
                    return
                end

                local function start()
                    if vim.api.nvim_buf_is_valid(args.buf) then
                        pcall(vim.treesitter.start, args.buf, lang)
                    end
                end

                -- Install missing parsers when a matching file is first opened.
                local missing = vim.list_contains(treesitter.get_available(), lang)
                    and not vim.list_contains(treesitter.get_installed("parsers"), lang)
                if missing then
                    treesitter.install(lang):await(vim.schedule_wrap(start))
                else
                    start()
                end
            end,
        })

        -- Additional regex highlighting for markdown
        vim.api.nvim_create_autocmd("FileType", {
            pattern = "markdown",
            callback = function()
                vim.bo.syntax = "on"
            end,
        })
    end,
}
