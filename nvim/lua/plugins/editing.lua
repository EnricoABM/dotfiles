return {
  {
    -- Já instalado como dependência do render-markdown
    "nvim-mini/mini.nvim",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      -- sa{motion}{char} adiciona, sd{char} remove, sr{old}{new} troca. Ex.: saiw" / sd" / sr"'
      require("mini.surround").setup()
    end,
  },
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash: saltar" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash: selecionar nó (treesitter)" },
      { "r", mode = "o", function() require("flash").remote() end, desc = "Flash: operação remota" },
      { "<C-s>", mode = "c", function() require("flash").toggle() end, desc = "Flash: alternar na busca" },
    },
  },
}
