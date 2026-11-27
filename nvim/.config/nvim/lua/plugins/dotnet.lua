-- C# / .NET: easy-dotnet.nvim is to .NET what rustaceanvim is to Rust.
-- It runs Roslyn (the LSP of VS Code and Visual Studio, also for Razor/Blazor),
-- wires the debugger (bundled netcoredbg, native on Apple Silicon) and adds a
-- Rider-like test runner, NuGet, user secrets, `dotnet new` and EF Core.
-- Generic LSP keymaps (gd, grr, K...) come from config/lsp.lua and the Roslyn
-- settings from lsp/easy_dotnet.lua. Everything else: :Dotnet (command picker).

-- The dotnet installer puts "~/.dotnet/tools" on PATH with a literal "~" that
-- nvim can't resolve: add the real folder so the global tools are found
local tools = vim.fs.joinpath(vim.env.HOME, ".dotnet", "tools")
if not vim.tbl_contains(vim.split(vim.env.PATH or "", ":", { plain = true }), tools) then
    vim.env.PATH = tools .. ":" .. (vim.env.PATH or "")
end

-- nvim already knows .csproj/.slnx/.props (xml) and .razor/.cshtml.
-- appsettings and launchSettings allow comments: jsonc keeps jsonls + SchemaStore
vim.filetype.add({
    extension = {
        targets = "xml",
        nuspec = "xml",
        resx = "xml",
        runsettings = "xml",
        xaml = "xml",
        axaml = "xml",
    },
    filename = {
        ["launchSettings.json"] = "jsonc",
        ["nuget.config"] = "xml",
        ["NuGet.config"] = "xml",
        ["NuGet.Config"] = "xml",
    },
    pattern = {
        ["appsettings.*%.json"] = "jsonc",
    },
})

local function dotnet(command)
    return function()
        vim.cmd("Dotnet " .. command)
    end
end

-- .csproj/.fsproj of the current file (like <leader>cC opens Cargo.toml in Rust)
local function open_project()
    local project = vim.fs.find(function(name)
        return name:match("%.[cf]sproj$") ~= nil
    end, { upward = true, path = vim.fs.dirname(vim.api.nvim_buf_get_name(0)), limit = 1 })[1]

    if project then
        vim.cmd.edit(vim.fn.fnameescape(project))
    else
        vim.notify("No hay .csproj por encima de este archivo", vim.log.levels.WARN)
    end
end

-- Keymaps only in .NET buffers (C#, Razor, F# and MSBuild files), like Rust's
local project_files = { "%.[cf]sproj$", "%.slnx$", "%.props$", "%.targets$" }

local function is_project_file(name)
    return vim.iter(project_files):any(function(pattern)
        return name:match(pattern) ~= nil
    end)
end

local function attach(buffer)
    local function map(keys, action, description)
        vim.keymap.set("n", keys, action, { buffer = buffer, silent = true, desc = ".NET: " .. description })
    end

    map("<leader>cr", dotnet("run profile"), "Run (pick project + launch profile)")
    map("<leader>cw", dotnet("watch"), "Watch (hot reload)")
    map("<leader>cn", dotnet("add package"), "Add NuGet package")
    map("<leader>cN", dotnet("new"), "New project / item (dotnet new)")
    map("<leader>cs", dotnet("secrets"), "User secrets")
    map("<leader>cC", open_project, "Open .csproj")
    map("<leader>dd", dotnet("debug profile"), "Debug (pick project + launch profile)")
end

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("yev-dotnet", { clear = true }),
    pattern = { "cs", "razor", "fsharp", "xml" },
    callback = function(event)
        if event.match ~= "xml" then
            attach(event.buf)
        elseif is_project_file(vim.api.nvim_buf_get_name(event.buf)) then
            attach(event.buf)
            -- MSBuild files from `dotnet new` use 2 spaces (.editorconfig still wins)
            local editorconfig = vim.b[event.buf].editorconfig or {}
            if not (editorconfig.indent_size or editorconfig.indent_style) then
                vim.bo[event.buf].tabstop = 2
                vim.bo[event.buf].shiftwidth = 2
                vim.bo[event.buf].softtabstop = 2
            end
        end
    end,
})

