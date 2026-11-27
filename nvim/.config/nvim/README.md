# Neovim — Yev (Graphite)

Configuración simple para **Rust** (también Leptos / Dioxus / Trunk) y **frontend**.
Neovim 0.12 + lazy.nvim. Tema **Graphite** (oscuro / claro), igual que Ghostty.

> Si vuelves aquí tras mucho tiempo: abre nvim, pulsa `<Space>` y espera.
> which-key te enseña todos los atajos agrupados.

---

## Qué hay

| Área | Plugin |
| --- | --- |
| Archivos | `oil.nvim`: editas la carpeta como un buffer y `:w` aplica. Renombrar actualiza imports y `mod` |
| Rust | `rustaceanvim` (rust-analyzer + clippy, runnables, tests, macros, debug) y `crates.nvim` (Cargo.toml) |
| Frontend | LSP nativo: ts_ls, eslint, tailwind (también en `view!` / `rsx!` de Rust), html, css, json, emmet, biome |
| Buscador, dashboard, notificaciones, lazygit, terminal, zen, guías de indentación | `snacks.nvim` |
| Autocompletado (también en `:`) | `blink.cmp` |
| Formato al guardar | `conform.nvim` (biome o prettier; Rust con rustfmt) |
| Git | `gitsigns.nvim` + lazygit |
| Debug | `nvim-dap` + `nvim-dap-view` con `lldb-dap` de Xcode |
| Edición | `mini.pairs`, `mini.surround`, `mini.ai`, `mini.hipatterns`, `flash.nvim`, `ts-comments`, `nvim-ts-autotag` |
| Ayuda de atajos | `which-key.nvim` |
| Tema y statusline | `colors/graphite.lua` y `lua/config/statusline.lua` (propios, sin plugin) |

## Estructura

```text
nvim/
├── init.lua                 orden: options → autocmds → statusline → keymaps → lazy → lsp
├── colors/graphite.lua      tema activo (Graphite, oscuro y claro)
├── lsp/                     overrides de servidores (se fusionan con nvim-lspconfig)
├── lua/config/
│   ├── options.lua          opciones
│   ├── autocmds.lua         recarga de archivos, sangría frontend, yank, terminal
│   ├── statusline.lua       statusline plana estilo IDE
│   ├── keymaps.lua          atajos generales y tareas
│   ├── tasks.lua            :Build :Run :Test :Lint :Task
│   ├── lsp.lua              diagnósticos, LspAttach, servidores frontend, tailwind en Rust
│   └── lazy.lua             bootstrap de lazy.nvim
└── lua/plugins/
    ├── oil.lua              explorador
    ├── rust.lua             rustaceanvim + crates.nvim
    ├── ui.lua               snacks, which-key, mini.icons
    ├── completion.lua       blink.cmp
    ├── editor.lua           pares, surround, textobjects, flash, comentarios
    ├── format.lua           conform.nvim
    ├── lsp.lua              nvim-lspconfig (solo aporta configs) + SchemaStore
    ├── treesitter.lua       parsers + autotag
    ├── gitsigns.lua
    ├── nvim-dap.lua
    └── colorscheme.lua      carga colors/graphite.lua
```

## Dependencias

```sh
brew install neovim git lazygit ripgrep fd tree-sitter
brew install --cask font-jetbrains-mono-nerd-font
xcode-select --install   # lldb-dap para el debugger
```

Servidores y formateadores (ninguno es obligatorio; si falta un binario, el servidor no arranca):

```sh
npm i -g typescript-language-server typescript vscode-langservers-extracted \
  @tailwindcss/language-server @olrtg/emmet-language-server @fsouza/prettierd
brew install lua-language-server stylua
rustup component add rust-analyzer rust-src rustfmt clippy
```

Comprobar estado: `:checkhealth rustaceanvim`, `:checkhealth vim.lsp`, `:Lazy`, `:ConformInfo`.

---

## Atajos

Leader = `Space`.

### Archivos (oil)

| Atajo | Acción |
| --- | --- |
| `-` | explorador en la carpeta del archivo |
| `<leader>e` | explorador en la raíz del proyecto |
| `<CR>` / `-` | abrir / subir de carpeta |
| `<C-s>` / `<C-p>` | abrir en split vertical / preview |
| `g.` / `gx` / `g?` | archivos ocultos / abrir fuera / ayuda |
| `q` | cerrar |

Para crear, renombrar, mover o borrar: edita las líneas como texto y guarda con `:w`.
Lo borrado va a la papelera.

### General

| Atajo | Acción |
| --- | --- |
| `<leader>w` / `<leader>q` | guardar / cerrar ventana |
| `<C-h/j/k/l>` | moverse entre ventanas (también desde terminal) |
| `<S-h>` / `<S-l>` | buffer anterior / siguiente |
| `<leader>bd` / `<leader>bo` | cerrar buffer / cerrar los demás |
| `<C-/>` | terminal flotante |
| `<leader>z` | modo zen |
| `J` / `K` (visual) | mover líneas |
| `gsa` / `gsd` / `gsr` | añadir / borrar / cambiar surround |
| `s` + 2 letras + etiqueta | saltar a cualquier sitio (flash) |
| `vaf` / `cif` / `dia` | función entera / cuerpo / argumento (también `c` clase, `o` bloque, `u` llamada, `t` tag) |
| `]f` / `[f` | función siguiente / anterior (`]F` final, `]k` clase) |
| `]]` / `[[` | siguiente / anterior referencia de la palabra |

