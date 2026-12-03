-- Roslyn formats these over LSP and can need far longer than other formatters.
local slow_filetypes = { cs = true, razor = true }

local function format_buffer()
    require("conform").format({ async = true, lsp_format = "fallback" })
end

return {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
        { "<C-M-CR>", format_buffer, mode = "", desc = "Format buffer" },
        { "<leader>cf", format_buffer, mode = { "n", "v" }, desc = "Format buffer" },
    },
    opts = {
        formatters_by_ft = {
            javascript = { "prettier" },
            typescript = { "prettier" },
            javascriptreact = { "prettier" },
            typescriptreact = { "prettier" },
            python = { "ruff_format" },
            svelte = { "prettier" },
            css = { "prettier" },
            scss = { "prettier" },
            html = { "prettier" },
            json = { "prettier" },
            yaml = { "prettier" },
            markdown = { "prettier" },
            lua = { "stylua" },
            c = { "clang_format" },
            cpp = { "clang_format" },
        },
        default_format_opts = {
            lsp_format = "fallback",
        },
        format_on_save = function(bufnr)
            -- Leave .csproj/.props/.slnx layout alone on save; <leader>cf still formats.
            if vim.bo[bufnr].filetype == "xml" then
                return
            end
            return {
                timeout_ms = slow_filetypes[vim.bo[bufnr].filetype] and 5000 or 500,
                lsp_format = "fallback",
            }
        end,
        formatters = {
            prettier = {
                prepend_args = { "--single-quote", "--jsx-single-quote" },
            },
        },
    },
}
