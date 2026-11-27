-- :Build :Run :Test :Lint for Rust (cargo) and frontend (package.json scripts).
-- Each one opens a terminal at the bottom, in the project root.
local M = {}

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

local function project_type()
    local filetype = vim.bo.filetype

    if filetype == "rust" then
        return "rust"
    end
    if frontend_filetypes[filetype] then
        return "frontend"
    end

    -- Any other file (Cargo.toml, README...): look at the project
    local root = find_root({ "Cargo.toml", "package.json", ".git" })
    if has_file(root, { "Cargo.toml" }) then
        return "rust"
    end
    if has_file(root, { "package.json" }) then
        return "frontend"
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

local actions = {
    build = { rust = "cargo build", frontend = { "build" } },
    run = { rust = rust_dev_command, frontend = { "dev", "start", "preview" } },
    test = { rust = "cargo test", frontend = { "test", "test:unit" } },
    lint = { rust = "cargo clippy", frontend = { "lint", "check", "typecheck" } },
}

local function run(name)
    local kind = project_type()
    local action = actions[name]

    if kind == "rust" then
        local root = rust_root()
        local command = action.rust
        run_in_terminal(type(command) == "function" and command(root) or command, root)
    elseif kind == "frontend" then
        run_script(action.frontend)
    else
        notify("No hay Cargo.toml ni package.json en este proyecto", vim.log.levels.WARN)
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
    run_in_terminal(command, find_root({ "Cargo.toml", "package.json", ".git" }))
end

return M
