-- Sincroniza as cores do kitty com o tema ativo do Neovim.
-- Gera ~/.config/kitty/theme.conf (incluído pelo kitty.conf) e aplica ao vivo
-- em todas as instâncias via remote control (sockets em $XDG_RUNTIME_DIR/kitty-*).
local M = {}

local conf_dir = vim.fn.expand("~/.config/kitty")
local theme_conf = conf_dir .. "/theme.conf"

-- Paleta original do kitty.conf, usada com o NeoCyberVim
local neon = {
  foreground = "#E8E8F0",
  background = "#1B1B2A",
  selection_foreground = "#FFFFFF",
  selection_background = "#A700FF",
  url_color = "#00E5FF",
  cursor = "#00FFB3",
  cursor_text_color = "#1B1B2A",
  active_border_color = "#FF007A",
  inactive_border_color = "#25253A",
  active_tab_foreground = "#1B1B2A",
  active_tab_background = "#00FFB3",
  inactive_tab_foreground = "#E8E8F0",
  inactive_tab_background = "#25253A",
  colors = {
    "#11111B", "#FF4D6D", "#00CC8F", "#D4B800", "#4D7CFE", "#A700FF", "#00B8D4", "#C7C7D1",
    "#5B5B70", "#FF6B81", "#00FFB3", "#FFEA00", "#7AA2F7", "#D16DFF", "#00E5FF", "#FFFFFF",
  },
}

local function get(name)
  local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
  return ok and hl or {}
end

local function hex(n)
  return n and string.format("#%06x", n) or nil
end

local function derive()
  local blend = require("theme.highlights").blend
  local colors = {}
  for i = 0, 15 do
    colors[i + 1] = vim.g["terminal_color_" .. i]
  end
  local fg = hex(get("Normal").fg) or colors[8] or "#d0d0d0"
  local bg = hex(get("Normal").bg) or colors[1] or "#1e1e1e"
  local accent = hex(get("Keyword").fg) or hex(get("Function").fg) or fg
  local cursor = hex(get("Cursor").bg) or hex(get("Function").fg) or accent
  local inactive = blend(fg, bg, 0.12)
  local derived = {
    foreground = fg,
    background = bg,
    selection_foreground = hex(get("Visual").fg) or fg,
    selection_background = hex(get("Visual").bg) or blend(fg, bg, 0.25),
    url_color = colors[7] or accent,
    cursor = cursor,
    cursor_text_color = hex(get("Cursor").fg) or bg,
    active_border_color = accent,
    inactive_border_color = inactive,
    active_tab_foreground = bg,
    active_tab_background = accent,
    inactive_tab_foreground = fg,
    inactive_tab_background = inactive,
    colors = colors,
  }
  -- Paletas próprias (theme/build.lua) podem fixar cores do kitty, ex.: automaton.palette.kitty
  local palette = require("theme.build").palettes[vim.g.colors_name or ""]
  if palette and palette.kitty then
    derived = vim.tbl_extend("force", derived, palette.kitty)
  end
  return derived
end

local keys = {
  "foreground",
  "background",
  "selection_foreground",
  "selection_background",
  "url_color",
  "cursor",
  "cursor_text_color",
  "active_border_color",
  "inactive_border_color",
  "active_tab_foreground",
  "active_tab_background",
  "inactive_tab_foreground",
  "inactive_tab_background",
}

local function render(p)
  local lines = { "# Gerado pelo gabinete de temas do Neovim (" .. (vim.g.colors_name or "?") .. "). Não editar." }
  for _, k in ipairs(keys) do
    table.insert(lines, string.format("%-24s %s", k, p[k]))
  end
  for i = 0, 15 do
    if p.colors[i + 1] then
      table.insert(lines, string.format("color%-19d %s", i, p.colors[i + 1]))
    end
  end
  return lines
end

function M.sync()
  if vim.g.theme_kitty_sync == false or vim.fn.executable("kitty") == 0 or vim.fn.isdirectory(conf_dir) == 0 then
    return
  end

  local lines = render(vim.g.colors_name == "NeoCyberVim" and neon or derive())
  local ok, current = pcall(vim.fn.readfile, theme_conf)
  if ok and vim.deep_equal(current, lines) then
    return
  end

  local tmp = theme_conf .. ".tmp"
  if vim.fn.writefile(lines, tmp) ~= 0 or not vim.uv.fs_rename(tmp, theme_conf) then
    return
  end

  local runtime = vim.env.XDG_RUNTIME_DIR or "/tmp"
  for _, sock in ipairs(vim.fn.glob(runtime .. "/kitty-*", false, true)) do
    pcall(vim.system, { "kitty", "@", "--to", "unix:" .. sock, "set-colors", "--all", "--configured", theme_conf }, { text = true })
  end
end

return M
