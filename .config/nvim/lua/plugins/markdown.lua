return {
	{
		"iamcco/markdown-preview.nvim",
		cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
		ft = { "markdown" },
		-- Markdown buffers only, so <F5> keeps starting the debugger elsewhere.
		keys = {
			{ "<F5>", "<cmd>MarkdownPreviewToggle<cr>", ft = "markdown", desc = "Markdown preview" },
		},
		build = function()
			vim.fn["mkdp#util#install"]()
		end,
	},
}
