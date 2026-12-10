-- gitsigns' blame() only ever opens a new split, so close an existing one first.
local function toggle_blame_window()
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "gitsigns-blame" then
			vim.api.nvim_win_close(win, true)
			return
		end
	end
	require("gitsigns").blame()
end

local function on_attach(bufnr)
	local gitsigns = require("gitsigns")

	local function map(mode, lhs, rhs, desc)
		vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
	end

	-- Navigation, keeping the built-in ]c / [c in diff mode
	map("n", "]c", function()
		if vim.wo.diff then
			vim.cmd.normal({ "]c", bang = true })
		else
			gitsigns.nav_hunk("next")
		end
	end, "Next Hunk")

	map("n", "[c", function()
		if vim.wo.diff then
			vim.cmd.normal({ "[c", bang = true })
		else
			gitsigns.nav_hunk("prev")
		end
	end, "Prev Hunk")

	-- Actions. Staging an already staged hunk unstages it.
	map("n", "<leader>gs", gitsigns.stage_hunk, "Stage/Unstage Hunk")
	map("n", "<leader>gr", gitsigns.reset_hunk, "Reset Hunk")
	map("x", "<leader>gs", function()
		gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
	end, "Stage/Unstage Selection")
	map("x", "<leader>gr", function()
		gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
	end, "Reset Selection")
	map("n", "<leader>gS", gitsigns.stage_buffer, "Stage Buffer")
	map("n", "<leader>gR", gitsigns.reset_buffer, "Reset Buffer")

	map("n", "<leader>gp", gitsigns.preview_hunk, "Preview Hunk")
	map("n", "<leader>gi", gitsigns.preview_hunk_inline, "Preview Hunk Inline")

	map("n", "<leader>gl", function()
		gitsigns.blame_line({ full = true })
	end, "Blame Line")
	map("n", "<leader>gB", gitsigns.toggle_current_line_blame, "Toggle Line Blame")

	map("n", "<leader>gd", gitsigns.diffthis, "Diff Against Index")
	map("n", "<leader>gD", function()
		gitsigns.diffthis("~1")
	end, "Diff Against Previous Commit")

	map("n", "<leader>gq", gitsigns.setqflist, "Buffer Hunks to Quickfix")
	map("n", "<leader>gQ", function()
		gitsigns.setqflist("all")
	end, "Repo Hunks to Quickfix")

	map("n", "<leader>gw", gitsigns.toggle_word_diff, "Toggle Word Diff")

	-- Text object
	map({ "o", "x" }, "ih", gitsigns.select_hunk, "Select Hunk")
end

return {
	"lewis6991/gitsigns.nvim",
	config = function()
		require("gitsigns").setup({ on_attach = on_attach })
		-- Global so that it also works from inside the blame window
		vim.keymap.set("n", "<leader>gb", toggle_blame_window, { desc = "Toggle Blame Window" })
	end,
}
