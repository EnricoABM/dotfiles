return {
  {
    "akinsho/bufferline.nvim",
    version = "*",
    event = "VeryLazy",
    dependencies = "nvim-tree/nvim-web-devicons",
    keys = {
      { "<S-h>", "<cmd>BufferLineCyclePrev<CR>", desc = "Buffer anterior" },
      { "<S-l>", "<cmd>BufferLineCycleNext<CR>", desc = "Próximo buffer" },
      { "<leader>bp", "<cmd>BufferLineTogglePin<CR>", desc = "Fixar/desafixar buffer" },
      { "<leader>bo", "<cmd>BufferLineCloseOthers<CR>", desc = "Fechar os outros buffers" },
      { "<leader>bj", "<cmd>BufferLinePick<CR>", desc = "Escolher buffer" },
    },
    opts = {
      options = {
        mode = "buffers",
        diagnostics = "nvim_lsp",
        separator_style = "thin",
        close_command = function(n)
          require("bufdelete").bufdelete(n, false)
        end,
        offsets = {
          { filetype = "neo-tree", text = "Explorador", highlight = "Directory", separator = true },
        },
      },
    },
  },
  {
    "famiu/bufdelete.nvim",
    cmd = { "Bdelete", "Bwipeout" },
    keys = {
      { "<leader>q", "<cmd>Bdelete<CR>", desc = "Fechar buffer atual sem fechar janela" },
    },
  },
}
