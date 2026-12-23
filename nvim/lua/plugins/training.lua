-- Treino de motions: ambos começam desligados
return {
  {
    "tris203/precognition.nvim",
    cmd = "Precognition",
    opts = {
      startVisible = false,
      -- Sem as dicas f/F/t/T em cada caractere (poluía demais a linha)
      targetedMotionHints = { enabled = false },
    },
    keys = {
      {
        "<leader>up",
        function()
          require("precognition").toggle()
        end,
        desc = "Dicas de motions",
      },
    },
  },
  {
    "m4xshen/hardtime.nvim",
    cmd = "Hardtime",
    dependencies = { "MunifTanjim/nui.nvim" },
    opts = {
      enabled = false,
      restriction_mode = "hint", -- só sugere, não bloqueia
      disable_mouse = false,
    },
    keys = {
      { "<leader>uh", "<cmd>Hardtime toggle<CR>", desc = "Treino hardtime (jjjj → motion melhor)" },
    },
  },
}
