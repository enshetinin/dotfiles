-- Validation and completion for package.json, tsconfig, .eslintrc, etc.
return {
    settings = {
        json = {
            schemas = require("schemastore").json.schemas(),
            validate = { enable = true },
        },
    },
}
