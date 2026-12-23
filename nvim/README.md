# Neovim

Configuração pessoal do Neovim em Lua, gerenciada pelo [lazy.nvim](https://github.com/folke/lazy.nvim).
Foco em desenvolvimento web (TS/JS, HTML, CSS, Tailwind), Python, Lua e Java, com um "gabinete de temas"
próprio que sincroniza as cores com o kitty e o Claude Code.

Tecla líder: **`<Space>`**.

## Requisitos

- Neovim **0.12+** (usa `vim.lsp.config` e o cmdline nativo experimental `vim._core.ui2`)
- `git`, `make` e um compilador C (telescope-fzf-native e parsers do treesitter)
- `ripgrep` (busca do Telescope)
- Uma [Nerd Font](https://www.nerdfonts.com/) no terminal
- `node`/`npm` (prettier e vários LSPs instalados pelo Mason)
- JDK 17+ para Java (jdtls)
- Opcional: [kitty](https://sw.kovidgoyal.net/kitty/) com remote control, para sincronizar as cores do terminal

Na primeira abertura o lazy.nvim se instala sozinho e baixa os plugins; o Mason instala os LSPs e
formatadores listados abaixo.

## Estrutura de pastas

```
nvim/
├── init.lua                 # Bootstrap do lazy.nvim, carrega opções, plugins e o tema
├── lazy-lock.json           # Versões fixadas dos plugins
├── colors/                  # Colorschemes próprios (:colorscheme <nome>)
│   ├── alvinegro.lua
│   ├── alvinegro-claro.lua
│   └── automaton.lua
├── ftplugin/
│   └── java.lua             # Inicia o jdtls (LSP + debug + testes) e atalhos <leader>j
└── lua/
    ├── vim-options.lua      # Opções, atalhos gerais e autocmds (indentação por linguagem, yank)
    ├── cheatsheet.lua       # Cheatsheet pessoal de motions/atalhos (:Cheatsheet)
    ├── plugins/             # Um arquivo por plugin/assunto, importados pelo lazy.nvim
    ├── theme/               # Gabinete de temas
    │   ├── init.lua         #   registro, seletor com preview, persistência, :Tema
    │   ├── build.lua        #   gera colorschemes a partir de uma paleta
    │   ├── highlights.lua   #   cores do Telescope e do dashboard derivadas do tema
    │   ├── ornaments.lua    #   bordas, header e lualine por tema
    │   ├── kitty.lua        #   gera ~/.config/kitty/theme.conf e aplica ao vivo
    │   └── claude.lua       #   alterna o Claude Code entre light-ansi/dark-ansi
    ├── alvinegro/palette.lua    # Paleta preto e branco (escura e clara)
    ├── automaton/               # Paleta bege "menu de papel"
    └── lualine/themes/          # Temas da lualine para os colorschemes próprios
```

## Plugins

### Interface

| Plugin | Função |
| --- | --- |
| [alpha-nvim](https://github.com/goolord/alpha-nvim) | Tela inicial com atalhos rápidos e tempo de carregamento |
| [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim) | Barra de status (contagem de palavras em markdown/texto) |
| [bufferline.nvim](https://github.com/akinsho/bufferline.nvim) | Buffers abertos como abas, com diagnósticos |
| [bufdelete.nvim](https://github.com/famiu/bufdelete.nvim) | Fecha buffer sem fechar a janela |
| [neo-tree.nvim](https://github.com/nvim-neo-tree/neo-tree.nvim) | Explorador de arquivos (abre sozinho ao passar um diretório) |
| [which-key.nvim](https://github.com/folke/which-key.nvim) | Mostra os atalhos disponíveis enquanto você digita |
| [indent-blankline.nvim](https://github.com/lukas-reineke/indent-blankline.nvim) | Guias de indentação e destaque do escopo atual |
| [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim) | Terminal flutuante, horizontal ou vertical |
| [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim) | Renderiza markdown dentro do buffer |
| [nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons) | Ícones de arquivo |

### Busca e navegação

| Plugin | Função |
| --- | --- |
| [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) | Busca de arquivos, texto, buffers, ajuda, atalhos |
| [telescope-fzf-native](https://github.com/nvim-telescope/telescope-fzf-native.nvim) | Ordenação fzf mais rápida |
| [telescope-ui-select](https://github.com/nvim-telescope/telescope-ui-select.nvim) | `vim.ui.select` (ex.: code actions) no Telescope |
| [flash.nvim](https://github.com/folke/flash.nvim) | Saltos rápidos pela tela (`s`, `S`) |

### Código e LSP

| Plugin | Função |
| --- | --- |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | Configuração dos servidores LSP |
| [mason.nvim](https://github.com/mason-org/mason.nvim) + mason-lspconfig + mason-tool-installer | Instala LSPs, formatadores e adaptadores de debug |
| [blink.cmp](https://github.com/saghen/blink.cmp) + friendly-snippets | Autocomplete (LSP, caminhos, snippets, buffer) e assinatura de funções |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | Realce, indentação e folds por sintaxe |
| [conform.nvim](https://github.com/stevearc/conform.nvim) | Formatação (também ao salvar) |
| [trouble.nvim](https://github.com/folke/trouble.nvim) | Lista de diagnósticos, símbolos, referências e quickfix |
| [todo-comments.nvim](https://github.com/folke/todo-comments.nvim) | Destaca e lista `TODO`, `FIXME` etc. |
| [nvim-autopairs](https://github.com/windwp/nvim-autopairs) | Fecha `()`, `[]`, `{}`, aspas |
| [nvim-ts-autotag](https://github.com/windwp/nvim-ts-autotag) | Fecha/renomeia tags HTML/JSX |
| [mini.surround](https://github.com/nvim-mini/mini.nvim) | Adiciona/remove/troca delimitadores ao redor do texto |
| [nvim-jdtls](https://github.com/mfussenegger/nvim-jdtls) | Suporte completo a Java (iniciado por `ftplugin/java.lua`) |

**LSPs instalados:** basedpyright, ruff, vtsls, eslint, html, cssls, tailwindcss, emmet_language_server, lua_ls, jdtls.
**Formatadores:** stylua (Lua), ruff (Python), prettier (JS/TS, HTML, CSS, JSON, YAML, Markdown, GraphQL).

### Git

| Plugin | Função |
| --- | --- |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | Sinais de alteração, stage/reset de hunks, blame |
| [vim-fugitive](https://github.com/tpope/vim-fugitive) | Comandos Git completos (`:Git`) |

### Debug

| Plugin | Função |
| --- | --- |
| [nvim-dap](https://github.com/mfussenegger/nvim-dap) | Cliente de debug (DAP) |
| [nvim-dap-ui](https://github.com/rcarriga/nvim-dap-ui) + nvim-nio | Painéis de debug, abrem e fecham sozinhos |

### Treino de motions (desligados por padrão)

| Plugin | Função |
| --- | --- |
| [precognition.nvim](https://github.com/tris203/precognition.nvim) | Mostra dicas de motions na linha |
| [hardtime.nvim](https://github.com/m4xshen/hardtime.nvim) | Sugere motions melhores (modo dica, não bloqueia) |

### Temas

NeoCyberVim (padrão), catppuccin, gruvbox, tokyonight, kanagawa, nightfox, dracula, todos carregados sob demanda,
mais os próprios **alvinegro**, **alvinegro-claro** e **automaton**.

## Comandos principais

| Comando | Função |
| --- | --- |
| `:Tema [nome]` | Troca o tema; sem argumento abre o gabinete com preview |
| `:TemaTransparencia` | Liga/desliga o fundo transparente |
| `:TemaClaroEscuro` | Alterna entre a variante clara e a escura do tema |
| `:Cheatsheet` | Abre o cheatsheet pessoal |
| `:Lazy` | Gerenciador de plugins |
| `:Mason` | Gerenciador de LSPs e ferramentas |
| `:ConformInfo` | Formatadores ativos no buffer |
| `:Git` / `:G` | Fugitive |
| `:Trouble` | Painéis de diagnósticos |
| `:TodoTelescope` | Busca TODOs |
| `:Neotree` | Explorador de arquivos |
| `:RenderMarkdown` | Liga/desliga a renderização de markdown |
| `:Precognition` / `:Hardtime` | Treino de motions |

## Atalhos

`<leader>?` mostra os atalhos do buffer atual, `<leader>K` mostra todos e `<leader>fc` abre o cheatsheet.

### Geral e janelas

| Atalho | Ação |
| --- | --- |
| `<C-h/j/k/l>` | Mover o foco entre janelas |
| `<leader>sv` / `<leader>sh` | Split vertical / horizontal |
| `<Esc>` | Limpar destaque da busca |
| `<C-e>` | Alternar explorador de arquivos |
| `<S-h>` / `<S-l>` | Buffer anterior / próximo |
| `<leader>q` | Fechar buffer atual |
| `<leader>bp` / `<leader>bo` / `<leader>bj` | Fixar buffer / fechar os outros / escolher buffer |
| `s` / `S` | Flash: saltar / selecionar nó do treesitter |

### Busca (Telescope)

| Atalho | Ação |
| --- | --- |
| `<C-p>` | Arquivos por nome |
| `<leader>fp` | Arquivos, incluindo ocultos |
| `<leader>fg` | Texto nos arquivos (live grep) |
| `<leader>fw` | Palavra sob o cursor |
| `<leader>fb` / `<leader>fr` | Buffers abertos / arquivos recentes |
| `<leader>fh` / `<leader>fk` | Ajuda / atalhos |
| `<leader>fd` / `<leader>ft` | Diagnósticos / TODOs |
| `<leader>f.` | Retomar a última busca |

### LSP e código

| Atalho | Ação |
| --- | --- |
| `gd` / `gD` / `gi` / `gr` | Definição / declaração / implementação / referências |
| `K` | Documentação |
| `<leader>cr` | Renomear símbolo |
| `<leader>ca` | Ação de código |
| `<leader>cf` | Formatar arquivo ou seleção |
| `gl` / `<leader>cd` | Erro da linha em janela flutuante |
| `<leader>cy` | Copiar o erro da linha para o clipboard |
| `[d` / `]d` | Diagnóstico anterior / próximo |
| `<leader>ci` | Ligar/desligar dicas de tipo (inlay hints) |
| `<leader>ud` | Alternar erro completo embaixo da linha |
| `<leader>xx` / `<leader>xX` | Diagnósticos do projeto / do buffer (Trouble) |
| `<leader>xs` / `<leader>xl` | Símbolos / definições e referências (Trouble) |
| `<leader>xq` / `<leader>xt` | Quickfix / TODOs (Trouble) |
| `[t` / `]t` | TODO anterior / próximo |
| `<M-e>` (Insert) | Envolver texto com um par (autopairs) |
| `sa` / `sd` / `sr` | Adicionar / remover / trocar delimitador (ex.: `saiw"`, `sd"`, `sr"'`) |

### Autocomplete (Insert)

| Atalho | Ação |
| --- | --- |
| `<C-n>` / `<C-p>` | Próximo / anterior item do menu |
| `<CR>` | Aceitar sugestão |
| `<C-e>` | Fechar o menu |
| `<C-space>` | Abrir o menu ou a documentação |
| `<C-b>` / `<C-d>` | Rolar a documentação |
| `<Tab>` / `<S-Tab>` | Avançar / voltar no snippet |

As setas `↑`/`↓` sempre movem o cursor e não navegam no menu.

### Git

| Atalho | Ação |
| --- | --- |
| `<leader>gg` | Status do Git (fugitive) |
| `]h` / `[h` | Próximo / anterior hunk |
| `<leader>gs` / `<leader>gr` | Stage / desfazer hunk (ou linhas selecionadas) |
| `<leader>gS` / `<leader>gR` | Stage / desfazer o arquivo inteiro |
| `<leader>gp` | Ver alterações do hunk |
| `<leader>gb` / `<leader>gt` | Blame da linha / blame em linha contínuo |
| `<leader>gd` | Diff do arquivo |
| `ih` | Text object do hunk (ex.: `vih`, `dih`) |

### Debug

| Atalho | Ação |
| --- | --- |
| `<leader>db` / `<leader>dB` | Breakpoint / breakpoint condicional |
| `<leader>dc` | Iniciar ou continuar |
| `<leader>di` / `<leader>do` / `<leader>dO` | Entrar / próxima linha / sair da função |
| `<leader>dr` | REPL de debug |
| `<leader>du` | Alternar a interface de debug |
| `<leader>dx` | Encerrar |

### Java (somente em arquivos `.java`)

| Atalho | Ação |
| --- | --- |
| `<leader>jo` | Organizar imports |
| `<leader>jv` | Extrair variável (normal ou visual) |
| `<leader>jm` | Extrair método (visual) |
| `<leader>jt` / `<leader>jT` | Testar método / classe |
| `<leader>ju` | Atualizar configuração do projeto |

### Terminal

| Atalho | Ação |
| --- | --- |
| `<C-\>` | Alternar terminal (flutuante) |
| `<leader>tf` / `<leader>th` / `<leader>tv` | Terminal flutuante / horizontal / vertical |
| `<Esc><Esc>` | Sair do modo terminal |

### Interface e temas

| Atalho | Ação |
| --- | --- |
| `<leader>ut` | Gabinete de temas (preview ao navegar) |
| `<leader>uT` | Alternar transparência |
| `<leader>ub` | Alternar claro/escuro |
| `<leader>up` | Dicas de motions (precognition) |
| `<leader>uh` | Treino hardtime |

## Gabinete de temas

O tema escolhido fica salvo em `stdpath("state")/theme.json` e volta na próxima sessão. Ao trocar de tema:

- Telescope, dashboard, lualine e bordas se ajustam ao tema (`lua/theme/highlights.lua` e `ornaments.lua`);
- o kitty recebe as mesmas cores ao vivo (`lua/theme/kitty.lua` gera `~/.config/kitty/theme.conf`);
- o Claude Code alterna entre `light-ansi` e `dark-ansi` conforme o fundo (`lua/theme/claude.lua`).

Para criar um tema próprio, escreva uma paleta como `lua/alvinegro/palette.lua`, crie
`colors/<nome>.lua` chamando `require("theme.build").load(...)` e registre o tema em
`M.registry` de `lua/theme/init.lua`.
