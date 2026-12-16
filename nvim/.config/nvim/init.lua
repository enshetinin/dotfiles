vim.g.mapleader = " "
local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.termguicolors = true
opt.background = "dark"
opt.winborder = "rounded"
opt.wrap = false
opt.scrolloff = 8
opt.tabstop = 4
opt.softtabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.ignorecase = true
opt.smartcase = true
opt.splitright = true
opt.splitbelow = true
opt.undofile = true
opt.swapfile = false
opt.clipboard = "unnamedplus"

vim.pack.add({
    "https://github.com/stevearc/oil.nvim",
    "https://github.com/ibhagwan/fzf-lua",
    "https://github.com/ellisonleao/gruvbox.nvim",
    "https://github.com/Mofiqul/vscode.nvim",
    "https://github.com/xiyaowong/transparent.nvim"
}, { confirm = false })

require("vscode").setup({ transparent = true })
vim.cmd.colorscheme("vscode")

local oil = require("oil")
oil.setup({
    columns = {},
    delete_to_trash = true,
    view_options = { show_hidden = true },
    float = { border = "rounded" },
    keymaps = { ["q"] = { "actions.close", mode = "n" } },
})

local fzf = require("fzf-lua")
fzf.setup({ defaults = { file_icons = false, git_icons = false } })

local transparent = require("transparent")
transparent.setup({ extra_groups = { "NvimTreeNormal" } })

local map = vim.keymap.set
map("n", "-", oil.open_float, { desc = "Explorar la carpeta del archivo" })
map("n", "<leader>e", function()
    oil.open_float(vim.fn.getcwd())
end, { desc = "Explorar el directorio de trabajo" })
map("n", "<leader><space>", fzf.files, { desc = "Buscar archivos" })
map("n", "<leader>ff", fzf.files, { desc = "Buscar archivos" })
map("n", "<leader>fg", fzf.live_grep, { desc = "Buscar texto" })
map("n", "<leader>fb", fzf.buffers, { desc = "Buscar buffers" })
map("n", "<leader>fo", fzf.oldfiles, { desc = "Buscar archivos recientes" })
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Guardar archivo" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Cerrar ventana" })
map("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "Buffer anterior" })
map("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Buffer siguiente" })
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Limpiar resaltado de búsqueda" })
