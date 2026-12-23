return {
  "akinsho/toggleterm.nvim",
  version = "*",
  cmd = { "ToggleTerm", "TermExec" },
  keys = {
    { [[<C-\>]], desc = "Alternar terminal" },
    { "<leader>tf", "<cmd>ToggleTerm direction=float<CR>", desc = "Terminal flutuante" },
    { "<leader>th", "<cmd>ToggleTerm size=15 direction=horizontal<CR>", desc = "Terminal horizontal" },
    { "<leader>tv", "<cmd>ToggleTerm size=80 direction=vertical<CR>", desc = "Terminal vertical" },
  },
  opts = {
    open_mapping = [[<C-\>]],
    direction = "float",
    float_opts = { border = "single" },
    shade_terminals = false,
  },
}
