-- Ornamentos de layout por tema. Cada tema define só o que quer mudar;
-- o resto mantém o visual padrão.
local M = {}

local thin = { "─", "│", "─", "│", "┌", "┐", "┘", "└" }

local function automaton_header()
  local v = vim.version()
  return {
    "┌──────────────────────────────────────────┐",
    ("│  ■  SISTEMA DE EDIÇÃO             v%s  │"):format(string.format("%d.%-2d", v.major, v.minor)),
    "│     UNIDADE: NVIM   ·   STATUS: ONLINE   │",
    "└──────────────────────────────────────────┘",
  }
end

local function alvinegro_header()
  local stripes = "████    ████    ████    ████    ████"
  local title = "   E D I T O R   A L V I N E G R O  "
  return { stripes, stripes, title, stripes, stripes }
end

local function footer_stats(fmt)
  return function(stats)
    if not stats then
      return nil
    end
    return string.format(fmt, stats.loaded, stats.count, stats.startuptime)
  end
end

local styles = {
  automaton = {
    telescope = { prompt_prefix = " ■ ", selection_caret = "▶ ", entry_prefix = "  ", borderchars = { prompt = thin, results = thin, preview = thin } },
    lualine = {
      section_separators = { left = "", right = "" },
      component_separators = { left = "│", right = "│" },
      mode_fmt = function(s)
        return "■ " .. s:upper()
      end,
    },
    header = automaton_header,
    footer = function(stats)
      if not stats then
        return "■ INICIALIZANDO MÓDULOS..."
      end
      return string.format("■ %d/%d MÓDULOS CARREGADOS  ·  %.2f ms", stats.loaded, stats.count, stats.startuptime)
    end,
    button = function(text)
      return "■ " .. text:gsub("^%S+%s+", "")
    end,
  },
  alvinegro = {
    lualine = {
      section_separators = { left = "", right = "" },
      component_separators = { left = "│", right = "│" },
      mode_fmt = function(s)
        return " " .. s:upper() .. " "
      end,
    },
    header = alvinegro_header,
    footer = footer_stats("%d/%d plugins  ·  %.2f ms"),
  },
}
styles["alvinegro-claro"] = styles.alvinegro

local function current()
  return styles[vim.g.colors_name or ""]
end

function M.active()
  return current() ~= nil
end

--- Opções extras para pickers do Telescope
function M.telescope_opts()
  local s = current()
  return s and s.telescope and vim.deepcopy(s.telescope) or {}
end

--- Opções do lualine (base + ornamentos do tema ativo)
function M.lualine(base)
  local opts = vim.deepcopy(base)
  local s = current()
  if s and s.lualine then
    opts.options.section_separators = s.lualine.section_separators
    opts.options.component_separators = s.lualine.component_separators
    opts.sections = opts.sections or {}
    opts.sections.lualine_a = { { "mode", fmt = s.lualine.mode_fmt } }
  end
  return opts
end

--- Cabeçalho do dashboard; nil quando o tema não tem versão própria
function M.dashboard_header()
  local s = current()
  return s and s.header and s.header() or nil
end

function M.dashboard_footer(stats)
  local s = current()
  return s and s.footer and s.footer(stats) or nil
end

function M.button_label(text)
  local s = current()
  return s and s.button and s.button(text) or text
end

return M
