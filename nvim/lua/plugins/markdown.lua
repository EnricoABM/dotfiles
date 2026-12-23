return {
	"MeanderingProgrammer/render-markdown.nvim",
	-- Carrega antes do FileType (via ft, o lazy redispara o FileType e o undo_ftplugin do markdown gera E31)
	event = { "BufReadPre *.md", "BufNewFile *.md" },
	cmd = "RenderMarkdown",
	dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.nvim" },
	---@module 'render-markdown'
	---@type render.md.UserConfig
	opts = {},
}
