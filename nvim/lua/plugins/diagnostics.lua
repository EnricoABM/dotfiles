return {
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", desc = "Diagnósticos do projeto" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", desc = "Diagnósticos do buffer" },
      { "<leader>xs", "<cmd>Trouble symbols toggle focus=false<CR>", desc = "Símbolos do arquivo" },
      { "<leader>xl", "<cmd>Trouble lsp toggle focus=false win.position=right<CR>", desc = "Definições/referências (LSP)" },
      { "<leader>xq", "<cmd>Trouble qflist toggle<CR>", desc = "Lista quickfix" },
      { "<leader>xt", "<cmd>Trouble todo toggle<CR>", desc = "TODOs do projeto" },
    },
  },
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    cmd = { "TodoTrouble", "TodoTelescope" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      { "]t", function() require("todo-comments").jump_next() end, desc = "Próximo TODO" },
      { "[t", function() require("todo-comments").jump_prev() end, desc = "TODO anterior" },
      { "<leader>ft", "<cmd>TodoTelescope<CR>", desc = "Busca TODOs" },
    },
  },
}
