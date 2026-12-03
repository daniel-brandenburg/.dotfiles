return {
    "GustavEikaas/easy-dotnet.nvim",
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-telescope/telescope.nvim",
        "mfussenegger/nvim-dap",
    },
    config = function()
        require("easy-dotnet").setup({
            picker = "telescope",
            auto_bootstrap_namespace = { enabled = true, type = "file_scoped" },
            -- Tests go through neotest, so the <leader>t keys work for .NET too.
            test_runner = { neotest_integration = true },
        })

        -- easy-dotnet only registers C#, so let <F5> start from a component too.
        local dap = require("dap")
        dap.configurations.razor = dap.configurations.cs

        local function map(key, command, desc)
            vim.keymap.set("n", "<leader>n" .. key, "<cmd>Dotnet " .. command .. "<cr>", { desc = desc })
        end

        map("s", "solution select", "Select solution")
        map("b", "build solution quickfix", "Build solution to quickfix")
        map("a", "add package", "Add NuGet package")
        map("r", "remove package", "Remove NuGet package")
        map("o", "outdated", "Outdated packages (project file)")
        map("u", "secrets", "User secrets")
        map("M", "ef migrations remove", "EF remove migration")
        map("l", "ef migrations list", "EF list migrations")
        map("d", "ef database update", "EF update database")

        vim.keymap.set("n", "<leader>nm", function()
            vim.ui.input({ prompt = "Migration name: " }, function(name)
                if name and name ~= "" then
                    vim.cmd("Dotnet ef migrations add " .. name)
                end
            end)
        end, { desc = "EF add migration" })

        vim.keymap.set("n", "<leader>nh", function()
            local filter = { bufnr = 0 }
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
        end, { desc = "Toggle inlay hints" })
    end,
}
