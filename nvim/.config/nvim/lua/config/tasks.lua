-- :Build :Run :Test :Lint for Rust (cargo), .NET (dotnet) and frontend (package.json scripts).
-- Each one opens a terminal at the bottom, in the project root.
local M = {}

local dotnet_filetypes = {
    cs = true,
    fsharp = true,
    razor = true,
}

local frontend_filetypes = {
    html = true,
    css = true,
    scss = true,
    less = true,
    javascript = true,
    javascriptreact = true,
    typescript = true,
    typescriptreact = true,
    vue = true,
    svelte = true,
    astro = true,
    json = true,
    jsonc = true,
}

local function notify(message, level)
    vim.notify(message, level or vim.log.levels.INFO)
end

local function find_root(markers)
    local file = vim.api.nvim_buf_get_name(0)
    if file == "" then
        return vim.uv.cwd()
    end
    return vim.fs.root(file, markers) or vim.fs.dirname(file)
end

local function has_file(root, names)
    for _, name in ipairs(names) do
        if vim.uv.fs_stat(vim.fs.joinpath(root, name)) then
            return true
        end
    end
    return false
end

local function run_in_terminal(command, cwd)
    if vim.bo.modified and vim.bo.buftype == "" then
        vim.cmd("silent! write")
    end

    vim.cmd("botright 15split")
    vim.cmd.terminal()
    vim.fn.chansend(vim.bo.channel, { "cd " .. vim.fn.shellescape(cwd), command, "" })
    vim.cmd.startinsert()
end

local function rust_root()
    return find_root({ "Cargo.toml", ".git" })
end

local function frontend_root()
    return find_root({ "package.json", ".git" })
end

local function is_solution(name)
    return name:match("%.slnx?$") ~= nil
end

local function is_project(name)
    return name:match("%.[cf]sproj$") ~= nil
end

-- Folder of the solution (.sln/.slnx), or of the project when there is none
local function dotnet_root()
    return find_root({ is_solution, is_project, ".git" })
end

local function project_type()
    local filetype = vim.bo.filetype

    if filetype == "rust" then
        return "rust"
    end
    if dotnet_filetypes[filetype] then
        return "dotnet"
    end
    -- .NET projects also have html/css/json (wwwroot, appsettings): frontend only with a package.json
    if frontend_filetypes[filetype] and has_file(frontend_root(), { "package.json" }) then
        return "frontend"
    end

    -- Any other file (Cargo.toml, .csproj, README...): look at the project
    local root = find_root({ "Cargo.toml", "package.json", ".git" })
    if has_file(root, { "Cargo.toml" }) then
        return "rust"
    end
    if has_file(root, { "package.json" }) then
        return "frontend"
    end
    local file = vim.api.nvim_buf_get_name(0)
    if vim.fs.root(file ~= "" and file or vim.uv.cwd(), { is_solution, is_project }) then
        return "dotnet"
    end
end

-- Frontend
local function package_manager(root)
    if has_file(root, { "pnpm-lock.yaml" }) then
        return "pnpm"
    end
    if has_file(root, { "bun.lock", "bun.lockb" }) then
        return "bun"
    end
    if has_file(root, { "yarn.lock" }) then
        return "yarn"
    end
    return "npm"
end

local function package_scripts(root)
    local ok, lines = pcall(vim.fn.readfile, vim.fs.joinpath(root, "package.json"))
    if not ok then
        return {}
    end
    local decoded, package = pcall(vim.json.decode, table.concat(lines, "\n"))
    return decoded and type(package) == "table" and package.scripts or {}
end

-- Runs the first script that exists in package.json
local function run_script(candidates)
    local root = frontend_root()
    local scripts = package_scripts(root)

    for _, script in ipairs(candidates) do
        if scripts[script] then
            run_in_terminal(package_manager(root) .. " run " .. script, root)
            return
        end
    end

    notify("package.json no tiene ninguno de estos scripts: " .. table.concat(candidates, ", "), vim.log.levels.WARN)
end

-- Rust web frameworks have their own dev server
local function rust_dev_command(root)
    if has_file(root, { "Dioxus.toml" }) then
        return "dx serve"
    end
    if has_file(root, { "Trunk.toml" }) then
        return "trunk serve"
    end
    local ok, cargo = pcall(vim.fn.readfile, vim.fs.joinpath(root, "Cargo.toml"))
    if ok and table.concat(cargo, "\n"):find("%[package%.metadata%.leptos%]") then
        return "cargo leptos watch"
    end
    return "cargo run"
end

-- .NET commands starting with ":" go to easy-dotnet (lua/plugins/dotnet.lua):
-- run asks once for the startup project + launch profile and remembers it,
-- test opens the test runner (r / R run, d debug, p stack trace)
local actions = {
    build = { rust = "cargo build", dotnet = "dotnet build", frontend = { "build" } },
    run = { rust = rust_dev_command, dotnet = ":Dotnet run profile default", frontend = { "dev", "start", "preview" } },
    test = { rust = "cargo test", dotnet = ":Dotnet testrunner", frontend = { "test", "test:unit" } },
    lint = { rust = "cargo clippy", dotnet = "dotnet format --verify-no-changes", frontend = { "lint", "check", "typecheck" } },
}

local function run(name)
    local kind = project_type()
    local action = actions[name]

    if kind == "rust" then
        local root = rust_root()
        local command = action.rust
        run_in_terminal(type(command) == "function" and command(root) or command, root)
    elseif kind == "dotnet" then
        local command = action.dotnet
        if vim.startswith(command, ":") then
            vim.cmd(command:sub(2))
        else
            run_in_terminal(command, dotnet_root())
        end
    elseif kind == "frontend" then
        run_script(action.frontend)
    else
        notify("No hay Cargo.toml, package.json ni solución .NET en este proyecto", vim.log.levels.WARN)
    end
end

function M.build()
    run("build")
end

function M.run()
    run("run")
end

function M.test()
    run("test")
end

function M.lint()
    run("lint")
end

-- Any command, from the project root
function M.task(command)
    if not command or command == "" then
        notify("Falta el comando", vim.log.levels.WARN)
        return
    end
    local root = project_type() == "dotnet" and dotnet_root() or find_root({ "Cargo.toml", "package.json", ".git" })
    run_in_terminal(command, root)
end

return M
