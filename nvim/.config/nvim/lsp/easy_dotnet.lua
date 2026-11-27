-- Roslyn (C#), started by easy-dotnet (lua/plugins/dotnet.lua).
-- Inlay hints (off until <leader>ch), same idea as lsp/ts_ls.lua: parameter
-- names for literals and lambda parameter types; `var` stays as it is.
-- All the settings: lua/easy-dotnet/roslyn/settings_types.lua in the plugin.
return {
    settings = {
        ["csharp|inlay_hints"] = {
            dotnet_enable_inlay_hints_for_parameters = true,
            dotnet_enable_inlay_hints_for_literal_parameters = true,
            dotnet_enable_inlay_hints_for_indexer_parameters = false,
            dotnet_enable_inlay_hints_for_object_creation_parameters = false,
            dotnet_enable_inlay_hints_for_other_parameters = false,
            dotnet_suppress_inlay_hints_for_parameters_that_differ_only_by_suffix = true,
            dotnet_suppress_inlay_hints_for_parameters_that_match_method_intent = true,
            dotnet_suppress_inlay_hints_for_parameters_that_match_argument_name = true,
            csharp_enable_inlay_hints_for_types = true,
            csharp_enable_inlay_hints_for_lambda_parameter_types = true,
            csharp_enable_inlay_hints_for_implicit_variable_types = false,
            csharp_enable_inlay_hints_for_implicit_object_creation = false,
            csharp_enable_inlay_hints_for_collection_expressions = false,
        },
        ["csharp|completion"] = {
            -- Types from namespaces not imported yet; accepting one adds the `using`
            dotnet_show_completion_items_from_unimported_namespaces = true,
        },
        ["csharp|formatting"] = {
            -- Formatting (also on save) sorts the usings, like rustfmt does with `use`
            dotnet_organize_imports_on_format = true,
        },
    },
}
