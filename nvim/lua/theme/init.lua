-- Gabinete de temas: troca, preview, persistência, transparência e claro/escuro.
local M = {}

local DEFAULT = "NeoCyberVim"
local state_file = vim.fn.stdpath("state") .. "/theme.json"

local function entry(id, colorscheme, background, pair)
  return { id = id, colorscheme = colorscheme or id, background = background or "dark", pair = pair }
end

M.registry = {
  entry("NeoCyberVim"),
  entry("catppuccin-mocha", nil, "dark", "catppuccin-latte"),
  entry("catppuccin-macchiato", nil, "dark", "catppuccin-latte"),
  entry("catppuccin-frappe", nil, "dark", "catppuccin-latte"),
  entry("catppuccin-latte", nil, "light", "catppuccin-mocha"),
  entry("gruvbox-dark", "gruvbox", "dark", "gruvbox-light"),
  entry("gruvbox-light", "gruvbox", "light", "gruvbox-dark"),
  entry("tokyonight-night", nil, "dark", "tokyonight-day"),
  entry("tokyonight-storm", nil, "dark", "tokyonight-day"),
  entry("tokyonight-moon", nil, "dark", "tokyonight-day"),
  entry("tokyonight-day", nil, "light", "tokyonight-night"),
  entry("kanagawa-wave", nil, "dark", "kanagawa-lotus"),
  entry("kanagawa-dragon", nil, "dark", "kanagawa-lotus"),
  entry("kanagawa-lotus", nil, "light", "kanagawa-wave"),
  entry("nightfox", nil, "dark", "dayfox"),
  entry("carbonfox", nil, "dark", "dayfox"),
  entry("duskfox", nil, "dark", "dayfox"),
  entry("nordfox", nil, "dark", "dayfox"),
  entry("terafox", nil, "dark", "dayfox"),
  entry("dayfox", nil, "light", "nightfox"),
  entry("dawnfox", nil, "light", "nightfox"),
  entry("dracula"),
  entry("dracula-soft"),
  entry("automaton", nil, "light"),
  entry("alvinegro", nil, "dark", "alvinegro-claro"),
  entry("alvinegro-claro", nil, "light", "alvinegro"),
}

local by_id = {}
for _, e in ipairs(M.registry) do
  by_id[e.id] = e
end

M.state = { id = DEFAULT, transparent = false }

local function load_state()
  local ok, data = pcall(function()
    return vim.json.decode(table.concat(vim.fn.readfile(state_file), "\n"))
  end)
  if ok and type(data) == "table" then
    if by_id[data.id] then
      M.state.id = data.id
    end
    M.state.transparent = data.transparent == true
  end
end

local function save_state()
  pcall(vim.fn.writefile, { vim.json.encode(M.state) }, state_file)
end

local transparent_groups = {
  "Normal",
  "NormalNC",
  "SignColumn",
  "EndOfBuffer",
  "FoldColumn",
  "LineNr",
  "CursorLineNr",
  "StatusLine",
  "StatusLineNC",
  "NeoTreeNormal",
  "NeoTreeNormalNC",
  "NeoTreeEndOfBuffer",
}

local function apply_transparency()
  if not M.state.transparent then
    return
  end
  for _, name in ipairs(transparent_groups) do
    local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
    if ok then
      hl.bg = nil
      hl.ctermbg = nil
      vim.api.nvim_set_hl(0, name, hl)
    end
  end
end

--- Aplica um tema do registro. opts.save = true persiste a escolha.
function M.apply(id, opts)
  opts = opts or {}
  local e = by_id[id]
  if not e then
    vim.notify("Tema desconhecido: " .. tostring(id), vim.log.levels.ERROR)
    return false
  end
  vim.o.background = e.background
  local ok, err = pcall(vim.cmd.colorscheme, e.colorscheme)
  if not ok then
    vim.notify("Falha ao aplicar " .. id .. ": " .. tostring(err), vim.log.levels.ERROR)
    return false
  end
  M.current = id
  if opts.save then
    M.state.id = id
    save_state()
  end
  return true
