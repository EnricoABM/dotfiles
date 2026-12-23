return {
    "goolord/alpha-nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    event = "VimEnter",
    config = function()
        local alpha = require("alpha")
        local dashboard = require("alpha.themes.dashboard")

        -- Cores AlphaHeader/Buttons/Shortcut/Footer vêm de lua/theme/highlights.lua

        local default_header = {
            " ███╗   ██╗██║  ██║██║██╗     ██╗",
            " ████╗  ██║██║  ██║██║████╗ ████║",
            " ██╔██╗ ██║██║  ██╝██║██╔████╝██║",
            " ██║╚██╗██║╚██╗██╝ ██║██║╚██╝ ██║",
            " ██║ ╚████║ ╚██╔╝  ██║██║     ██║",
            " ╚═╝  ╚═══╝  ╚═╝   ╚═╝╚═╝     ╚═╝",
        }
        dashboard.section.header.opts.hl = "AlphaHeader"

        -- 2. Botões Principais com Keymaps rápidos
        dashboard.section.buttons.val = {
            dashboard.button("f", "󰍉  Buscar Arquivo", "<cmd>Telescope find_files<CR>"),
            dashboard.button("e", "  Novo Arquivo", "<cmd>ene <BAR> startinsert<CR>"),
            dashboard.button("r", "  Arquivos Recentes", "<cmd>Telescope oldfiles<CR>"),
            dashboard.button("l", "󰒲  Gerenciador Lazy", "<cmd>Lazy<CR>"),
            dashboard.button("c", "⚙  Configuração", "<cmd>e ~/.config/nvim/init.lua<CR>"),
            dashboard.button("q", "󰅚  Sair do Neovim", "<cmd>qa<CR>"),
        }

        -- Aplicação de estilos nos botões
        for _, button in ipairs(dashboard.section.buttons.val) do
            button.opts.hl = "AlphaButtons"
            button.opts.hl_shortcut = "AlphaShortcut"
        end

        -- 3. Rodapé e textos que dependem do tema (lua/theme/ornaments.lua)
        local ornaments = require("theme.ornaments")
        local labels = {}
        for i, button in ipairs(dashboard.section.buttons.val) do
            labels[i] = button.val
        end
        local stats

        local function refresh()
            dashboard.section.header.val = ornaments.dashboard_header() or default_header
            for i, button in ipairs(dashboard.section.buttons.val) do
                button.val = ornaments.button_label(labels[i])
            end
            local footer = ornaments.dashboard_footer(stats)
            if not footer then
                footer = stats
                        and ("⚡ " .. stats.loaded .. "/" .. stats.count .. " plugins em " .. (math.floor(stats.startuptime * 100 + 0.5) / 100) .. "ms")
                    or "Neovim carregado com sucesso!"
            end
            dashboard.section.footer.val = footer
        end
        refresh()

        vim.api.nvim_create_autocmd("User", {
            once = true,
            pattern = "LazyVimStarted",
            callback = function()
                stats = require("lazy").stats()
                refresh()
                pcall(vim.cmd.AlphaRedraw)
            end,
        })
        vim.api.nvim_create_autocmd("ColorScheme", {
            group = vim.api.nvim_create_augroup("UserAlphaOrnaments", { clear = true }),
            callback = function()
                refresh()
                if vim.bo.filetype == "alpha" then
                    pcall(vim.cmd.AlphaRedraw)
                end
            end,
        })
        dashboard.section.footer.opts.hl = "AlphaFooter"

        -- 4. Layout
        dashboard.opts.layout = {
            { type = "padding", val = 2 },
            dashboard.section.header,
            { type = "padding", val = 2 },
            dashboard.section.buttons,
            { type = "padding", val = 1 },
            dashboard.section.footer,
        }

        alpha.setup(dashboard.opts)
    end,
}
