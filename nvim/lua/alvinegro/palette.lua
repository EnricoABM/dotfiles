-- Paleta "alvinegro": preto e branco, sintaxe em tons de cinza,
-- cor apenas onde é funcional (erro, aviso, git).
local styles = {
  functions = { bold = true },
  strings = { italic = true },
  types = { italic = true },
}

local M = {}

M.dark = {
  bg = "#0A0A0A",
  bg_alt = "#161616",
  bg_line = "#1C1C1C",
  border = "#3A3A3A",
  fg = "#F2F2F2",
  fg_dim = "#8A8A8A",
  fg_faint = "#4A4A4A",
  sel_bg = "#F2F2F2",
  sel_fg = "#0A0A0A",
  -- sintaxe em cinza (nomes das chaves seguem o construtor)
  olive = "#A8A8A8", -- strings
  ochre = "#D4D4D4", -- números
  slate = "#FFFFFF", -- funções
  teal = "#C4C4C4", -- tipos
  plum = "#BDBDBD", -- constantes
  red = "#E5484D",
  diag = { error = "#E5484D", warn = "#E6C547", info = "#9A9A9A", hint = "#7A7A7A" },
  git = { add = "#46A758", change = "#9A9A9A", delete = "#E5484D" },
  styles = styles,
  modes = { normal = "#F2F2F2", insert = "#8A8A8A", visual = "#BDBDBD", replace = "#E5484D", command = "#D4D4D4", terminal = "#A8A8A8" },
  terminal = {
    "#0A0A0A", "#E5484D", "#46A758", "#E6C547", "#8A8A8A", "#A8A8A8", "#BDBDBD", "#D4D4D4",
    "#4A4A4A", "#F06A6E", "#65BA75", "#F0D46A", "#A3A3A3", "#BFBFBF", "#D0D0D0", "#FFFFFF",
  },
}

M.light = {
  bg = "#FAFAFA",
  bg_alt = "#EDEDED",
  bg_line = "#F2F2F2",
  border = "#C4C4C4",
  fg = "#0A0A0A",
  fg_dim = "#6E6E6E",
  fg_faint = "#B4B4B4",
  sel_bg = "#0A0A0A",
  sel_fg = "#FAFAFA",
  olive = "#555555",
  ochre = "#2E2E2E",
  slate = "#000000",
  teal = "#3C3C3C",
  plum = "#444444",
  red = "#C62828",
  diag = { error = "#C62828", warn = "#B8860B", info = "#616161", hint = "#8A8A8A" },
  git = { add = "#2E7D32", change = "#757575", delete = "#C62828" },
  styles = styles,
  modes = { normal = "#0A0A0A", insert = "#6E6E6E", visual = "#444444", replace = "#C62828", command = "#2E2E2E", terminal = "#555555" },
  terminal = {
    "#0A0A0A", "#C62828", "#2E7D32", "#B8860B", "#555555", "#444444", "#3C3C3C", "#D4D4D4",
    "#6E6E6E", "#D84343", "#43914A", "#CC9A1E", "#6E6E6E", "#5A5A5A", "#525252", "#FAFAFA",
  },
}

return M
