return {
	"nvim-neo-tree/neo-tree.nvim",
	branch = "v3.x",
	cmd = "Neotree",
	keys = {
		{ "<C-e>", "<cmd>Neotree toggle reveal<CR>", desc = "Alternar explorador de arquivos" },
	},
	init = function()
		-- Com o netrw desativado, abre o neo-tree quando o nvim recebe um diretório
		vim.api.nvim_create_autocmd("BufEnter", {
			group = vim.api.nvim_create_augroup("UserNeotreeStart", { clear = true }),
			desc = "Abrir neo-tree ao abrir um diretório",
			once = true,
			callback = function()
				if package.loaded["neo-tree"] then
					return
				end
				local stats = vim.uv.fs_stat(vim.fn.argv(0) --[[@as string]])
				if stats and stats.type == "directory" then
					require("neo-tree")
				end
			end,
		})
	end,
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-tree/nvim-web-devicons",
		"MunifTanjim/nui.nvim",
	},
	config = function()
		require("neo-tree").setup({
			close_if_last_window = true,
			enable_git_status = true,
			enable_diagnostics = true,
			window = {
				width = 34,
				mappings = {
					["<space>"] = "none",
				},
			},
			filesystem = {
				hijack_netrw_behavior = "open_current",
				follow_current_file = { enabled = true },
				use_libuv_file_watcher = true,
				filtered_items = {
					visible = true,
					hide_dotfiles = false,
					hide_gitignored = true,
				},
			},
		})
	end,
}