end

function M.toggle_transparent()
  M.state.transparent = not M.state.transparent
  save_state()
  M.apply(M.current or M.state.id)
  vim.notify("Transparência " .. (M.state.transparent and "ativada" or "desativada"))
end

function M.toggle_background()
  local e = by_id[M.current or M.state.id]
  if not (e and e.pair) then
    vim.notify((e and e.id or "Este tema") .. " não tem variante clara/escura", vim.log.levels.WARN)
    return
  end
  M.apply(e.pair, { save = true })
end

function M.pick()
  local ok = pcall(require, "telescope")
  if not ok then
    require("lazy").load({ plugins = { "telescope.nvim" } })
  end
  local pickers = require("telescope.pickers")
  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local actions = require("telescope.actions")
  local action_state = require("telescope.actions.state")

  local original = M.current or M.state.id
  local chosen = false

  local function preview()
    local sel = action_state.get_selected_entry()
    if sel then
      M.apply(sel.value)
    end
  end

  pickers
    .new(require("telescope.themes").get_dropdown(vim.tbl_extend("force", { previewer = false }, require("theme.ornaments").telescope_opts())), {
      prompt_title = "Gabinete de temas",
      finder = finders.new_table({
        results = vim.tbl_map(function(e)
          return e.id
        end, M.registry),
        entry_maker = function(id)
          local e = by_id[id]
          local mark = id == original and "● " or "  "
          local tag = e.background == "light" and " (claro)" or ""
          return { value = id, ordinal = id, display = mark .. id .. tag }
        end,
      }),
      sorter = conf.generic_sorter({}),
      attach_mappings = function(bufnr, map)
        local next_ = actions.move_selection_next:enhance({ post = preview })
        local prev_ = actions.move_selection_previous:enhance({ post = preview })
        for _, mode in ipairs({ "i", "n" }) do
          map(mode, "<Down>", next_)
          map(mode, "<Up>", prev_)
          map(mode, "<C-n>", next_)
          map(mode, "<C-p>", prev_)
          map(mode, "<C-j>", next_)
          map(mode, "<C-k>", prev_)
        end
        map("n", "j", next_)
        map("n", "k", prev_)

        actions.select_default:replace(function()
          local sel = action_state.get_selected_entry()
          chosen = true
          actions.close(bufnr)
          if sel then
            M.apply(sel.value, { save = true })
          end
        end)
        actions.close:enhance({
          post = function()
            if not chosen then
              M.apply(original)
            end
          end,
        })
        return true
      end,
    })
    :find()
end

function M.setup()
  load_state()

  vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("UserThemeCabinet", { clear = true }),
    callback = function()
      apply_transparency()
      require("theme.highlights").apply()
      require("theme.kitty").sync()
      require("theme.claude").sync()
    end,
  })

  if not M.apply(M.state.id) then
    M.apply(DEFAULT)
  end

  vim.api.nvim_create_user_command("Tema", function(args)
    if args.args == "" then
      M.pick()
    else
      M.apply(args.args, { save = true })
    end
  end, {
    nargs = "?",
    desc = "Trocar tema (sem argumento abre o gabinete)",
    complete = function(lead)
      local ids = vim.tbl_filter(function(id)
        return id:find(lead, 1, true) == 1
      end, vim.tbl_keys(by_id))
      table.sort(ids)
      return ids
    end,
  })
  vim.api.nvim_create_user_command("TemaTransparencia", M.toggle_transparent, { desc = "Alternar fundo transparente" })
  vim.api.nvim_create_user_command("TemaClaroEscuro", M.toggle_background, { desc = "Alternar variante clara/escura" })

  vim.keymap.set("n", "<leader>ut", M.pick, { desc = "Gabinete de temas" })
  vim.keymap.set("n", "<leader>uT", M.toggle_transparent, { desc = "Alternar transparência" })
  vim.keymap.set("n", "<leader>ub", M.toggle_background, { desc = "Alternar claro/escuro" })
end

return M
