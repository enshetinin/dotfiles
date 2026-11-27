-- Biome when the project has a biome config, otherwise prettier.
-- C#: CSharpier when the project uses it, otherwise Roslyn (follows .editorconfig).
-- Rust and the rest fall back to the LSP formatter (rust-analyzer → rustfmt).
local web = { "biome", "prettierd", "prettier", stop_after_first = true }

-- A .csharpierrc or CSharpier in the project's dotnet tools (.config/dotnet-tools.json)
local function uses_csharpier(_, ctx)
    local config = { ".csharpierrc", ".csharpierrc.json", ".csharpierrc.yaml", ".csharpierrc.yml" }
    if vim.fs.find(config, { upward = true, path = ctx.dirname, limit = 1 })[1] then
        return true
    end
    for dir in vim.fs.parents(ctx.filename) do
        for _, manifest in ipairs({ vim.fs.joinpath(dir, ".config", "dotnet-tools.json"), vim.fs.joinpath(dir, "dotnet-tools.json") }) do
            if vim.uv.fs_stat(manifest) then
                local ok, lines = pcall(vim.fn.readfile, manifest)
                return ok and table.concat(lines, "\n"):find('"csharpier"') ~= nil
            end
        end
    end
    return false
end

return {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    keys = {
        {
            "<leader>cf",
            function()
                require("conform").format({ async = true, lsp_format = "fallback" })
            end,
            mode = { "n", "v" },
            desc = "Format file",
        },
        {
            "<leader>uf",
            function()
                vim.g.disable_autoformat = not vim.g.disable_autoformat
                vim.notify("Format on save: " .. (vim.g.disable_autoformat and "off" or "on"))
            end,
            desc = "Toggle format on save",
        },
    },
    opts = {
        formatters_by_ft = {
            html = web,
            css = web,
            scss = web,
            less = web,
            javascript = web,
            javascriptreact = web,
            typescript = web,
            typescriptreact = web,
            vue = web,
            svelte = web,
            astro = web,
            json = web,
            jsonc = web,
            yaml = { "prettierd", "prettier", stop_after_first = true },
            graphql = { "prettierd", "prettier", stop_after_first = true },
            lua = { "stylua" },
            cs = { "csharpier" },
        },
        formatters = {
            biome = {
                require_cwd = true,
            },
            csharpier = {
                condition = uses_csharpier,
            },
        },
        format_on_save = function()
            if vim.g.disable_autoformat then
                return nil
            end

            return { timeout_ms = 2000, lsp_format = "fallback" }
        end,
    },
}
