vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.mouse = "a"
opt.clipboard = "unnamedplus"

opt.expandtab = true
opt.tabstop = 4
opt.softtabstop = 4
opt.shiftwidth = 4
opt.smartindent = true

opt.wrap = false
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.splitbelow = true
opt.splitright = true

opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split"
opt.completeopt = { "menu", "menuone", "noselect" }
opt.updatetime = 250
opt.timeoutlen = 300

opt.foldlevel = 99
opt.foldlevelstart = 99

opt.undofile = true
opt.swapfile = false
opt.backup = false

opt.list = true
opt.listchars = {
  tab = "» ",
  trail = "·",
  nbsp = "␣",
}

vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Focar janela acima" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Focar janela abaixo" })
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Focar janela à esquerda" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Focar janela à direita" })
vim.keymap.set("n", "<leader>sv", "<cmd>vsplit<CR>", { desc = "Criar split vertical" })
vim.keymap.set("n", "<leader>sh", "<cmd>split<CR>", { desc = "Criar split horizontal" })
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Limpar busca" })
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Sair do modo terminal" })

-- Cmdline e mensagens nativos (experimental no nvim 0.12); substitui o fine-cmdline
pcall(function()
  require("vim._core.ui2").enable({})
end)

vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Destacar texto copiado",
  callback = function()
    vim.hl.on_yank({ timeout = 150 })
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  desc = "Usar dois espaços no ecossistema web",
  pattern = {
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
    "html",
    "css",
    "scss",
    "json",
    "jsonc",
    "yaml",
  },
  callback = function()
    vim.opt_local.tabstop = 2
    vim.opt_local.softtabstop = 2
    vim.opt_local.shiftwidth = 2
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  desc = "Usar quatro espaços em Java e Python",
  pattern = { "java", "python" },
  callback = function()
    vim.opt_local.tabstop = 4
    vim.opt_local.softtabstop = 4
    vim.opt_local.shiftwidth = 4
  end,
})
