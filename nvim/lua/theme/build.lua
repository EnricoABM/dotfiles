-- Construtor genérico de colorschemes a partir de uma paleta.
-- Usado por automaton, alvinegro e alvinegro-claro.
local M = {}

M.palettes = {}

function M.blend(a, b, alpha)
  local function rgb(c)
    return tonumber(c:sub(2, 3), 16), tonumber(c:sub(4, 5), 16), tonumber(c:sub(6, 7), 16)
  end
  local ar, ag, ab = rgb(a)
  local br, bg, bb = rgb(b)
  local mix = function(x, y)
    return math.floor(alpha * x + (1 - alpha) * y + 0.5)
  end
  return string.format("#%02x%02x%02x", mix(ar, br), mix(ag, bg), mix(ab, bb))
end

function M.groups(c)
  local tint = function(color)
    return M.blend(color, c.bg, 0.15)
  end
  local inv = { fg = c.sel_fg, bg = c.sel_bg }
  local d = c.diag or { error = c.red, warn = c.ochre, info = c.slate, hint = c.teal }
  local g = c.git or { add = c.olive, change = c.slate, delete = c.red }

  return {
    -- Editor
    Normal = { fg = c.fg, bg = c.bg },
    NormalNC = { fg = c.fg, bg = c.bg },
    NormalFloat = { fg = c.fg, bg = c.bg_alt },
    FloatBorder = { fg = c.border, bg = c.bg_alt },
    FloatTitle = { fg = c.sel_fg, bg = c.sel_bg, bold = true },
    Cursor = { fg = c.bg, bg = c.fg },
    lCursor = { link = "Cursor" },
    TermCursor = { link = "Cursor" },
    CursorLine = { bg = c.bg_line },
    CursorColumn = { bg = c.bg_line },
    ColorColumn = { bg = c.bg_line },
    CursorLineNr = { fg = c.fg, bold = true },
    LineNr = { fg = c.fg_faint },
    SignColumn = { bg = c.bg },
    FoldColumn = { fg = c.fg_faint, bg = c.bg },
    Folded = { fg = c.fg_dim, bg = c.bg_alt, italic = true },
    EndOfBuffer = { fg = c.bg },
    NonText = { fg = c.fg_faint },
    Whitespace = { fg = c.fg_faint },
    SpecialKey = { fg = c.fg_faint },
    Conceal = { fg = c.fg_dim },
    Visual = inv,
    VisualNOS = inv,
    Search = { fg = c.bg, bg = c.ochre },
    IncSearch = { fg = c.sel_fg, bg = c.sel_bg, bold = true },
    CurSearch = { link = "IncSearch" },
    Substitute = { fg = c.bg, bg = d.error },
    MatchParen = { fg = c.fg, bg = c.fg_faint, bold = true },
    Pmenu = { fg = c.fg, bg = c.bg_alt },
    PmenuSel = { fg = c.sel_fg, bg = c.sel_bg, bold = true },
    PmenuSbar = { bg = c.bg_alt },
    PmenuThumb = { bg = c.border },
    PmenuKind = { fg = c.fg_dim, bg = c.bg_alt },
    PmenuExtra = { fg = c.fg_dim, bg = c.bg_alt },
    StatusLine = { fg = c.fg, bg = c.bg_alt },
    StatusLineNC = { fg = c.fg_dim, bg = c.bg_alt },
    TabLine = { fg = c.fg_dim, bg = c.bg_alt },
    TabLineFill = { bg = c.bg_alt },
    TabLineSel = { fg = c.sel_fg, bg = c.sel_bg, bold = true },
    WinSeparator = { fg = c.border },
    VertSplit = { link = "WinSeparator" },
    WinBar = { fg = c.fg, bold = true },
    WinBarNC = { fg = c.fg_dim },
    Title = { fg = c.fg, bold = true },
    Directory = { fg = c.fg, bold = true },
    ModeMsg = { fg = c.fg, bold = true },
    MoreMsg = { fg = c.olive, bold = true },
    Question = { fg = c.slate },
    ErrorMsg = { fg = d.error, bold = true },
    WarningMsg = { fg = d.warn, bold = true },
    QuickFixLine = { bg = c.bg_line, bold = true },
    WildMenu = { link = "PmenuSel" },
    MsgArea = { fg = c.fg, bg = c.bg },
    DiffAdd = { bg = tint(g.add) },
    DiffChange = { bg = tint(g.change) },
    DiffDelete = { fg = g.delete, bg = tint(g.delete) },
    DiffText = { bg = M.blend(g.change, c.bg, 0.3), bold = true },
    SpellBad = { sp = d.error, undercurl = true },
    SpellCap = { sp = d.warn, undercurl = true },
    SpellLocal = { sp = d.info, undercurl = true },
    SpellRare = { sp = c.plum, undercurl = true },

    -- Sintaxe
    Comment = { fg = c.fg_dim, italic = true },
    Constant = { fg = c.plum },
    String = { fg = c.olive },
    Character = { fg = c.olive },
    Number = { fg = c.ochre },
    Boolean = { fg = c.ochre, bold = true },
    Float = { fg = c.ochre },
    Identifier = { fg = c.fg },
    Function = { fg = c.slate },
    Statement = { fg = c.fg, bold = true },
    Keyword = { fg = c.fg, bold = true },
    Conditional = { link = "Keyword" },
    Repeat = { link = "Keyword" },
    Label = { fg = c.teal },
    Operator = { fg = c.fg_dim },
    Exception = { fg = d.error, bold = true },
    PreProc = { fg = c.plum },
    Include = { fg = c.fg, bold = true },
    Type = { fg = c.teal },
    StorageClass = { fg = c.fg, bold = true },
    Structure = { fg = c.teal },
    Special = { fg = c.plum },
    SpecialComment = { fg = c.fg_dim, bold = true },
    Delimiter = { fg = c.fg_dim },
    Tag = { fg = c.slate },
    Underlined = { underline = true },
    Error = { fg = d.error },
    Todo = { fg = c.bg, bg = c.fg, bold = true },

    -- Treesitter
    ["@variable"] = { fg = c.fg },
    ["@variable.builtin"] = { fg = c.plum, italic = true },
    ["@variable.parameter"] = { fg = c.fg, italic = true },
    ["@variable.member"] = { fg = c.fg },
    ["@property"] = { fg = c.fg },
    ["@constant"] = { link = "Constant" },
    ["@constant.builtin"] = { fg = c.plum, bold = true },
    ["@module"] = { fg = c.teal },
    ["@string"] = { link = "String" },
    ["@string.escape"] = { fg = c.plum },
    ["@string.regexp"] = { fg = c.plum },
    ["@string.special.url"] = { fg = c.slate, underline = true },
    ["@number"] = { link = "Number" },
    ["@boolean"] = { link = "Boolean" },
    ["@function"] = { link = "Function" },
    ["@function.builtin"] = { fg = c.slate, italic = true },
    ["@function.call"] = { fg = c.slate },
    ["@function.method"] = { fg = c.slate },
    ["@function.method.call"] = { fg = c.slate },
    ["@constructor"] = { fg = c.teal, bold = true },
    ["@keyword"] = { link = "Keyword" },
    ["@keyword.return"] = { fg = c.fg, bold = true },
    ["@keyword.exception"] = { link = "Exception" },
    ["@keyword.import"] = { link = "Include" },
    ["@operator"] = { link = "Operator" },
    ["@punctuation"] = { fg = c.fg_dim },
    ["@punctuation.bracket"] = { fg = c.fg_dim },
    ["@punctuation.delimiter"] = { fg = c.fg_dim },
    ["@type"] = { link = "Type" },
    ["@type.builtin"] = { fg = c.teal, italic = true },
    ["@attribute"] = { fg = c.plum },
    ["@tag"] = { fg = c.slate },
    ["@tag.attribute"] = { fg = c.teal },
    ["@tag.delimiter"] = { fg = c.fg_dim },
    ["@comment"] = { link = "Comment" },
    ["@comment.todo"] = { link = "Todo" },
    ["@comment.error"] = { fg = c.bg, bg = d.error, bold = true },
    ["@comment.warning"] = { fg = c.bg, bg = d.warn, bold = true },
    ["@comment.note"] = { fg = c.bg, bg = d.info, bold = true },
    ["@markup.heading"] = { fg = c.fg, bold = true },
    ["@markup.strong"] = { bold = true },
    ["@markup.italic"] = { italic = true },
    ["@markup.strikethrough"] = { strikethrough = true },
    ["@markup.link"] = { fg = c.slate },
    ["@markup.link.url"] = { fg = c.slate, underline = true },
    ["@markup.raw"] = { fg = c.teal, bg = c.bg_alt },
    ["@markup.list"] = { fg = c.fg_dim },
    ["@markup.quote"] = { fg = c.fg_dim, italic = true },
    ["@diff.plus"] = { fg = g.add },
    ["@diff.minus"] = { fg = g.delete },
    ["@diff.delta"] = { fg = g.change },
    ["@lsp.type.class"] = { link = "@type" },
    ["@lsp.type.enum"] = { link = "@type" },
    ["@lsp.type.interface"] = { link = "@type" },
    ["@lsp.type.namespace"] = { link = "@module" },
    ["@lsp.type.parameter"] = { link = "@variable.parameter" },
    ["@lsp.type.property"] = { link = "@property" },
    ["@lsp.type.variable"] = {},
    ["@lsp.type.function"] = { link = "@function" },
    ["@lsp.type.method"] = { link = "@function.method" },
    ["@lsp.mod.deprecated"] = { strikethrough = true },

    -- Diagnósticos / LSP
    DiagnosticError = { fg = d.error },
    DiagnosticWarn = { fg = d.warn },
    DiagnosticInfo = { fg = d.info },
    DiagnosticHint = { fg = d.hint },
    DiagnosticOk = { fg = c.olive },
    DiagnosticVirtualTextError = { fg = d.error, bg = tint(d.error) },
    DiagnosticVirtualTextWarn = { fg = d.warn, bg = tint(d.warn) },
    DiagnosticVirtualTextInfo = { fg = d.info, bg = tint(d.info) },
    DiagnosticVirtualTextHint = { fg = d.hint, bg = tint(d.hint) },
    DiagnosticUnderlineError = { sp = d.error, undercurl = true },
    DiagnosticUnderlineWarn = { sp = d.warn, undercurl = true },
    DiagnosticUnderlineInfo = { sp = d.info, undercurl = true },
    DiagnosticUnderlineHint = { sp = d.hint, undercurl = true },
    DiagnosticUnnecessary = { fg = c.fg_faint },
    LspReferenceText = { bg = c.bg_line },
    LspReferenceRead = { bg = c.bg_line },
    LspReferenceWrite = { bg = c.bg_line, underline = true },
    LspInlayHint = { fg = c.fg_faint, italic = true },
    LspSignatureActiveParameter = { fg = c.sel_fg, bg = c.sel_bg },

    -- Git
    Added = { fg = g.add },
    Changed = { fg = g.change },
    Removed = { fg = g.delete },
    GitSignsAdd = { fg = g.add },
    GitSignsChange = { fg = g.change },
    GitSignsDelete = { fg = g.delete },
    GitSignsCurrentLineBlame = { fg = c.fg_faint, italic = true },

    -- Neo-tree
    NeoTreeNormal = { fg = c.fg, bg = c.bg_alt },
    NeoTreeNormalNC = { fg = c.fg, bg = c.bg_alt },
    NeoTreeEndOfBuffer = { fg = c.bg_alt, bg = c.bg_alt },
    NeoTreeWinSeparator = { fg = c.border, bg = c.bg },
    NeoTreeCursorLine = { fg = c.sel_fg, bg = c.sel_bg, bold = true },
    NeoTreeDirectoryName = { fg = c.fg, bold = true },
    NeoTreeDirectoryIcon = { fg = c.fg_dim },
    NeoTreeRootName = { fg = c.fg, bold = true, underline = true },
    NeoTreeFileName = { fg = c.fg },
    NeoTreeIndentMarker = { fg = c.fg_faint },
    NeoTreeGitModified = { fg = g.change },
    NeoTreeGitAdded = { fg = g.add },
    NeoTreeGitUntracked = { fg = c.ochre },
    NeoTreeGitDeleted = { fg = g.delete },
    NeoTreeDotfile = { fg = c.fg_dim },

    -- blink.cmp
    BlinkCmpMenu = { fg = c.fg, bg = c.bg_alt },
    BlinkCmpMenuBorder = { fg = c.border, bg = c.bg_alt },
    BlinkCmpMenuSelection = { fg = c.sel_fg, bg = c.sel_bg, bold = true },
    BlinkCmpLabelMatch = { fg = c.fg, bold = true, underline = true },
    BlinkCmpKind = { fg = c.fg_dim },
    BlinkCmpLabelDetail = { fg = c.fg_dim },
    BlinkCmpLabelDescription = { fg = c.fg_dim },
    BlinkCmpDoc = { fg = c.fg, bg = c.bg_alt },
    BlinkCmpDocBorder = { fg = c.border, bg = c.bg_alt },
    BlinkCmpSignatureHelp = { fg = c.fg, bg = c.bg_alt },
    BlinkCmpSignatureHelpBorder = { fg = c.border, bg = c.bg_alt },
    BlinkCmpGhostText = { fg = c.fg_faint, italic = true },

    -- which-key
    WhichKey = { fg = c.fg, bold = true },
    WhichKeyGroup = { fg = c.slate },
    WhichKeyDesc = { fg = c.fg },
    WhichKeySeparator = { fg = c.fg_faint },
    WhichKeyNormal = { bg = c.bg_alt },
    WhichKeyBorder = { fg = c.border, bg = c.bg_alt },
    WhichKeyTitle = { fg = c.sel_fg, bg = c.sel_bg, bold = true },
    WhichKeyValue = { fg = c.fg_dim },

    -- Trouble / Todo / Flash
    TroubleNormal = { fg = c.fg, bg = c.bg_alt },
    TroubleNormalNC = { fg = c.fg, bg = c.bg_alt },
    TodoBgTODO = { fg = c.bg, bg = c.fg, bold = true },
    TodoFgTODO = { fg = c.fg },
    TodoBgFIX = { fg = c.bg, bg = d.error, bold = true },
    TodoFgFIX = { fg = d.error },
    TodoBgWARN = { fg = c.bg, bg = d.warn, bold = true },
    TodoFgWARN = { fg = d.warn },
    TodoBgNOTE = { fg = c.bg, bg = d.info, bold = true },
    TodoFgNOTE = { fg = d.info },
    FlashLabel = { fg = c.sel_fg, bg = d.error, bold = true },
    FlashMatch = { fg = c.fg, bg = c.bg_alt },
    FlashCurrent = { fg = c.bg, bg = d.warn },
    FlashBackdrop = { fg = c.fg_faint },

    -- Indent / Markdown / Dashboard / DAP
    IblIndent = { fg = M.blend(c.fg_faint, c.bg, 0.5) },
    IblScope = { fg = c.fg_dim },
    RenderMarkdownH1Bg = { fg = c.sel_fg, bg = c.sel_bg, bold = true },
    RenderMarkdownH2Bg = { bg = M.blend(c.fg, c.bg, 0.2) },
    RenderMarkdownH3Bg = { bg = M.blend(c.fg, c.bg, 0.12) },
    RenderMarkdownH4Bg = { bg = c.bg_alt },
    RenderMarkdownH5Bg = { bg = c.bg_alt },
    RenderMarkdownH6Bg = { bg = c.bg_alt },
    RenderMarkdownCode = { bg = c.bg_alt },
    AlphaHeader = { fg = c.fg, bold = true },
    AlphaButtons = { fg = c.fg },
    AlphaShortcut = { fg = c.fg, bold = true },
    AlphaFooter = { fg = c.fg_dim, italic = true },
    DapBreakpoint = { fg = d.error },
    DapStopped = { fg = g.add },
  }
