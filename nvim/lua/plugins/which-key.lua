return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  keys = {
    {
      "<leader>?",
      function()
        require("which-key").show({ global = false })
      end,
      desc = "Atalhos deste buffer",
    },
    {
      "<leader>K",
      function()
        require("which-key").show({ global = true })
      end,
      desc = "Todos os atalhos",
    },
  },
  opts = {
    preset = "modern",
    win = {
      border = "single",
      padding = { 1, 2 },
      title = true,
    },
    plugins = {
      marks = true, -- ' e ` mostram suas marks
      registers = true, -- " e <C-r> mostram os registros
      spelling = { enabled = true, suggestions = 20 }, -- z= sugestões
      presets = {
        operators = true, -- d, c, y, >, ... mostram ajuda
        motions = true, -- motions após um operador (w, b, e, f, t, %...)
        text_objects = true, -- iw, ap, i", a( ...
        windows = true, -- <C-w>
        nav = true, -- [, ], g...
        z = true, -- folds e scroll
        g = true,
      },
    },
    spec = {
      { "<leader>b", group = "Buffers" },
      { "<leader>c", group = "Código" },
      { "<leader>d", group = "Debug" },
      { "<leader>f", group = "Busca" },
      { "<leader>g", group = "Git" },
      { "<leader>j", group = "Java" },
      { "<leader>s", group = "Splits" },
      { "<leader>t", group = "Terminal" },
      { "<leader>u", group = "Interface" },
      { "<leader>x", group = "Diagnósticos" },
      { "g", group = "Ir para / LSP" },
      { "z", group = "Folds e scroll" },
      { "[", group = "Anterior" },
      { "]", group = "Próximo" },
      { "<C-w>", group = "Janelas" },
    },
  },
}
