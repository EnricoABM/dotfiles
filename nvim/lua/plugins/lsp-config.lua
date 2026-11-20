return {
  "neovim/nvim-lspconfig",
  dependencies = {
    "williamboman/mason.nvim",
    "williamboman/mason-lspconfig.nvim",
    "hrsh7th/cmp-nvim-lsp",
  },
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

    local capabilities = require("cmp_nvim_lsp").default_capabilities()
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

    local format_group = vim.api.nvim_create_augroup("UserLspFormatting", { clear = true })
    local function format_buffer(bufnr)
      local has_null_ls = #vim.lsp.get_clients({ bufnr = bufnr, name = "null-ls" }) > 0

      vim.lsp.buf.format({
        bufnr = bufnr,
        timeout_ms = 3000,
        filter = function(client)
          if has_null_ls then
            return client.name == "null-ls"
          end
          return client.name ~= "ruff"
        end,
      })
    end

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
        map({ "n", "v" }, "<leader>cf", function()
          format_buffer(event.buf)
        end, "Formatar arquivo")
        map("n", "[d", function()
          vim.diagnostic.jump({ count = -1, float = true })
        end, "Diagnóstico anterior")
        map("n", "]d", function()
          vim.diagnostic.jump({ count = 1, float = true })
        end, "Próximo diagnóstico")
        map("n", "<leader>ci", function()
          vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }), { bufnr = event.buf })
        end, "Alternar dicas de tipo")

        vim.api.nvim_clear_autocmds({ group = format_group, buffer = event.buf })
        vim.api.nvim_create_autocmd("BufWritePre", {
          group = format_group,
          buffer = event.buf,
          callback = function()
            format_buffer(event.buf)
          end,
          desc = "Formatar antes de salvar",
        })
      end,
    })
  end,
}
