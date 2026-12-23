-- Cores do Telescope e do dashboard derivadas do tema ativo.
local M = {}

local function get(name)
  local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
  return ok and hl or {}
end

local function hex(n)
  return n and string.format("#%06x", n) or nil
end

local function rgb(c)
  c = c:gsub("#", "")
  return tonumber(c:sub(1, 2), 16), tonumber(c:sub(3, 4), 16), tonumber(c:sub(5, 6), 16)
end

--- Mistura duas cores hex; alpha = peso de `a` (0..1)
function M.blend(a, b, alpha)
  local ar, ag, ab = rgb(a)
  local br, bg, bb = rgb(b)
  local mix = function(x, y)
    return math.floor(alpha * x + (1 - alpha) * y + 0.5)
  end
  return string.format("#%02x%02x%02x", mix(ar, br), mix(ag, bg), mix(ab, bb))
end

local neon = {
  bg_dark = "#1B1B2A",
  bg_normal = "#22223b",
  bg_select = "#3a2d5c",
  fg = "#ebdbb2",
  title = "#FF007A",
  prefix = "#00FFB3",
  preview = "#A700FF",
  select_fg = "#FFEA00",
  caret = "#00FFB3",
  header = "#FF007A",
  buttons = "#E8E8F0",
  shortcut = "#00FFB3",
  footer = "#A700FF",
}

local function derive()
  local light = vim.o.background == "light"
  local normal = get("Normal")
  local float = get("NormalFloat")
  local fg = hex(normal.fg) or (light and "#202020" or "#d0d0d0")
  local base = hex(float.bg) or hex(normal.bg) or (light and "#f0f0f0" or "#1e1e1e")
  local accent1 = hex(get("Keyword").fg) or hex(get("Function").fg) or fg
  local accent2 = hex(get("String").fg) or accent1
  local accent3 = hex(get("Function").fg) or accent1
  local special = hex(get("Special").fg) or accent2
  local visual = hex(get("Visual").bg) or M.blend(fg, base, 0.2)
  local shade = "#000000"

  return {
    bg_dark = M.blend(shade, base, light and 0.06 or 0.18),
    bg_normal = base,
    bg_select = visual,
    fg = fg,
    title = accent1,
    prefix = accent2,
    preview = accent3,
    select_fg = special,
    caret = accent2,
    header = accent1,
    buttons = fg,
    shortcut = accent2,
    footer = hex(get("Comment").fg) or accent3,
  }
end

-- Temas criados com lua/theme/build.lua: seleção e títulos em barra invertida
local function from_palette(c)
  return {
    bg_dark = c.thin_borders and c.bg_alt or c.bg,
    bg_normal = c.bg_alt,
    bg_select = c.sel_bg,
    fg = c.fg,
    title = c.sel_bg,
    title_fg = c.sel_fg,
    prefix = c.fg,
    preview = c.sel_bg,
    select_fg = c.sel_fg,
    caret = c.sel_fg,
    border = c.thin_borders and c.border or nil,
    header = c.fg,
    buttons = c.fg,
    shortcut = c.fg,
    footer = c.fg_dim,
  }
end

function M.apply()
  local name = vim.g.colors_name
  local built = require("theme.build").palette(name)
  local p = name == "NeoCyberVim" and neon or built and from_palette(built) or derive()
  -- títulos: texto na cor do fundo, exceto quando a paleta define title_fg
  local tfg = p.title_fg or p.bg_dark
  -- bordas: "bloco" (cor do fundo) por padrão; linha fina quando a paleta define border
  local pborder = p.border or p.bg_dark
  local rborder = p.border or p.bg_dark
  local hl = function(name, val)
    vim.api.nvim_set_hl(0, name, val)
  end

  -- Telescope (visual "bloco": bordas na cor do fundo)
  hl("TelescopeNormal", { bg = p.bg_normal, fg = p.fg })
  hl("TelescopeResultsBorder", { bg = p.bg_normal, fg = rborder })
  hl("TelescopeTitle", { bg = p.title, fg = tfg, bold = true })
  hl("TelescopeResultsTitle", { bg = p.title, fg = tfg, bold = true })
  hl("TelescopePromptNormal", { bg = p.bg_dark, fg = p.fg })
  hl("TelescopePromptBorder", { bg = p.bg_dark, fg = pborder })
  hl("TelescopePromptTitle", { bg = p.title, fg = tfg, bold = true })
  hl("TelescopePromptPrefix", { bg = p.bg_dark, fg = p.prefix, bold = true })
  hl("TelescopePreviewNormal", { bg = p.bg_dark, fg = p.fg })
  hl("TelescopePreviewBorder", { bg = p.bg_dark, fg = pborder })
  hl("TelescopePreviewTitle", { bg = p.preview, fg = tfg, bold = true })
  hl("TelescopeSelection", { bg = p.bg_select, fg = p.select_fg, bold = true })
  hl("TelescopeSelectionCaret", { bg = p.bg_select, fg = p.caret })

  -- Dashboard
  hl("AlphaHeader", { fg = p.header, bold = true })
  hl("AlphaButtons", { fg = p.buttons })
  hl("AlphaShortcut", { fg = p.shortcut, bold = true })
  hl("AlphaFooter", { fg = p.footer, italic = true })
end

return M
