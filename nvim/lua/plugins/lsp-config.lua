return {
  "neovim/nvim-lspconfig",
  dependencies = {
    "mason-org/mason.nvim",
    "mason-org/mason-lspconfig.nvim",
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    "saghen/blink.cmp",
  },
  event = { "BufReadPre", "BufNewFile" },
  cmd = { "Mason", "MasonInstall", "MasonUpdate" },
  config = function()
    require("mason").setup({
      ui = { border = "single" },
    })

    require("mason-lspconfig").setup({
      ensure_installed = {
        "basedpyright",
        "ruff",
        "vtsls",
        "eslint",
        "html",
        "cssls",
        "tailwindcss",
        "emmet_language_server",
        "lua_ls",
        "jdtls",
      },
      -- Java é iniciado exclusivamente pelo ftplugin/java.lua.
      automatic_enable = false,
    })

    require("mason-tool-installer").setup({
      ensure_installed = {
        "stylua",
        "prettier",
        "java-debug-adapter",
        "java-test",
      },
    })

    local capabilities = require("blink.cmp").get_lsp_capabilities()
    local web_filetypes = {
      "css",
      "eruby",
      "html",
      "javascript",
      "javascriptreact",
      "less",
      "sass",
      "scss",
      "svelte",
      "typescript",
      "typescriptreact",
      "vue",
    }

    local servers = {
      basedpyright = {
        settings = {
          basedpyright = {
            analysis = {
              autoImportCompletions = true,
              diagnosticMode = "openFilesOnly",
              typeCheckingMode = "standard",
            },
          },
        },
      },
      ruff = {
        on_attach = function(client)
          client.server_capabilities.hoverProvider = false
        end,
      },
      vtsls = {
        settings = {
          complete_function_calls = true,
          vtsls = { autoUseWorkspaceTsdk = true },
          typescript = {
            updateImportsOnFileMove = { enabled = "always" },
            inlayHints = {
              parameterNames = { enabled = "literals" },
              parameterTypes = { enabled = true },
              variableTypes = { enabled = true },
              propertyDeclarationTypes = { enabled = true },
              functionLikeReturnTypes = { enabled = true },
            },
          },
          javascript = {
            updateImportsOnFileMove = { enabled = "always" },
          },
        },
      },
      eslint = {},
      html = {},
      cssls = {},
      tailwindcss = {},
      emmet_language_server = {
        filetypes = web_filetypes,
      },
      lua_ls = {
        settings = {
          Lua = {
            diagnostics = { globals = { "vim" } },
            workspace = { checkThirdParty = false },
          },
        },
      },
    }

    for name, config in pairs(servers) do
      config.capabilities = capabilities
      vim.lsp.config(name, config)
      vim.lsp.enable(name)
    end

    vim.diagnostic.config({
      severity_sort = true,
      underline = true,
      update_in_insert = false,
      virtual_text = { spacing = 2, source = "if_many" },
      float = { border = "single", source = true },
      signs = {
        text = {
          [vim.diagnostic.severity.ERROR] = "",
          [vim.diagnostic.severity.WARN] = "",
          [vim.diagnostic.severity.INFO] = "",
          [vim.diagnostic.severity.HINT] = "",
        },
      },
    })

    -- Alterna entre virtual_text (cortado) e o erro completo embaixo da linha do cursor
    vim.keymap.set("n", "<leader>ud", function()
      local on = vim.diagnostic.config().virtual_lines
      if on then
        vim.diagnostic.config({ virtual_lines = false, virtual_text = { spacing = 2, source = "if_many" } })
      else
        vim.diagnostic.config({ virtual_lines = { current_line = true }, virtual_text = false })
      end
    end, { desc = "Alternar erro completo na linha" })

    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
      callback = function(event)
        local opts = { buffer = event.buf }
        local map = function(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, vim.tbl_extend("force", opts, { desc = desc }))
        end

        map("n", "gd", vim.lsp.buf.definition, "Ir para definição")
        map("n", "gD", vim.lsp.buf.declaration, "Ir para declaração")
        map("n", "gi", vim.lsp.buf.implementation, "Ir para implementação")
        map("n", "gr", vim.lsp.buf.references, "Listar referências")
        map("n", "K", vim.lsp.buf.hover, "Exibir documentação")
        map("n", "<leader>cr", vim.lsp.buf.rename, "Renomear símbolo")
        map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Ação de código")
        map("n", "<leader>cd", vim.diagnostic.open_float, "Diagnóstico da linha")
        map("n", "gl", vim.diagnostic.open_float, "Mostrar erro da linha")
        map("n", "<leader>cy", function()
          local diags = vim.diagnostic.get(0, { lnum = vim.api.nvim_win_get_cursor(0)[1] - 1 })
          if #diags == 0 then
            vim.notify("Nenhum diagnóstico nesta linha", vim.log.levels.INFO)
            return
          end
          local msgs = vim.tbl_map(function(d)
            return d.source and (d.source .. ": " .. d.message) or d.message
          end, diags)
          vim.fn.setreg("+", table.concat(msgs, "\n"))
          vim.notify("Erro copiado para o clipboard", vim.log.levels.INFO)
        end, "Copiar erro da linha")
        map("n", "[d", function()
          vim.diagnostic.jump({ count = -1, float = true })
        end, "Diagnóstico anterior")
        map("n", "]d", function()
          vim.diagnostic.jump({ count = 1, float = true })
        end, "Próximo diagnóstico")
        map("n", "<leader>ci", function()
          vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }), { bufnr = event.buf })
        end, "Alternar dicas de tipo")
      end,
    })
  end,
}
