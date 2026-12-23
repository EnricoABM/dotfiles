-- Colorscheme "automaton": estética de menu em papel bege, seleção em barra invertida.
local M = {}

function M.load()
  require("theme.build").load("automaton", "light", require("automaton.palette"))
end

return M
