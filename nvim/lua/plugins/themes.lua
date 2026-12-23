-- Todos os temas carregam sob demanda: o lazy.nvim instala/carrega o plugin
-- quando `:colorscheme <nome>` é chamado. A escolha é feita por lua/theme.
return {
  { "DonJulve/NeoCyberVim", lazy = true },
  { "catppuccin/nvim", name = "catppuccin", lazy = true },
  { "ellisonleao/gruvbox.nvim", name = "gruvbox", lazy = true },
  { "folke/tokyonight.nvim", lazy = true },
  { "rebelot/kanagawa.nvim", lazy = true },
  { "EdenEast/nightfox.nvim", lazy = true },
  { "Mofiqul/dracula.nvim", lazy = true },
}
