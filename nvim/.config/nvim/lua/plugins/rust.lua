-- Rust: rustaceanvim runs rust-analyzer (don't enable it in config/lsp.lua too)
-- and wires the debugger. crates.nvim helps with Cargo.toml.

-- rustup's rust-analyzer matches the active toolchain
local rust_analyzer = vim.fs.joinpath(vim.env.HOME, ".cargo", "bin", "rust-analyzer")

-- lldb-dap ships with Xcode but isn't on PATH, rustaceanvim can't find it alone
local function lldb_dap()
    if vim.fn.executable("lldb-dap") == 1 then
        return "lldb-dap"
    end
    local path = vim.trim(vim.fn.system({ "xcrun", "-f", "lldb-dap" }))
    return vim.v.shell_error == 0 and path or "lldb-dap"
end

vim.g.rustaceanvim = function()
    return {
        dap = {
            adapter = { type = "executable", command = lldb_dap(), name = "lldb" },
        },
        server = {
            cmd = vim.fn.executable(rust_analyzer) == 1 and { rust_analyzer } or nil,
            default_settings = {
                ["rust-analyzer"] = {
                    check = { command = "clippy" },
                },
            },
            -- Generic LSP keymaps (gd, grr, K...) come from config/lsp.lua
            on_attach = function(_, buffer)
                local function map(keys, command, description)
                    vim.keymap.set("n", keys, "<cmd>RustLsp " .. command .. "<CR>", {
                        buffer = buffer,
                        silent = true,
                        desc = "Rust: " .. description,
                    })
                end

                map("<leader>cr", "runnables", "Run (main, example, bin...)")
                map("<leader>ct", "testables", "Run test under cursor / pick")
                map("<leader>cd", "renderDiagnostic", "Line diagnostic (cargo style)")
                map("<leader>ce", "explainError", "Explain error code")
                map("<leader>cm", "expandMacro", "Expand macro")
                map("<leader>cp", "parentModule", "Go to parent module")
                map("<leader>cC", "openCargo", "Open Cargo.toml")
                map("<leader>dd", "debuggables", "Debug (pick binary / test)")
            end,
        },
    }
end

return {
    {
        "mrcjkb/rustaceanvim",
        version = "^9",
        lazy = false, -- already loads only for Rust files
    },

    -- Cargo.toml: versions inline, completion of crates/features, update/upgrade
    {
        "saecki/crates.nvim",
        tag = "stable",
        event = "BufRead Cargo.toml",
        opts = {
            lsp = {
                enabled = true,
                actions = true,
                completion = true,
                hover = true,
            },
        },
    },
}
