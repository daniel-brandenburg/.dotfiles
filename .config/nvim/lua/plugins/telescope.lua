return {
	{
		"nvim-telescope/telescope.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
		},
		config = function()
			require("telescope").setup({

				defaults = {
					mappings = {
						i = {
							["<esc><esc>"] = require("telescope.actions").close,
							["<C-q>"] = require("telescope.actions").send_to_qflist + require("telescope.actions").open_qflist,
							["<M-q>"] = require("telescope.actions").send_selected_to_qflist + require("telescope.actions").open_qflist,
						},
						n = {
							["<esc><esc>"] = require("telescope.actions").close,
							["<C-q>"] = require("telescope.actions").send_to_qflist + require("telescope.actions").open_qflist,
							["<M-q>"] = require("telescope.actions").send_selected_to_qflist + require("telescope.actions").open_qflist,
						},
					},
				},
			})

			require("telescope").load_extension("ui-select")

			local builtin = require("telescope.builtin")

			vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find file" })
			vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Find buffer" })
			vim.keymap.set("n", "<leader>fr", function()
				builtin.oldfiles({ cwd_only = true })
			end, { desc = "Recent files" })
			vim.keymap.set("n", "<leader>ft", builtin.git_files, { desc = "Find in git files" })
			vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Find in help" })
			vim.keymap.set("n", "<leader><leader>", builtin.live_grep, { desc = "Grep through" })
			vim.keymap.set({ "n", "v" }, "<leader>fw", builtin.grep_string, { desc = "Grep under curser" })
			vim.keymap.set("n", "<leader>/", builtin.current_buffer_fuzzy_find, { desc = "Find in current file" })

			vim.keymap.set("n", "z=", builtin.spell_suggest, { desc = "Suggest spelling" })
		end,
	},
	{
		"nvim-telescope/telescope-ui-select.nvim",
	},
}
