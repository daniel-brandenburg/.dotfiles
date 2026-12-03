return {
	{
		"nvim-neotest/neotest",
		event = "VeryLazy",
		dependencies = {
			"fredrikaverpil/neotest-golang",
			"nvim-neotest/neotest-python",
			"sidlatau/neotest-dart",
			"GustavEikaas/easy-dotnet.nvim",
			"nvim-neotest/nvim-nio",
			"nvim-lua/plenary.nvim",
			"antoinemadec/FixCursorHold.nvim",
			"nvim-treesitter/nvim-treesitter",
		},
		config = function()
			require("neotest").setup({
				adapters = {
					require("neotest-golang")({ dap_go_enabled = true }), -- Registration
					require("neotest-python")({
						dap = { justMyCode = true },
					}),
					require("neotest-dart")({
						command = "flutter",
						use_lsp = true,
					}),
					require("easy-dotnet.neotest"),
				},
			})

			vim.keymap.set("n", "<leader>td", function()
				require("neotest").run.run({ suite = false, strategy = "dap" })
			end, { desc = "Debug Test" })

			vim.keymap.set("n", "<leader>tf", function()
				require("neotest").run.run(vim.fn.expand("%"))
			end, { desc = "Run File" })

			vim.keymap.set("n", "<leader>tA", function()
				require("neotest").run.run(vim.uv.cwd())
			end, { desc = "Run All Test Files" })

			vim.keymap.set("n", "<leader>tn", function()
				require("neotest").run.run()
			end, { desc = "Run Nearest" })

			vim.keymap.set("n", "<leader>tl", function()
				require("neotest").run.run_last()
			end, { desc = "Run Last" })

			vim.keymap.set("n", "<leader>ts", function()
				require("neotest").summary.toggle()
			end, { desc = "Toggle Summary" })

			vim.keymap.set("n", "<leader>to", function()
				require("neotest").output.open({ enter = true, auto_close = true })
			end, { desc = "Show Output" })

			vim.keymap.set("n", "<leader>tO", function()
				require("neotest").output_panel.toggle()
			end, { desc = "Toggle Output Panel" })

			vim.keymap.set("n", "<leader>tS", function()
				require("neotest").run.stop()
			end, { desc = "Stop" })

			vim.keymap.set("n", "<leader>tw", function()
				require("neotest").watch.toggle(vim.fn.expand("%"))
			end, { desc = "Toggle Watch" })
		end,
	},
}