### Buscar — `<leader>f`

| Atajo | Acción |
| --- | --- |
| `<leader><space>` | búsqueda inteligente (recientes + archivos) |
| `ff` / `fo` | archivos / recientes |
| `fg` / `fw` | grep / palabra bajo el cursor |
| `fb` / `fr` | buffers / reabrir la última búsqueda |
| `fd` | diagnósticos |
| `fs` / `fS` | símbolos del documento / workspace |
| `fh` / `fk` | ayuda / atajos |
| `fu` / `fn` / `fc` | historial de undo / notificaciones / archivos de esta config |

### Código / LSP

| Atajo | Acción |
| --- | --- |
| `gd` / `gD` / `gy` | definición / declaración / tipo |
| `grr` / `gri` | referencias / implementaciones |
| `K` | documentación |
| `<leader>rn` | renombrar |
| `<leader>ca` | code actions |
| `<leader>cd` | diagnóstico de la línea |
| `<leader>cf` | formatear |
| `<leader>co` | organizar imports |
| `<leader>ch` | inlay hints |

Autocompletado: `<C-space>` abrir · `<C-n>`/`<C-p>` moverse · `<CR>` aceptar · `<C-e>` cerrar.

### Rust (solo en archivos `.rs`)

| Atajo | Acción |
| --- | --- |
| `<leader>cr` | ejecutar: elige main, ejemplo o binario |
| `<leader>ct` | tests: el del cursor o elegir |
| `<leader>cd` | diagnóstico completo, como lo pinta cargo |
| `<leader>ce` | explicar el código de error (`E0382`...) |
| `<leader>cm` | expandir macro |
| `<leader>cp` / `<leader>cC` | módulo padre / abrir Cargo.toml |
| `<leader>dd` | depurar: elige binario o test, compila y arranca |

En `Cargo.toml`, crates.nvim muestra la última versión de cada crate y completa nombres y features.

### Tareas — `<leader>t`

`tb` build · `tr` run / dev server · `tt` test · `tl` lint, en la raíz del proyecto.

- Rust: `cargo build/test/clippy`. Run usa `dx serve` (Dioxus), `trunk serve` (Trunk),
  `cargo leptos watch` (Leptos) o `cargo run`.
- Frontend: scripts de `package.json` con el gestor del lockfile (pnpm, bun, yarn o npm).
- `:Task <comando>` ejecuta cualquier cosa en la raíz.

### Debug — `<leader>d`

`<leader>dd` (Rust) para empezar · `F5` continuar · `F9` breakpoint · `F10` / `F11` / `S-F11` step over / into / out.
`<leader>dB` breakpoint condicional · `dC` hasta el cursor · `dv` panel · `dw` vigilar expresión · `dt` terminar.

### Git — `<leader>g`

| Atajo | Acción |
| --- | --- |
| `gg` | lazygit flotante (también `:Lazygit`) |
| `gf` | historial del archivo en lazygit |
| `gl` / `gS` | log / status en el buscador |
| `gB` | abrir el archivo en GitHub |
| `]h` / `[h` | siguiente / anterior cambio |
| `gp` / `gs` / `gr` / `gu` | preview / stage / descartar / deshacer stage |
| `gb` / `gd` / `gq` | blame / diff / cambios al quickfix |

### UI — `<leader>u`

| Atajo | Acción |
| --- | --- |
| `ub` / `ut` | tema claro / oscuro · fondo transparente / sólido |
| `ud` / `ug` / `uD` | diagnósticos / guías de indentación / atenuar fuera del bloque |
| `uw` / `ul` | wrap / números relativos |
| `un` / `uf` | cerrar notificaciones / formato al guardar |

---

## Tema (Graphite)

`colors/graphite.lua`: oscuro sobrio estilo Linear / Vercel / Raycast, con variante clara. Casi todo el código va en el color del texto; solo cinco tonos tienen significado (palabra clave, función, tipo, string, constante) y la puntuación pasa a gris. El azul de acento se reserva para el foco: cursor, selección, coincidencias, modo. Ghostty usa `themes/graphite-dark` / `themes/graphite-light` con la misma paleta, y `:terminal` / lazygit heredan esos 16 colores.

- `<leader>ub` alterna claro/oscuro · `<leader>ut` alterna transparencia (activada por defecto, deja ver la opacidad de Ghostty).
- Barra de estado propia (`lua/config/statusline.lua`): modo, ruta `… › a › b › archivo` (últimas 3 carpetas), git · diagnósticos, LSP, `línea:col`, `LF`, `UTF-8`, indentación. En picker, explorador, Lazy o terminal muestra solo su nombre.
- Para cambiar colores: la paleta `p` (y `ansi`) al principio de `colors/graphite.lua`; los grupos `St*` de la statusline están en el mismo archivo. Si tocas un color, cámbialo también en `ghostty/.config/ghostty/themes/graphite-*`.
