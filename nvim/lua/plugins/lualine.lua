local prose = { markdown = true, text = true, gitcommit = true, tex = true }

local function word_count()
  local wc = vim.fn.wordcount()
  local words = wc.visual_words or wc.words
  return words .. " words"
end

return {
  "nvim-lualine/lualine.nvim",
  event = "VeryLazy",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function(_, opts)
    local ornaments = require("theme.ornaments")
    require("lualine").setup(ornaments.lualine(opts))
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("UserLualineOrnaments", { clear = true }),
      callback = function()
        require("lualine").setup(ornaments.lualine(opts))
      end,
    })
  end,
  opts = {
    options = {
      theme = "auto",
      globalstatus = true,
      disabled_filetypes = { statusline = { "alpha" } },
    },
    sections = {
      lualine_x = {
        {
          word_count,
          cond = function()
            return prose[vim.bo.filetype] == true
          end,
        },
        "encoding",
        "filetype",
      },
    },
  },
}
