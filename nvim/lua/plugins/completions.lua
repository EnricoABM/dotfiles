return {
  "saghen/blink.cmp",
  version = "1.*",
  event = { "InsertEnter", "CmdlineEnter" },
  dependencies = { "rafamadriz/friendly-snippets" },
  ---@module 'blink.cmp'
  ---@type blink.cmp.Config
  opts = {
    keymap = {
      preset = "default",
      -- Setas sempre movem o cursor; navegar no menu com <C-n>/<C-p>
      ["<Up>"] = false,
      ["<Down>"] = false,
      ["<CR>"] = { "accept", "fallback" },
      ["<C-e>"] = { "hide", "fallback" },
      ["<C-b>"] = { "scroll_documentation_up", "fallback" },
      ["<C-d>"] = { "scroll_documentation_down", "fallback" },
      ["<Tab>"] = { "snippet_forward", "fallback" },
      ["<S-Tab>"] = { "snippet_backward", "fallback" },
    },
    completion = {
      list = { selection = { preselect = true, auto_insert = false } },
      menu = { border = "single" },
      documentation = { auto_show = true, auto_show_delay_ms = 200, window = { border = "single" } },
      accept = { auto_brackets = { enabled = true } },
    },
    signature = { enabled = true, window = { border = "single" } },
    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
    },
    fuzzy = { implementation = "prefer_rust_with_warning" },
  },
  opts_extend = { "sources.default" },
}
