-- Cores definidas pelo gabinete de temas (lua/theme/highlights.lua)
local function builtin(name, opts)
  return function()
    local extra = require("theme.ornaments").telescope_opts()
    require("telescope.builtin")[name](vim.tbl_extend("force", extra, opts or {}))
  end
end

return {
  "nvim-telescope/telescope.nvim",
  cmd = "Telescope",
  dependencies = {
    "nvim-lua/plenary.nvim",
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    "nvim-telescope/telescope-ui-select.nvim",
  },
  keys = {
    { "<C-p>", builtin("find_files"), desc = "Busca por nome de arquivos" },
    { "<leader>fp", builtin("find_files", { hidden = true }), desc = "Busca por arquivos (incluindo ocultos)" },
    { "<leader>fg", builtin("live_grep"), desc = "Busca por conteúdo nos arquivos" },
    { "<leader>fw", builtin("grep_string"), desc = "Busca pela palavra sob o cursor" },
    { "<leader>fb", builtin("buffers"), desc = "Lista buffers abertos" },
    { "<leader>fr", builtin("oldfiles"), desc = "Arquivos recentes" },
    { "<leader>fh", builtin("help_tags"), desc = "Busca na ajuda" },
    { "<leader>fd", builtin("diagnostics"), desc = "Diagnósticos do projeto" },
    { "<leader>fk", builtin("keymaps"), desc = "Lista atalhos" },
    { "<leader>f.", builtin("resume"), desc = "Retomar última busca" },
    { "<leader>fc", function() require("cheatsheet").open() end, desc = "Cheatsheet pessoal" },
  },
  init = function()
    -- Telescope assume vim.ui.select assim que for usado pela primeira vez
    ---@diagnostic disable-next-line: duplicate-set-field
    vim.ui.select = function(...)
      require("lazy").load({ plugins = { "telescope.nvim" } })
      return vim.ui.select(...)
    end
  end,
  config = function()
    local telescope = require("telescope")
    telescope.setup({
      defaults = {
        border = true,
        borderchars = {
          prompt = { " ", " ", " ", " ", " ", " ", " ", " " },
          results = { " ", "▐", "▄", "▌", "▌", "▐", "▟", "▙" },
          preview = { " ", " ", " ", " ", " ", " ", " ", " " },
        },
        prompt_prefix = " ❯ ",
        selection_caret = "❯ ",
        sorting_strategy = "ascending",
        layout_config = {
          horizontal = {
            prompt_position = "top",
            preview_width = 0.55,
          },
        },
        vimgrep_arguments = {
          "rg",
          "--color=never",
          "--no-heading",
          "--with-filename",
          "--line-number",
          "--column",
          "--smart-case",
          "--hidden",
          "--glob",
          "!**/.git/*",
        },
      },
      extensions = {
        ["ui-select"] = { require("telescope.themes").get_dropdown() },
      },
    })

    pcall(telescope.load_extension, "fzf")
    telescope.load_extension("ui-select")
  end,
}
