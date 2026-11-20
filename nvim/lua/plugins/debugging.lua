return {
	"mfussenegger/nvim-dap",
	dependencies = {
    {
      "rcarriga/nvim-dap-ui",
      dependencies = { "nvim-neotest/nvim-nio" },
    },
  },
  config = function()
		local dap = require("dap")
    local dapui = require('dapui')

    dapui.setup({
      layouts = {
        {
          elements = { "scopes", "breakpoints", "stacks", "watches" },
          size = 42,
          position = "left",
        },
        {
          elements = { "repl", "console" },
          size = 12,
          position = "bottom",
        },
      },
      floating = { border = "single" },
    })

    dap.listeners.before.attach.dapui_config = function ()
      dapui.open()
    end
    dap.listeners.before.launch.dapui_config = function ()
      dapui.open()
    end
    dap.listeners.before.event_terminated.dapui_config = function ()
      dapui.close()
    end
    dap.listeners.before.event_exited.dapui_config = function ()
      dapui.close()
    end

		vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "Alternar breakpoint" })
		vim.keymap.set("n", "<leader>dc", dap.continue, { desc = "Iniciar ou continuar debug" })
		vim.keymap.set("n", "<leader>di", dap.step_into, { desc = "Entrar na função" })
		vim.keymap.set("n", "<leader>do", dap.step_over, { desc = "Executar próxima linha" })
		vim.keymap.set("n", "<leader>dO", dap.step_out, { desc = "Sair da função" })
		vim.keymap.set("n", "<leader>dr", dap.repl.open, { desc = "Abrir REPL de debug" })
		vim.keymap.set("n", "<leader>du", dapui.toggle, { desc = "Alternar interface de debug" })
		vim.keymap.set("n", "<leader>dx", dap.terminate, { desc = "Encerrar debug" })
	end,
}