end

-- Estilos extras por categoria (c.styles), para diferenciar sintaxe sem cor
local style_targets = {
  functions = { "^Function$", "^@function", "^@constructor" },
  strings = { "^String$", "^@string$", "^Character$" },
  types = { "^Type$", "^@type", "^Structure$" },
  keywords = { "^Keyword$", "^Statement$", "^@keyword" },
  comments = { "^Comment$" },
}

local function apply_styles(groups, styles)
  if not styles then
    return groups
  end
  for category, extra in pairs(styles) do
    for name, val in pairs(groups) do
      if not val.link then
        for _, pat in ipairs(style_targets[category] or {}) do
          if name:find(pat) then
            groups[name] = vim.tbl_extend("force", val, extra)
            break
          end
        end
      end
    end
  end
  return groups
end

-- Converte todo destaque com fundo colorido em barra invertida (sel_bg/sel_fg)
local function invert_highlights(groups, c)
  local accents = {}
  for _, color in ipairs({ c.red, c.ochre, c.olive, c.slate, c.teal, c.plum }) do
    accents[color:lower()] = true
  end
  for _, tbl in ipairs({ c.diag or {}, c.git or {} }) do
    for _, color in pairs(tbl) do
      accents[color:lower()] = true
    end
  end
  for name, val in pairs(groups) do
    if val.bg and accents[val.bg:lower()] then
      groups[name] = vim.tbl_extend("force", val, { fg = c.sel_fg, bg = c.sel_bg, bold = true })
    end
  end
  return groups
