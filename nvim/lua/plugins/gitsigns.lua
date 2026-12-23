return {
  {
    "tpope/vim-fugitive",
    cmd = { "G", "Git", "Gdiffsplit", "Gread", "Gwrite", "Gvdiffsplit" },
    keys = {
      { "<leader>gg", "<cmd>Git<CR>", desc = "Status do Git (fugitive)" },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      on_attach = function(bufnr)
        local gs = require("gitsigns")
        local map = function(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
        end

        map("n", "]h", function()
          if vim.wo.diff then
            vim.cmd.normal({ "]c", bang = true })
          else
            gs.nav_hunk("next")
          end
        end, "Próximo hunk")
        map("n", "[h", function()
          if vim.wo.diff then
            vim.cmd.normal({ "[c", bang = true })
          else
            gs.nav_hunk("prev")
          end
        end, "Hunk anterior")

        map("n", "<leader>gs", gs.stage_hunk, "Stage/unstage do hunk")
        map("n", "<leader>gr", gs.reset_hunk, "Desfazer hunk")
        map("v", "<leader>gs", function()
          gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, "Stage das linhas selecionadas")
        map("v", "<leader>gr", function()
          gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, "Desfazer linhas selecionadas")
        map("n", "<leader>gS", gs.stage_buffer, "Stage do arquivo")
        map("n", "<leader>gR", gs.reset_buffer, "Desfazer arquivo")
        map("n", "<leader>gp", gs.preview_hunk, "Mostrar alterações do hunk")
        map("n", "<leader>gb", function()
          gs.blame_line({ full = true })
        end, "Blame da linha")
        map("n", "<leader>gt", gs.toggle_current_line_blame, "Alternar blame em linha")
        map("n", "<leader>gd", gs.diffthis, "Diff do arquivo")
        map({ "o", "x" }, "ih", gs.select_hunk, "Selecionar hunk")
      end,
    },
  },
}
