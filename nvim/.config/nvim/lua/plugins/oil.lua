-- File explorer: edit the folder like a buffer, :w to apply.
--   -          folder of the current file
--   <leader>e  project root
-- Inside oil: <CR> open · - parent · <C-s> vsplit · <C-p> preview
--             g. hidden files · gx open outside · q close · g? help
return {
    "stevearc/oil.nvim",
    lazy = false,
    keys = {
        { "-", "<cmd>Oil --float<CR>", desc = "Explorer (current folder)" },
        { "<leader>e", function() require("oil").open_float(vim.uv.cwd()) end, desc = "Explorer (project root)" },
    },
    opts = {
        default_file_explorer = true,
        columns = { "icon" },
        delete_to_trash = true,
        skip_confirm_for_simple_edits = true,
        -- Refresh when files change on disk (cargo, git, formatters...)
        watch_for_changes = true,
        -- Renaming/moving a file updates imports (ts_ls) and `mod` paths (rust-analyzer)
        lsp_file_methods = { enabled = true, autosave_changes = true },
        view_options = {
            show_hidden = true,
            is_always_hidden = function(name)
                return name == ".git" or name == ".DS_Store" or name == ".."
            end,
        },
        float = { border = "rounded", padding = 2, max_width = 100 },
        win_options = { signcolumn = "no" },
        keymaps = {
            -- <C-h>/<C-l> stay for moving between windows
            ["<C-h>"] = false,
            ["<C-l>"] = false,
            ["<C-r>"] = "actions.refresh",
            ["q"] = { "actions.close", mode = "n" },
        },
    },
}
