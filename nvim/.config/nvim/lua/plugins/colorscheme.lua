-- Graphite (colors/graphite.lua): native colorscheme, no plugin needed.
-- Mirrors ghostty's graphite-dark / graphite-light themes.
-- <leader>ub toggles light/dark, <leader>ut toggles transparency.
-- Loaded here, while lazy reads the specs, so every plugin starts with its colors.

vim.g.transparent = vim.g.transparent ~= false -- transparent by default, lets ghostty's background show
vim.cmd.colorscheme("graphite")

return {}
