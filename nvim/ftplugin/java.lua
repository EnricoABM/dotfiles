local jdtls = require("jdtls")

local data_dir = vim.fn.stdpath("data")
local mason_dir = data_dir .. "/mason"
local root_dir = vim.fs.root(0, {
  ".git",
  "mvnw",
  "gradlew",
  "pom.xml",
  "build.gradle",
  "build.gradle.kts",
  "settings.gradle",
  "settings.gradle.kts",
}) or vim.fn.getcwd()

local project_name = vim.fs.basename(root_dir)
local project_hash = vim.fn.sha256(root_dir):sub(1, 8)
local workspace_dir = vim.fn.stdpath("cache") .. "/jdtls/workspace/" .. project_name .. "-" .. project_hash
local lombok_path = mason_dir .. "/packages/jdtls/lombok.jar"

local bundles = vim.fn.glob(
  mason_dir .. "/packages/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar",
  false,
  true
)

local excluded_test_bundles = {
  ["com.microsoft.java.test.runner-jar-with-dependencies.jar"] = true,
  ["jacocoagent.jar"] = true,
}

for _, jar in ipairs(vim.fn.glob(mason_dir .. "/packages/java-test/extension/server/*.jar", false, true)) do
  if not excluded_test_bundles[vim.fs.basename(jar)] then
    table.insert(bundles, jar)
  end
end

local capabilities = require("cmp_nvim_lsp").default_capabilities()

local config = {
  cmd = {
    mason_dir .. "/bin/jdtls",
    "--jvm-arg=-javaagent:" .. lombok_path,
    "-data",
    workspace_dir,
  },
  root_dir = root_dir,
  capabilities = capabilities,
  init_options = { bundles = bundles },
  settings = {
    java = {
      eclipse = { downloadSources = true },
      maven = { downloadSources = true },
      configuration = {
        updateBuildConfiguration = "interactive",
        runtimes = {
          {
            name = "JavaSE-21",
            path = "/usr/lib/jvm/java-21-openjdk",
            default = true,
          },
        },
      },
      completion = {
        favoriteStaticMembers = {
          "org.junit.jupiter.api.Assertions.*",
          "org.mockito.Mockito.*",
          "java.util.Objects.requireNonNull",
          "java.util.Objects.requireNonNullElse",
        },
        importOrder = { "java", "javax", "com", "org" },
      },
      format = { enabled = true },
      implementationsCodeLens = { enabled = true },
      referencesCodeLens = { enabled = true },
      signatureHelp = { enabled = true },
      saveActions = { organizeImports = true },
    },
  },
  on_attach = function(_, bufnr)
    jdtls.setup_dap({ hotcodereplace = "auto" })
    pcall(function()
      require("jdtls.dap").setup_dap_main_class_configs()
    end)

    local opts = { buffer = bufnr }
    vim.keymap.set("n", "<leader>jo", jdtls.organize_imports, vim.tbl_extend("force", opts, {
      desc = "Java: organizar imports",
    }))
    vim.keymap.set("n", "<leader>jv", jdtls.extract_variable, vim.tbl_extend("force", opts, {
      desc = "Java: extrair variável",
    }))
    vim.keymap.set("v", "<leader>jv", function()
      jdtls.extract_variable(true)
    end, vim.tbl_extend("force", opts, { desc = "Java: extrair variável" }))
    vim.keymap.set("v", "<leader>jm", function()
      jdtls.extract_method(true)
    end, vim.tbl_extend("force", opts, { desc = "Java: extrair método" }))
    vim.keymap.set("n", "<leader>jt", jdtls.test_nearest_method, vim.tbl_extend("force", opts, {
      desc = "Java: testar método",
    }))
    vim.keymap.set("n", "<leader>jT", jdtls.test_class, vim.tbl_extend("force", opts, {
      desc = "Java: testar classe",
    }))
    vim.keymap.set("n", "<leader>ju", "<cmd>JdtUpdateConfig<CR>", vim.tbl_extend("force", opts, {
      desc = "Java: atualizar projeto",
    }))
  end,
}

jdtls.start_or_attach(config)
