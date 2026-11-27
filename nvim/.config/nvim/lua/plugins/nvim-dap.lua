-- Debugger for Rust and .NET. The adapters and launch configs come from
-- rustaceanvim (lldb-dap, lua/plugins/rust.lua) and easy-dotnet (netcoredbg,
-- lua/plugins/dotnet.lua): <leader>dd picks a binary / project, builds it and
-- starts debugging. F5 reuses the configs they registered.
-- The panel opens and closes by itself.

return {
    {
        "mfussenegger/nvim-dap",
        dependencies = { "igorlfs/nvim-dap-view" },
        keys = {
            { "<F5>", function() require("dap").continue() end, desc = "Debug: continue" },
            { "<F9>", function() require("dap").toggle_breakpoint() end, desc = "Debug: toggle breakpoint" },
            { "<F10>", function() require("dap").step_over() end, desc = "Debug: step over" },
            { "<F11>", function() require("dap").step_into() end, desc = "Debug: step into" },
            { "<S-F11>", function() require("dap").step_out() end, desc = "Debug: step out" },
            { "<leader>dc", function() require("dap").continue() end, desc = "Start / continue" },
            { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
            {
                "<leader>dB",
                function() require("dap").set_breakpoint(vim.fn.input("Condición: ")) end,
                desc = "Conditional breakpoint",
            },
            { "<leader>dC", function() require("dap").run_to_cursor() end, desc = "Run to cursor" },
            { "<leader>dl", function() require("dap").run_last() end, desc = "Run last" },
            { "<leader>dt", function() require("dap").terminate() end, desc = "Terminate" },
            { "<leader>dv", "<cmd>DapViewToggle<CR>", desc = "Toggle debug panel" },
            { "<leader>dw", "<cmd>DapViewWatch<CR>", desc = "Watch expression", mode = { "n", "x" } },
        },
        config = function()
            vim.fn.sign_define("DapBreakpoint", { text = "◆", texthl = "DiagnosticError" })
            vim.fn.sign_define("DapBreakpointCondition", { text = "◇", texthl = "DiagnosticWarn" })
            vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticWarn", linehl = "CursorLine" })
        end,
    },

    -- Variables, watches, call stack and breakpoints in one panel
    {
        "igorlfs/nvim-dap-view",
        lazy = true,
        opts = {
            auto_toggle = true,
            winbar = { default_section = "scopes" },
        },
    },
}
