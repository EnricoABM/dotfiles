-- Faz o Claude Code usar as cores ANSI do terminal (que seguem o tema via kitty),
-- alternando entre "light-ansi" e "dark-ansi" conforme o background do tema.
local M = {}

M.path = vim.fn.expand("~/.claude/settings.json")

function M.sync()
  if vim.g.theme_claude_sync == false or vim.fn.filereadable(M.path) == 0 then
    return
  end
  local target = vim.o.background == "light" and "light-ansi" or "dark-ansi"

  local ok, lines = pcall(vim.fn.readfile, M.path, "b")
  if not ok then
    return
  end
  local text = table.concat(lines, "\n")
  local current = text:match('"theme"%s*:%s*"([^"]*)"')
  if not current or current == target then
    return
  end

  -- Troca só o valor da chave, preservando o resto do arquivo
  local new = text:gsub('("theme"%s*:%s*")[^"]*(")', "%1" .. target .. "%2", 1)
  local tmp = M.path .. ".tmp"
  if vim.fn.writefile(vim.split(new, "\n", { plain = true }), tmp, "b") == 0 then
    vim.uv.fs_rename(tmp, M.path)
  end
end

return M
