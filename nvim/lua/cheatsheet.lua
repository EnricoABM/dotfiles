-- Cheatsheet pessoal: edite esta tabela à vontade.
-- Abra com <leader>fc ou :Cheatsheet (pesquisa por tecla, categoria ou descrição).
-- Formato: { "Categoria", "teclas", "descrição" }
local M = {}

M.items = {
  -- Movimento
  { "Motion", "w / b / e", "Próxima palavra / palavra anterior / fim da palavra" },
  { "Motion", "W / B / E", "Igual, mas palavra = até o próximo espaço" },
  { "Motion", "0 / ^ / $", "Início da linha / 1º caractere / fim da linha" },
  { "Motion", "f{c} / t{c}", "Pular até / antes do caractere c na linha (; repete, , volta)" },
  { "Motion", "F{c} / T{c}", "Igual, para trás" },
  { "Motion", "%", "Pular para o par ( ) [ ] { }" },
  { "Motion", "gg / G / 42G", "Início / fim do arquivo / linha 42" },
  { "Motion", "{ / }", "Parágrafo anterior / próximo" },
  { "Motion", "H / M / L", "Topo / meio / base da tela" },
  { "Motion", "<C-d> / <C-u>", "Meia tela para baixo / cima" },
  { "Motion", "zz / zt / zb", "Centralizar linha / no topo / na base" },
  { "Motion", "* / #", "Buscar palavra sob o cursor (frente / trás)" },
  { "Motion", "<C-o> / <C-i>", "Voltar / avançar no histórico de saltos" },
  { "Motion", "gi", "Voltar ao último lugar onde inseriu texto" },

  -- Text objects (use com d, c, y, v)
  { "Text object", "ciw", "Trocar palavra inteira" },
  { "Text object", 'ci" / ca"', "Trocar dentro das aspas / incluindo as aspas" },
  { "Text object", "di( / da(", "Apagar dentro dos parênteses / com eles" },
  { "Text object", "dit / cit", "Apagar / trocar conteúdo de tag HTML" },
  { "Text object", "yap", "Copiar parágrafo" },
  { "Text object", "vih", "Selecionar hunk do git (gitsigns)" },

  -- Edição
  { "Edição", ".", "Repetir última alteração" },
  { "Edição", "u / <C-r>", "Desfazer / refazer" },
  { "Edição", "o / O", "Nova linha abaixo / acima" },
  { "Edição", "A / I", "Inserir no fim / início da linha" },
  { "Edição", "C / D", "Trocar / apagar até o fim da linha" },
  { "Edição", "J", "Juntar linha de baixo" },
  { "Edição", ">> / << (visual: > <)", "Indentar / desindentar" },
  { "Edição", "gcc / gc (visual)", "Comentar linha / seleção" },
  { "Edição", "~ / gU / gu", "Alternar caixa / MAIÚSCULA / minúscula" },
  { "Edição", "<C-a> / <C-x>", "Incrementar / decrementar número" },
  { "Edição", "xp / ddp", "Trocar dois caracteres / duas linhas" },

  -- Visual
  { "Visual", "v / V / <C-v>", "Visual por caractere / linha / bloco" },
  { "Visual", "gv", "Reselecionar última seleção" },
  { "Visual", "<C-v> + I/A + <Esc>", "Inserir texto em várias linhas" },
  { "Visual", "o", "Ir para a outra ponta da seleção" },

  -- Macros, registros, marks
  { "Macro", "qa ... q", "Gravar macro no registro a" },
  { "Macro", "@a / @@ / 10@a", "Executar macro / repetir / 10 vezes" },
  { "Registro", '"ayy / "ap', "Copiar para / colar do registro a" },
  { "Registro", '"0p', "Colar o último yank (ignora o que foi apagado)" },
  { "Registro", "<C-r>a (insert)", "Colar registro a no modo inserção" },
  { "Mark", "ma / 'a / `a", "Criar mark a / ir à linha / à posição exata" },

  -- Busca e substituição
  { "Busca", "/texto  n / N", "Buscar / próximo / anterior" },
  { "Busca", ":%s/a/b/g", "Substituir a por b no arquivo" },
  { "Busca", ":%s/a/b/gc", "Substituir confirmando cada um" },
  { "Busca", ":g/padrão/d", "Apagar todas as linhas com padrão" },
  { "Busca", ":noh / <Esc>", "Limpar destaque da busca" },

  -- Janelas e buffers
  { "Janela", "<C-h/j/k/l>", "Mover foco entre splits" },
  { "Janela", "<leader>sv / <leader>sh", "Split vertical / horizontal" },
  { "Janela", "<C-w>= / <C-w>o / <C-w>q", "Igualar / só esta / fechar" },
  { "Buffer", "<leader>fb", "Listar buffers abertos" },
  { "Buffer", ":e arquivo / :w / :q", "Abrir / salvar / sair" },

  -- LSP e diagnósticos
  { "LSP", "K", "Documentação do símbolo (o que faz)" },
  { "LSP", "gl / <leader>cd", "Mostrar o ERRO da linha" },
  { "LSP", "<leader>cy", "Copiar erro da linha" },
  { "LSP", "<leader>ud", "Alternar erro completo embaixo da linha" },
  { "LSP", "[d / ]d", "Erro anterior / próximo" },
  { "LSP", "gd / gD / gi / gr", "Definição / declaração / implementação / referências" },
  { "LSP", "<leader>ca / <leader>cr", "Ação de código / renomear" },
  { "LSP", "<leader>xx / <leader>xX", "Trouble: erros do projeto / do buffer" },

  -- Busca (Telescope)
  { "Telescope", "<C-p> / <leader>fg", "Arquivos por nome / por conteúdo" },
  { "Telescope", "<leader>fk", "Listar todos os atalhos" },
  { "Telescope", "<leader>f.", "Retomar última busca" },

  -- Ajuda
  { "Ajuda", "<leader>? / <leader>K", "Atalhos do buffer / todos (which-key)" },
  { "Ajuda", "<leader>up / <leader>uh", "Dicas de motions / treino hardtime" },
  { "Ajuda", ":h assunto", "Ajuda do vim (ex.: :h text-objects)" },
}

function M.open()
  local pickers = require("telescope.pickers")
  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local actions = require("telescope.actions")
  local state = require("telescope.actions.state")
  local entry_display = require("telescope.pickers.entry_display")

  local displayer = entry_display.create({
    separator = "  ",
    items = { { width = 12 }, { width = 28 }, { remaining = true } },
  })

  local ok, ornaments = pcall(require, "theme.ornaments")
  local opts = ok and ornaments.telescope_opts() or {}

  pickers
    .new(opts, {
      prompt_title = "Cheatsheet",
      finder = finders.new_table({
        results = M.items,
        entry_maker = function(item)
          return {
            value = item,
            ordinal = table.concat(item, " "),
            display = function(e)
              return displayer({
                { e.value[1], "TelescopeResultsComment" },
                { e.value[2], "TelescopeResultsIdentifier" },
                e.value[3],
              })
            end,
          }
        end,
      }),
      sorter = conf.generic_sorter(opts),
      attach_mappings = function(bufnr)
        actions.select_default:replace(function()
          local sel = state.get_selected_entry()
          actions.close(bufnr)
          if sel then
            vim.notify(sel.value[2] .. "  →  " .. sel.value[3], vim.log.levels.INFO, { title = sel.value[1] })
          end
        end)
        return true
      end,
    })
    :find()
end

vim.api.nvim_create_user_command("Cheatsheet", M.open, { desc = "Abrir cheatsheet pessoal" })

return M
