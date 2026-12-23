return {
	"mfussenegger/nvim-dap",
	keys = {
		{ "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Alternar breakpoint" },
		{ "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Condição: ")) end, desc = "Breakpoint condicional" },
		{ "<leader>dc", function() require("dap").continue() end, desc = "Iniciar ou continuar debug" },
		{ "<leader>di", function() require("dap").step_into() end, desc = "Entrar na função" },
		{ "<leader>do", function() require("dap").step_over() end, desc = "Executar próxima linha" },
		{ "<leader>dO", function() require("dap").step_out() end, desc = "Sair da função" },
		{ "<leader>dr", function() require("dap").repl.open() end, desc = "Abrir REPL de debug" },
		{ "<leader>du", function() require("dapui").toggle() end, desc = "Alternar interface de debug" },
		{ "<leader>dx", function() require("dap").terminate() end, desc = "Encerrar debug" },
	},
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

	end,
}
