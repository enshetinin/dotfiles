-- Graphite — quiet dark workspace (Linear / Vercel / Raycast).
--
-- Same palette as ghostty/themes/graphite-dark and graphite-light: the
-- terminal's 16 ANSI colors are set from `ansi` below, so lazygit, the shell
-- and :terminal look the same inside and outside nvim.
--
-- Rules: most code stays in the text color. Only five hues carry meaning
-- (keyword, function, type, string, constant); punctuation steps back to grey;
-- accent blue is kept for focus (cursor, selection, current match, prompt).
--
-- vim.g.transparent = true   -> let the terminal background show through
-- vim.o.background = "light" -> light variant

vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
end
vim.g.colors_name = "graphite"

local dark = vim.o.background ~= "light"
local transparent = vim.g.transparent == true

-- stylua: ignore
local p = dark and {
    -- Surfaces, darkest to lightest
    bg        = "#101114", -- editor
    bar       = "#15161A", -- statusline
    line      = "#16181C", -- cursor row, code blocks
    surface   = "#1B1D22", -- floats, popups, menus
    raised    = "#24272D", -- selected item, hover, mode pill
    border    = "#2C3038", -- hairlines
    -- Text, brightest to dimmest
    strong    = "#F1F3F6",
    fg        = "#D8DCE3",
    subtle    = "#A9AFBA", -- secondary text, operators
    punct     = "#8A919D", -- brackets, delimiters
    muted     = "#7D8490", -- comments, hints, metadata
    faint     = "#4C525C", -- line numbers, guides
    -- Accent and syntax
    accent    = "#8DAEF5",
    on_accent = "#101114",
    keyword   = "#B4A7E8",
    func      = "#8DAEF5",
    type      = "#8CC8D2",
    string    = "#A3C9A8",
    constant  = "#DDB88C",
    property  = "#C3C8D1",
    -- Feedback
    error     = "#EE8585",
    warn      = "#E6C07B",
    info      = "#8DAEF5",
    hint      = "#8CC8D2",
    ok        = "#A3C9A8",
} or {
    bg        = "#FAFAFB",
    bar       = "#F3F4F6",
    line      = "#F2F3F6",
    surface   = "#F1F2F5",
    raised    = "#E6E8EC",
    border    = "#D9DCE2",
    strong    = "#0F1115",
    fg        = "#262A31",
    subtle    = "#4F5561",
    punct     = "#6B717D",
    muted     = "#6B717D",
    faint     = "#B0B5BE",
    accent    = "#3D68D8",
    on_accent = "#FFFFFF",
    keyword   = "#6A4FC2",
    func      = "#3D68D8",
    type      = "#1F7684",
    string    = "#3C7A47",
    constant  = "#A0621E",
    property  = "#3A3F48",
    error     = "#C9424A",
    warn      = "#A26A00",
    info      = "#3D68D8",
    hint      = "#1F7684",
    ok        = "#3C7A47",
}

-- Terminal palette, identical to ghostty's graphite themes.
-- 0 is a raised surface and 8 is muted in both variants, so tools that use
-- them for borders / selection / dim text work in light and dark.
-- stylua: ignore
local ansi = dark and {
    "#2C3038", "#EE8585", "#A3C9A8", "#E6C07B", "#8DAEF5", "#B4A7E8", "#8CC8D2", "#A9AFBA",
    "#7D8490", "#F4A0A0", "#BAD8BE", "#EED29E", "#AAC3F8", "#C9BFF0", "#A8D7DE", "#F1F3F6",
} or {
    "#E4E6EA", "#C9424A", "#3C7A47", "#A26A00", "#3D68D8", "#6A4FC2", "#1F7684", "#4F5561",
    "#6B717D", "#B53640", "#2F6A3A", "#8C5B00", "#3159C4", "#5A40B0", "#186674", "#0F1115",
}

-- Mix `color` over `base` (alpha 0..1). Used for tinted backgrounds.
local function blend(color, alpha, base)
    base = base or p.bg
    local function rgb(hex)
        return tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
    end
    local r1, g1, b1 = rgb(color)
    local r2, g2, b2 = rgb(base)
    local function mix(a, b)
        return math.floor(a * alpha + b * (1 - alpha) + 0.5)
    end
    return string.format("#%02X%02X%02X", mix(r1, r2), mix(g1, g2), mix(b1, b2))
end