end

function M.load(name, background, c)
  if vim.g.colors_name then
    vim.cmd("hi clear")
  end
  vim.o.background = background
  vim.o.termguicolors = true
  vim.g.colors_name = name
  M.palettes[name] = c

  for i, color in ipairs(c.terminal) do
    vim.g["terminal_color_" .. (i - 1)] = color
  end
  local groups = apply_styles(M.groups(c), c.styles)
  if c.invert_highlights then
    groups = invert_highlights(groups, c)
  end
  for group, val in pairs(groups) do
    vim.api.nvim_set_hl(0, group, val)
  end
end

--- Paleta do tema construído ativo (ou nil)
function M.palette(name)
  return M.palettes[name or vim.g.colors_name]
end

--- Tema do lualine a partir da paleta (bloco "a" invertido, seções chapadas)
function M.lualine(c)
  local modes = c.modes or {}
  local function mode(bg)
    return {
      a = { fg = c.sel_fg, bg = bg, gui = "bold" },
      b = { fg = c.fg, bg = c.bg_alt },
      c = { fg = c.fg, bg = c.bg },
    }
  end
  return {
    normal = mode(modes.normal or c.sel_bg),
    insert = mode(modes.insert or c.slate),
    visual = mode(modes.visual or c.ochre),
    replace = mode(modes.replace or c.red),
    command = mode(modes.command or c.olive),
    terminal = mode(modes.terminal or c.teal),
    inactive = {
      a = { fg = c.fg_dim, bg = c.bg_alt },
      b = { fg = c.fg_dim, bg = c.bg_alt },
      c = { fg = c.fg_dim, bg = c.bg },
    },
  }
end

return M
