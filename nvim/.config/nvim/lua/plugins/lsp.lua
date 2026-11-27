return {
    -- Only provides lsp/*.lua server configs; activation lives in config/lsp.lua
    {
        "neovim/nvim-lspconfig",
        lazy = false,
    },

    -- JSON schemas for lsp/jsonls.lua (package.json, tsconfig...)
    {
        "b0o/SchemaStore.nvim",
        lazy = true,
        version = false,
    },
}