-- easy-dotnet paints its references peek and the `Dotnet outdated` badges
-- with fixed VS Code colors on every :colorscheme; follow the theme instead
local function theme()
    local links = {
        EasyDotnetPackage = "DiagnosticVirtualTextInfo",
        EasyDotnetPeekWinBar = "FloatTitle",
        EasyDotnetPeekTitle = "FloatTitle",
        EasyDotnetPeekBorder = "FloatBorder",
        EasyDotnetPeekSideBar = "NormalFloat",
        EasyDotnetPeekMain = "NormalFloat",
        EasyDotnetPeekHint = "Comment",
        EasyDotnetPeekListActive = "PmenuSel",
    }
    for group, link in pairs(links) do
        vim.api.nvim_set_hl(0, group, { link = link })
    end
end

return {
    {
        "GustavEikaas/easy-dotnet.nvim",
        -- Only for .NET files or :Dotnet, so Rust and frontend sessions don't pay for it.
        -- Before the buffer is read, so its own autocmds (new-file template...) still run
        event = {
            {
                event = { "BufReadPre", "BufNewFile" },
                pattern = { "*.cs", "*.csx", "*.razor", "*.cshtml", "*.fs", "*.fsx", "*.csproj", "*.fsproj", "*.sln", "*.slnx", "*.props" },
            },
        },
        cmd = "Dotnet",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "folke/snacks.nvim",
            "mfussenegger/nvim-dap",
        },
        opts = {
            picker = "snacks",
            -- Filetypes are set above (jsonc instead of json5 for appsettings)
            enable_filetypes = false,
            -- A new empty .cs file gets its namespace and class (or interface for IFoo)
            auto_bootstrap_namespace = { type = "file_scoped" },
            lsp = {
                -- Code lens ("3 references") stays hidden until <leader>cl
                auto_refresh_codelens = false,
            },
            test_runner = {
                mappings = {
                    -- In test files, next to the other <leader>c / <leader>d keymaps
                    run_test_from_buffer = { lhs = "<leader>ct", desc = "Run test under cursor" },
                    run_all_tests_from_buffer = { lhs = "<leader>cT", desc = "Run all tests in file" },
                    peek_stack_trace_from_buffer = { lhs = "<leader>cp", desc = "Peek test result" },
                    debug_test_from_buffer = { lhs = "<leader>dT", desc = "Debug test under cursor" },
                    -- Inside the runner window: plain keys, nothing to edit there
                    run = { lhs = "r", desc = "Run test" },
                    run_all = { lhs = "R", desc = "Run all tests" },
                    debug_test = { lhs = "d", desc = "Debug test" },
                    peek_stacktrace = { lhs = "p", desc = "Peek stack trace" },
                    go_to_file = { lhs = "gf", desc = "Go to file" },
                    get_build_errors = { lhs = "e", desc = "Build errors" },
                },
            },
        },
        config = function(_, opts)
            require("easy-dotnet").setup(opts)

            local group = vim.api.nvim_create_augroup("yev-dotnet-plugin", { clear = true })
            theme()
            vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = theme })

            -- Roslyn has no "organize imports" action: in C#, <leader>co removes unused
            -- usings (formatting sorts them). Registered after config/lsp.lua's
            -- LspAttach (this runs once a .NET file opens), so it replaces that one
            vim.api.nvim_create_autocmd("LspAttach", {
                group = group,
                callback = function(event)
                    local client = vim.lsp.get_client_by_id(event.data.client_id)
                    if client and client.name == "easy_dotnet" and vim.bo[event.buf].filetype == "cs" then
                        vim.keymap.set("n", "<leader>co", "<cmd>Dotnet lsp fixusings<CR>", {
                            buffer = event.buf,
                            silent = true,
                            desc = ".NET: Remove unnecessary usings",
                        })
                    end
                end,
            })
        end,
    },
}
