-- Paleta "automaton" (especificação Fundamentos): papel, tinta e uma regra —
-- o item selecionado sempre inverte as cores; o vermelho só aparece quando algo pede ação.
--   papel #D1CDB7 · papel-alto #DEDAC8 · faixa #C4BFA6 · grade #C9C4AC
--   linha #8E8A78 · tarja #4E4B42 · tinta #3A382F · alerta #7F3222
return {
  thin_borders = true,
  -- Destaques como nos menus: fundo na cor da tarja, texto em papel-alto
  invert_highlights = true,
  modes = {
    normal = "#4E4B42",
    insert = "#4E4B42",
    visual = "#4E4B42",
    replace = "#4E4B42",
    command = "#4E4B42",
    terminal = "#4E4B42",
  },
  bg = "#DEDAC8", -- papel-alto: fundo das janelas
  bg_alt = "#C4BFA6", -- faixa: statusline, floats
  bg_line = "#C4BFA6", -- faixa: linha do cursor
  border = "#8E8A78", -- linha
  fg = "#3A382F", -- tinta
  fg_dim = "#4E4B42", -- tarja: texto secundário
  fg_faint = "#8E8A78", -- linha: só decoração (números de linha, espaços, hints)
  sel_bg = "#4E4B42",
  sel_fg = "#DEDAC8",
  red = "#7F3222",
  ochre = "#7A5518",
  olive = "#4D5C36",
  slate = "#3C5666",
  teal = "#37605A",
  plum = "#6B4560",
  terminal = {
    "#3A382F", "#7F3222", "#4D5C36", "#7A5518", "#3C5666", "#6B4560", "#37605A", "#5E5A4D",
    "#5E5A4D", "#7F3222", "#4D5C36", "#7A5518", "#3C5666", "#6B4560", "#37605A", "#4E4B42",
  },
  -- Cores do kitty (especificação "Kitty e Starship"); sobrescrevem as derivadas em theme/kitty.lua
  kitty = {
    url_color = "#3C5666",
    cursor = "#3A382F",
    cursor_text_color = "#DEDAC8",
    selection_foreground = "#DEDAC8",
    selection_background = "#4E4B42",
    active_border_color = "#3A382F",
    inactive_border_color = "#8E8A78",
    active_tab_foreground = "#DEDAC8",
    active_tab_background = "#4E4B42",
    inactive_tab_foreground = "#3A382F",
    inactive_tab_background = "#C4BFA6",
  },
}