local bg = transparent and "NONE" or p.bg
local visual = blend(p.accent, dark and 0.22 or 0.18)
local float = { fg = p.fg, bg = p.surface }
local float_border = { fg = p.border, bg = p.surface }
local float_title = { fg = p.strong, bg = p.surface, bold = true }

-- stylua: ignore
local groups = {
    -- Editor ---------------------------------------------------------------
    Normal         = { fg = p.fg, bg = bg },
    NormalNC       = { fg = p.fg, bg = bg },
    NormalFloat    = float,
    FloatBorder    = float_border,
    FloatTitle     = float_title,
    FloatFooter    = { fg = p.muted, bg = p.surface },
    WinSeparator   = { fg = p.border, bg = bg },
    EndOfBuffer    = { fg = p.bg },
    Cursor         = { fg = p.bg, bg = p.accent },
    lCursor        = { link = "Cursor" },
    TermCursor     = { link = "Cursor" },
    CursorLine     = { bg = p.line },
    CursorColumn   = { bg = p.line },
    ColorColumn    = { bg = p.line },
    CursorLineNr   = { fg = p.subtle },
    LineNr         = { fg = p.faint },
    LineNrAbove    = { fg = p.faint },
    LineNrBelow    = { fg = p.faint },
    SignColumn     = { bg = "NONE" },
    CursorLineSign = { bg = p.line },
    CursorLineFold = { fg = p.subtle, bg = p.line },
    FoldColumn     = { fg = p.faint },
    Folded         = { fg = p.muted, bg = p.line },
    NonText        = { fg = p.faint },
    Whitespace     = { fg = p.border },
    SpecialKey     = { fg = p.faint },
    Conceal        = { fg = p.muted },
    Directory      = { fg = p.accent },
    Title          = { fg = p.strong, bold = true },
    Visual         = { bg = visual },
    VisualNOS      = { bg = visual },
    Search         = { fg = p.strong, bg = blend(p.warn, 0.22) },
    IncSearch      = { fg = p.on_accent, bg = p.warn, bold = true },
    CurSearch      = { link = "IncSearch" },
    Substitute     = { fg = p.strong, bg = blend(p.error, 0.35) },
    MatchParen     = { fg = p.accent, bg = p.raised, bold = true },
    QuickFixLine   = { bg = p.raised },
    ModeMsg        = { fg = p.muted },
    MoreMsg        = { fg = p.ok },
    Question       = { fg = p.accent },
    MsgArea        = { fg = p.fg },
    ErrorMsg       = { fg = p.error },
    WarningMsg     = { fg = p.warn },
    WildMenu       = { fg = p.strong, bg = p.raised },

    StatusLine     = { fg = p.muted, bg = p.bar },
    StatusLineNC   = { fg = p.faint, bg = p.bar },
    TabLine        = { fg = p.muted, bg = p.bar },
    TabLineFill    = { bg = p.bar },
    TabLineSel     = { fg = p.strong, bg = bg, bold = true },
    WinBar         = { fg = p.muted, bg = bg },
    WinBarNC       = { fg = p.faint, bg = bg },

    Pmenu          = float,
    PmenuSel       = { fg = p.strong, bg = p.raised },
    PmenuKind      = { fg = p.muted, bg = p.surface },
    PmenuKindSel   = { fg = p.subtle, bg = p.raised },
    PmenuExtra     = { fg = p.muted, bg = p.surface },
    PmenuExtraSel  = { fg = p.subtle, bg = p.raised },
    PmenuMatch     = { fg = p.accent, bg = p.surface, bold = true },
    PmenuMatchSel  = { fg = p.accent, bg = p.raised, bold = true },
    PmenuSbar      = { bg = p.surface },
    PmenuThumb     = { bg = p.border },

    SpellBad       = { undercurl = true, sp = p.error },
    SpellCap       = { undercurl = true, sp = p.warn },
    SpellLocal     = { undercurl = true, sp = p.info },
    SpellRare      = { undercurl = true, sp = p.hint },

    DiffAdd        = { bg = blend(p.ok, 0.14) },
    DiffChange     = { bg = blend(p.accent, 0.10) },
    DiffDelete     = { fg = blend(p.error, 0.5), bg = blend(p.error, 0.12) },
    DiffText       = { bg = blend(p.accent, 0.26) },
    Added          = { fg = p.ok },
    Changed        = { fg = p.accent },
    Removed        = { fg = p.error },

    -- Syntax ---------------------------------------------------------------
    Comment        = { fg = p.muted, italic = true },
    Constant       = { fg = p.constant },
    String         = { fg = p.string },
    Character      = { fg = p.string },
    Number         = { fg = p.constant },
    Boolean        = { fg = p.constant },
    Float          = { fg = p.constant },
    Identifier     = { fg = p.fg },
    Function       = { fg = p.func },
    Statement      = { fg = p.keyword },
    Conditional    = { fg = p.keyword },
    Repeat         = { fg = p.keyword },
    Label          = { fg = p.keyword },
    Operator       = { fg = p.subtle },
    Keyword        = { fg = p.keyword },
    Exception      = { fg = p.keyword },
    PreProc        = { fg = p.keyword },
    Include        = { fg = p.keyword },
    Define         = { fg = p.keyword },
    Macro          = { fg = p.constant },
    Type           = { fg = p.type },
    StorageClass   = { fg = p.keyword },
    Structure      = { fg = p.type },
    Typedef        = { fg = p.type },
    Special        = { fg = p.type },
    SpecialChar    = { fg = p.constant },
    Tag            = { fg = p.type },
    Delimiter      = { fg = p.punct },
    SpecialComment = { fg = p.muted, italic = true },
    Debug          = { fg = p.warn },
    Underlined     = { underline = true },
    Bold           = { bold = true },
    Italic         = { italic = true },
    Error          = { fg = p.error },
    Todo           = { fg = p.accent, bold = true },

    -- Treesitter -----------------------------------------------------------
    ["@variable"]                 = { fg = p.fg },
    ["@variable.builtin"]         = { fg = p.keyword },
    ["@variable.parameter"]       = { fg = p.fg },
    ["@variable.member"]          = { fg = p.property },
    ["@property"]                 = { fg = p.property },
    ["@constant"]                 = { fg = p.constant },
    ["@constant.builtin"]         = { fg = p.constant },
    ["@constant.macro"]           = { fg = p.constant },
    ["@module"]                   = { fg = p.fg },
    ["@module.builtin"]           = { fg = p.keyword },
    ["@label"]                    = { fg = p.keyword },
    ["@string"]                   = { link = "String" },
    ["@string.documentation"]     = { fg = p.muted, italic = true },
    ["@string.escape"]            = { fg = p.constant },
    ["@string.regexp"]            = { fg = p.constant },
    ["@string.special"]           = { fg = p.constant },
    ["@string.special.symbol"]    = { fg = p.constant },
    ["@string.special.url"]       = { fg = p.accent, underline = true },
    ["@character"]                = { link = "Character" },
    ["@number"]                   = { link = "Number" },
    ["@boolean"]                  = { link = "Boolean" },
    ["@type"]                     = { fg = p.type },
    ["@type.builtin"]             = { fg = p.type },
    ["@type.definition"]          = { fg = p.type },
    ["@attribute"]                = { fg = p.constant },
    ["@attribute.builtin"]        = { fg = p.constant },
    ["@function"]                 = { fg = p.func },
    ["@function.builtin"]         = { fg = p.func },
    ["@function.call"]            = { fg = p.func },
    ["@function.macro"]           = { fg = p.constant },
    ["@function.method"]          = { fg = p.func },
    ["@function.method.call"]     = { fg = p.func },
    ["@constructor"]              = { fg = p.type },
    ["@operator"]                 = { fg = p.subtle },
    ["@keyword"]                  = { fg = p.keyword },
    ["@keyword.directive"]        = { fg = p.keyword },
    ["@punctuation.delimiter"]    = { fg = p.punct },
    ["@punctuation.bracket"]      = { fg = p.punct },
    ["@punctuation.special"]      = { fg = p.keyword },
    ["@comment"]                  = { link = "Comment" },
    ["@comment.documentation"]    = { fg = p.muted, italic = true },
    ["@comment.todo"]             = { fg = p.accent, bold = true },
    ["@comment.note"]             = { fg = p.hint, bold = true },
    ["@comment.warning"]          = { fg = p.warn, bold = true },
    ["@comment.error"]            = { fg = p.error, bold = true },
    ["@tag"]                      = { fg = p.type },
    ["@tag.builtin"]              = { fg = p.keyword },
    ["@tag.attribute"]            = { fg = p.subtle },
    ["@tag.delimiter"]            = { fg = p.punct },
    ["@markup.heading"]           = { fg = p.strong, bold = true },
    ["@markup.strong"]            = { fg = p.strong, bold = true },
    ["@markup.italic"]            = { italic = true },
    ["@markup.strikethrough"]     = { strikethrough = true },
    ["@markup.underline"]         = { underline = true },
    ["@markup.quote"]             = { fg = p.subtle, italic = true },
    ["@markup.link"]              = { fg = p.accent },
    ["@markup.link.url"]          = { fg = p.accent, underline = true },
    ["@markup.link.label"]        = { fg = p.accent },
    ["@markup.raw"]               = { fg = p.string },
    ["@markup.list"]              = { fg = p.muted },
    ["@markup.list.checked"]      = { fg = p.ok },
    ["@markup.list.unchecked"]    = { fg = p.muted },
    ["@diff.plus"]                = { fg = p.ok },
    ["@diff.minus"]               = { fg = p.error },
    ["@diff.delta"]               = { fg = p.accent },

    -- LSP semantic tokens (kept in line with treesitter, never louder)
    ["@lsp.type.namespace"]       = { link = "@module" },
    ["@lsp.type.parameter"]       = { link = "@variable.parameter" },
    ["@lsp.type.property"]        = { link = "@property" },
    ["@lsp.type.enumMember"]      = { link = "@constant" },
    ["@lsp.type.typeParameter"]   = { fg = p.type, italic = true },
    ["@lsp.type.interface"]       = { link = "@type" },
    ["@lsp.type.macro"]           = { link = "@function.macro" },
    ["@lsp.type.decorator"]       = { link = "@attribute" },
    ["@lsp.type.lifetime"]        = { fg = p.keyword },
    ["@lsp.mod.deprecated"]       = { strikethrough = true },
    ["@lsp.typemod.variable.readonly"]       = { fg = p.fg },
    ["@lsp.typemod.function.defaultLibrary"] = { link = "@function.builtin" },
    ["@lsp.typemod.variable.defaultLibrary"] = { link = "@variable.builtin" },
    LspReferenceText              = { bg = p.raised },
    LspReferenceRead              = { bg = p.raised },
    LspReferenceWrite             = { bg = blend(p.accent, 0.16) },
    LspInlayHint                  = { fg = p.muted, bg = p.line },
    LspSignatureActiveParameter   = { fg = p.strong, bold = true, underline = true },
    LspCodeLens                   = { fg = p.muted },

    -- Diagnostics: one hue each, quiet tinted virtual text --------------------
    DiagnosticError               = { fg = p.error },
    DiagnosticWarn                = { fg = p.warn },
    DiagnosticInfo                = { fg = p.info },
    DiagnosticHint                = { fg = p.hint },
    DiagnosticOk                  = { fg = p.ok },
    DiagnosticVirtualTextError    = { fg = p.error, bg = blend(p.error, 0.08) },
    DiagnosticVirtualTextWarn     = { fg = p.warn, bg = blend(p.warn, 0.07) },
    DiagnosticVirtualTextInfo     = { fg = p.info, bg = blend(p.info, 0.07) },
    DiagnosticVirtualTextHint     = { fg = p.hint, bg = blend(p.hint, 0.07) },
    DiagnosticUnderlineError      = { undercurl = true, sp = p.error },
    DiagnosticUnderlineWarn       = { undercurl = true, sp = p.warn },
    DiagnosticUnderlineInfo       = { underdotted = true, sp = p.info },
    DiagnosticUnderlineHint       = { underdotted = true, sp = p.hint },
    DiagnosticUnnecessary         = { fg = p.muted },
    DiagnosticDeprecated          = { strikethrough = true },

    -- Git signs ------------------------------------------------------------
    GitSignsAdd                   = { fg = p.ok },
    GitSignsChange                = { fg = p.accent },
    GitSignsDelete                = { fg = p.error },
    GitSignsUntracked             = { fg = p.faint },
    GitSignsCurrentLineBlame      = { fg = p.muted },

    -- Statusline (lua/config/statusline.lua) ---------------------------------
    -- Flat bar a shade off the editor; mode is colored text on a quiet pill.
    StBar      = { fg = p.muted, bg = p.bar },
    StSep      = { fg = p.faint, bg = p.bar },
    StDir      = { fg = p.muted, bg = p.bar },
    StFile     = { fg = p.fg, bg = p.bar, bold = true },
    StModified = { fg = p.accent, bg = p.bar },
    StBranch   = { fg = p.subtle, bg = p.bar },
    StAdd      = { fg = p.ok, bg = p.bar },
    StChange   = { fg = p.accent, bg = p.bar },
    StDelete   = { fg = p.error, bg = p.bar },
    StError    = { fg = p.error, bg = p.bar },
    StWarn     = { fg = p.warn, bg = p.bar },
    StInfo     = { fg = p.info, bg = p.bar },
    StHint     = { fg = p.hint, bg = p.bar },
    StLsp      = { fg = p.muted, bg = p.bar },
    StPos      = { fg = p.subtle, bg = p.bar },
    StMode_normal   = { fg = p.accent, bg = p.raised, bold = true },
    StMode_insert   = { fg = p.ok, bg = p.raised, bold = true },
    StMode_visual   = { fg = p.keyword, bg = p.raised, bold = true },
    StMode_replace  = { fg = p.error, bg = p.raised, bold = true },
    StMode_command  = { fg = p.warn, bg = p.raised, bold = true },
    StMode_terminal = { fg = p.type, bg = p.raised, bold = true },

    -- snacks.nvim ----------------------------------------------------------
    SnacksNormal               = { link = "NormalFloat" },
    SnacksDashboardNormal      = { fg = p.fg, bg = bg },
    SnacksDashboardHeader      = { fg = p.accent, bold = true },
    SnacksDashboardDesc        = { fg = p.fg },
    SnacksDashboardIcon        = { fg = p.muted },
    SnacksDashboardKey         = { fg = p.accent },
    SnacksDashboardFooter      = { fg = p.muted },
    SnacksDashboardSpecial     = { fg = p.subtle },
    SnacksDashboardTitle       = { fg = p.strong, bold = true },
    SnacksDashboardDir         = { fg = p.muted },
    SnacksDashboardFile        = { fg = p.fg },
    SnacksPickerBorder         = float_border,
    SnacksPickerTitle          = float_title,
    SnacksPickerInputBorder    = { fg = blend(p.accent, 0.55, p.surface), bg = p.surface },
    SnacksPickerInputTitle     = float_title,
    SnacksPickerPreviewTitle   = float_title,
    SnacksPickerListTitle      = float_title,
    SnacksPickerPrompt         = { fg = p.accent },
    SnacksPickerMatch          = { fg = p.accent, bold = true },
    SnacksPickerDir            = { fg = p.muted },
    SnacksPickerFile           = { fg = p.fg },
    SnacksPickerListCursorLine = { bg = p.raised },
    SnacksPickerSelected       = { fg = p.accent },
    SnacksPickerTotals         = { fg = p.muted },
    SnacksIndent               = { fg = dark and "#1E2025" or "#EBECEF" },
    SnacksIndentScope          = { fg = dark and "#353943" or "#C9CDD4" },
    SnacksIndentChunk          = { fg = dark and "#353943" or "#C9CDD4" },
    SnacksNotifierInfo         = float,
    SnacksNotifierWarn         = float,
    SnacksNotifierError        = float,
    SnacksNotifierBorderInfo   = float_border,
    SnacksNotifierBorderWarn   = float_border,
    SnacksNotifierBorderError  = float_border,
    SnacksNotifierTitleInfo    = float_title,
    SnacksNotifierTitleWarn    = { fg = p.warn, bg = p.surface, bold = true },
    SnacksNotifierTitleError   = { fg = p.error, bg = p.surface, bold = true },
    SnacksNotifierIconInfo     = { fg = p.info },
    SnacksNotifierIconWarn     = { fg = p.warn },
    SnacksNotifierIconError    = { fg = p.error },
    SnacksInputBorder          = { fg = blend(p.accent, 0.55, p.surface), bg = p.surface },
    SnacksInputTitle           = float_title,
    SnacksInputIcon            = { fg = p.accent },
    SnacksWinBar               = float_title,
    SnacksBackdrop             = { bg = dark and "#000000" or "#6B717D" },

    -- blink.cmp ------------------------------------------------------------
    BlinkCmpMenu               = float,
    BlinkCmpMenuBorder         = float_border,
    BlinkCmpMenuSelection      = { bg = p.raised },
    BlinkCmpScrollBarThumb     = { bg = p.border },
    BlinkCmpLabelMatch         = { fg = p.accent, bold = true },
    BlinkCmpLabelDeprecated    = { fg = p.muted, strikethrough = true },
    BlinkCmpLabelDescription   = { fg = p.muted },
    BlinkCmpLabelDetail        = { fg = p.muted },
    BlinkCmpGhostText          = { fg = p.faint },
    BlinkCmpDoc                = float,
    BlinkCmpDocBorder          = float_border,
    BlinkCmpDocSeparator       = float_border,
    BlinkCmpSignatureHelp      = float,
    BlinkCmpSignatureHelpBorder = float_border,
    BlinkCmpKind               = { fg = p.muted },
    BlinkCmpKindFunction       = { fg = p.func },
    BlinkCmpKindMethod         = { fg = p.func },
    BlinkCmpKindConstructor    = { fg = p.type },
    BlinkCmpKindVariable       = { fg = p.subtle },
    BlinkCmpKindField          = { fg = p.subtle },
    BlinkCmpKindProperty       = { fg = p.subtle },
    BlinkCmpKindClass          = { fg = p.type },
    BlinkCmpKindInterface      = { fg = p.type },
    BlinkCmpKindStruct         = { fg = p.type },
    BlinkCmpKindEnum           = { fg = p.type },
    BlinkCmpKindEnumMember     = { fg = p.constant },
    BlinkCmpKindConstant       = { fg = p.constant },
    BlinkCmpKindModule         = { fg = p.muted },
    BlinkCmpKindKeyword        = { fg = p.keyword },
    BlinkCmpKindSnippet        = { fg = p.muted },
    BlinkCmpKindText           = { fg = p.muted },
    BlinkCmpKindFile           = { fg = p.subtle },
    BlinkCmpKindFolder         = { fg = p.accent },
    BlinkCmpKindColor          = { fg = p.keyword },
    BlinkCmpKindTypeParameter  = { fg = p.type },

    -- which-key ------------------------------------------------------------
    WhichKey          = { fg = p.accent },
    WhichKeyGroup     = { fg = p.keyword },
    WhichKeyDesc      = { fg = p.fg },
    WhichKeySeparator = { fg = p.faint },
    WhichKeyNormal    = { bg = p.surface },
    WhichKeyBorder    = float_border,
    WhichKeyTitle     = float_title,
    WhichKeyIcon      = { fg = p.muted },
    WhichKeyValue     = { fg = p.muted },

    -- flash.nvim -------------------------------------------------------------
    FlashBackdrop = { fg = p.faint },
    FlashMatch    = { fg = p.strong, bg = p.raised },
    FlashCurrent  = { fg = p.on_accent, bg = p.warn },
    FlashLabel    = { fg = p.on_accent, bg = p.accent, bold = true },

    -- mini.icons: the palette's hues, slightly muted so icons never shout ---
    MiniIconsAzure  = { fg = p.accent },
    MiniIconsBlue   = { fg = p.accent },
    MiniIconsCyan   = { fg = p.type },
    MiniIconsGreen  = { fg = p.string },
    MiniIconsGrey   = { fg = p.muted },
    MiniIconsOrange = { fg = p.constant },
    MiniIconsPurple = { fg = p.keyword },
    MiniIconsRed    = { fg = p.error },
    MiniIconsYellow = { fg = p.warn },

    -- oil / lazy / misc ----------------------------------------------------
    OilDir           = { fg = p.accent },
    OilDirIcon       = { fg = p.accent },
    OilLink          = { fg = p.type },
    OilCreate        = { fg = p.ok },
    OilDelete        = { fg = p.error },
    OilMove          = { fg = p.warn },
    OilCopy          = { fg = p.accent },
    LazyH1           = { fg = p.on_accent, bg = p.accent, bold = true },
    LazyButton       = { fg = p.fg, bg = p.raised },
    LazyButtonActive = { fg = p.on_accent, bg = p.accent, bold = true },
    LazySpecial      = { fg = p.accent },
    LazyProgressDone = { fg = p.accent },
    LazyProgressTodo = { fg = p.border },
    MiniHipatternsTodo  = { fg = p.accent, bold = true },
    MiniHipatternsFixme = { fg = p.error, bold = true },
    MiniHipatternsHack  = { fg = p.warn, bold = true },
    MiniHipatternsNote  = { fg = p.hint, bold = true },

    -- nvim-dap -------------------------------------------------------------
    DapBreakpoint  = { fg = p.error },
    DapStopped     = { fg = p.warn },
    DapStoppedLine = { bg = blend(p.warn, 0.12) },
}

for name, spec in pairs(groups) do
    vim.api.nvim_set_hl(0, name, spec)
end

for index, color in ipairs(ansi) do
    vim.g["terminal_color_" .. (index - 1)] = color
end

-- Exposed for anyone who wants it (e.g. require("graphite.palette").accent)
package.loaded["graphite.palette"] = p
