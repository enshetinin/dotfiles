-- Inlay hints (off until <leader>ch): parameter names for literals, return types...
local inlay_hints = {
    includeInlayParameterNameHints = "literals",
    includeInlayFunctionParameterTypeHints = true,
    includeInlayVariableTypeHints = false,
    includeInlayPropertyDeclarationTypeHints = true,
    includeInlayFunctionLikeReturnTypeHints = true,
    includeInlayEnumMemberValueHints = true,
}

return {
    settings = {
        typescript = { inlayHints = inlay_hints },
        javascript = { inlayHints = inlay_hints },
    },
}
