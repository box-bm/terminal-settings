# Ajustes de Ghostty y Neovim: plan de implementación

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Poner al día Ghostty 1.4.0 y reparar y modernizar Neovim 0.12.6.

**Architecture:** Se editan los archivos existentes del repositorio, sin reorganizarlos. Cada tarea termina con una comprobación ejecutable (CLI de Ghostty o Neovim en modo headless).

**Tech Stack:** Ghostty, Neovim, lazy.nvim, Mason, nvim-treesitter (API nueva), rbenv, Homebrew, zsh.

**Spec:** `docs/superpowers/specs/2026-11-28-ghostty-nvim-ajustes-design.md`

## Global Constraints
- Conservar plugins principales, tema, fondo `#000000` y paleta fría.
- No actualizar plugins: no ejecutar `:Lazy sync` ni `:Lazy update`. `lazy-lock.json` solo cambia por añadir `render-markdown.nvim` y quitar `mini.bufremove`.
- No modificar el Ruby del sistema. No abrir `neon/`.
- Sin commits: no se han pedido y hay cambios previos sin confirmar, que no se revierten. Cada tarea cierra revisando `git diff` de sus archivos.
- Fuera de alcance: Rust.
- Los scripts y archivos de prueba van al scratchpad de la sesión (`$S`).

## Review Focus
1. Abrir un tipo de archivo sin parser (p. ej. `.txt`): no debe aparecer ningún error.
2. `Enter` en quickfix y en la ventana de comandos (`q:`): conserva su función original (tarea 4).
3. Guardar un archivo cuando falta el formateador o el proyecto no tiene configuración de ESLint: se guarda sin errores (tarea 5).
4. Abrir Ruby en un proyecto sin `Gemfile` o con `Gemfile` sin lock: `ruby_lsp` conecta o informa la causa; Neovim sigue usable (tarea 3).
5. Un shell nuevo sin `rbenv` instalado (otra máquina que use estos dotfiles): zsh arranca sin errores (tarea 3).

---

### Task 1: Ghostty y `.gitignore`
**Files:** Modify `ghostty/config`, `.gitignore`

- [ ] Poner `split-divider-color = #33b1ff`, `unfocused-split-opacity = 0.85`, `copy-on-select = none`.
- [ ] Añadir `neon/` a `.gitignore`.
- [ ] Verificar: `/Applications/Ghostty.app/Contents/MacOS/ghostty +validate-config` sale con 0 y sin salida; `+show-config` muestra los tres valores; `git check-ignore neon/credentials.json` imprime la ruta.

### Task 2: Herramientas del sistema
- [ ] `brew install tree-sitter-cli glow imagemagick librsvg`
- [ ] Verificar: `tree-sitter --version` (0.26.1 o superior), `glow --version`, `magick -version`, `rsvg-convert --version` salen con 0.
- [ ] `glow docs/superpowers/specs/2026-11-28-ghostty-nvim-ajustes-design.md` muestra el documento.

### Task 3: Ruby y `ruby_lsp`
**Files:** Modify `dotfiles/zsh/env.zsh`, `dotfiles/zsh/paths.zsh`
**Produces:** `ruby` de rbenv en el `PATH`, que Mason usa al instalar.

- [ ] `rbenv install 4.0.10 && rbenv global 4.0.10` (última estable que lista `rbenv install -l`).
- [ ] Quitar `LDFLAGS` y `CPPFLAGS` de `env.zsh` (`/opt/homebrew/opt/ruby` no existe).
- [ ] Al final de `paths.zsh`, ejecutar `eval "$(rbenv init - zsh)"` solo si `command -v rbenv` tiene éxito.
- [ ] Verificar: `zsh -ic 'ruby -v; which ruby'` muestra 4.0.10 bajo `~/.rbenv`; `/usr/bin/ruby -v` sigue en 2.6.10.
- [ ] Verificar la guarda (foco 5): hacer `source` de `paths.zsh` con `zsh -f` y `PATH=/usr/bin:/bin` no imprime errores.
- [ ] Desde `zsh -ic`, instalar con `nvim --headless "+MasonInstall ruby-lsp" +qa`; existe `~/.local/share/nvim/mason/bin/ruby-lsp`. Si falla con 4.0.10, informar el error y consultar antes de cambiar de versión.
- [ ] Script `$S/lsp_check.lua`: tras abrir un archivo, esperar hasta 60 s a `vim.lsp.get_clients({bufnr=0})` e imprimir los nombres. Con `$S/rb/a.rb` (sin `Gemfile`) incluye `ruby_lsp`.
- [ ] Foco 4: repetir con un `Gemfile` sin lock en `$S/rb2/`. No usar los proyectos de `~/Developer`, porque ruby-lsp escribe `.ruby-lsp/` en ellos.

### Task 4: Treesitter y selección incremental
**Files:** Modify `nvim/lua/plugin/treesitter.lua`

- [ ] Sustituir el `setup` antiguo por `require("nvim-treesitter").install(parsers)`, con la misma lista de 19 lenguajes.
- [ ] Autocmd `FileType`: resolver el lenguaje con `vim.treesitter.language.get_lang`, arrancar con `pcall(vim.treesitter.start, buf, lang)` y, si arranca y hay consulta `indents`, poner `indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"`.
- [ ] En ese autocmd, solo si `buftype == ""` y arrancó: mapas locales al búfer, con `remap = true`: `n <CR> -> van`, `x <CR> -> an`, `x <BS> -> in`. Se elimina `<S-CR>` (no hay equivalente).
- [ ] Instalar y esperar: `nvim --headless -c 'lua require("nvim-treesitter").install({...}):wait(300000)' -c qa`.
- [ ] Verificar: Ruby y Markdown tienen `vim.treesitter.highlighter.active[buf]`; en Ruby, `<CR><CR>` amplía la selección y `<BS>` la reduce.
- [ ] Focos 1 y 2: abrir `.txt` no da errores; en quickfix y `q:`, `maparg("<CR>","n",false,true).buffer` no es 1 por este mapa.

### Task 5: LSP, formato y linting
**Files:** Modify `nvim/lua/plugin/{lsp,formatting,linters,gitsigns,telescope}.lua`

- [ ] `lsp.lua`: `vim.lsp.config("*", { capabilities = require("cmp_nvim_lsp").default_capabilities() })` antes de activar servidores. Dejar una sola lista `servers` en `ensure_installed`, con `automatic_enable` (por defecto) y sin el bucle `vim.lsp.enable`. Conservar `dartls`.
- [ ] `lsp.lua`: `source = true` en lugar de `"always"`; borrar los mapas `gr`, `gi`, `gt`.
- [ ] `lsp.lua`: lista `tools = { "prettier", "stylua", "eslint_d", "ruff" }`; tras `mason.setup`, con `require("mason-registry").refresh`, instalar las que no estén instaladas ni instalándose.
- [ ] `formatting.lua`: `lsp_format = "never"` en lugar de `lsp_fallback = false`; mapa de formato en `<leader>cf`.
- [ ] `telescope.lua`: `<leader>gc` commits, `<leader>gs` status, `<leader>gB` branches; quitar `fgc`, `fgs`, `fgb`.
- [ ] `gitsigns.lua`: `]h` y `[h` usan `nav_hunk("next")` y `nav_hunk("prev")`.
- [ ] Instalar: `nvim --headless "+MasonInstall prettier stylua eslint_d ruff" +qa`.
- [ ] Verificar: con `lsp_check.lua`, un `.lua` conecta `lua_ls` y `ruby_lsp` sigue conectando; `vim.lsp.config["*"].capabilities` no es nil.
- [ ] Verificar: guardar `$S/f.lua` con `local   x=1` deja `local x = 1`; guardar `$S/f.json` con `{"a":1}` deja `{ "a": 1 }`.
- [ ] Foco 3: guardar un `.js` sin configuración de ESLint, y un `.lua` con `formatters.stylua.command` apuntando a un binario inexistente: ambos se escriben, sin traceback.
- [ ] Verificar mapas: `maparg("<leader>f","n")` vacío o sin acción de formato; `<leader>cf`, `gc`, `gs`, `gB` definidos.

### Task 6: Markdown y limpieza
**Files:** Modify `nvim/lua/plugins.lua`, `nvim/init.lua`, `nvim/lua/remap.lua`, `nvim/lua/config/lazy.lua`, `nvim/lua/plugin/telescope.lua`, `nvim/lazy-lock.json`, `CLAUDE.md`
**Consumes:** parsers `markdown` y `markdown_inline` (tarea 4).

- [ ] Añadir `MeanderingProgrammer/render-markdown.nvim` con `ft = { "markdown" }`, dependencias `nvim-treesitter` y `nvim-web-devicons`, y `opts = {}`.
- [ ] En `init.lua`, autocmd `FileType markdown` con opciones locales a la ventana: `wrap`, `linebreak`, `breakindent`.
- [ ] Quitar `echasnovski/mini.bufremove` (lo aporta `mini.nvim`) y el `<leader>bd` de `remap.lua`.
- [ ] Quitar `<leader>f` vacío solo si impide el grupo de which-key; si se quita, registrar el grupo `+Find/Search` con `which-key`.
- [ ] En `lazy.lua`, `install.colorscheme = { "oxocarbon" }`.
- [ ] En `CLAUDE.md`, corregir los temas: Ghostty usa la paleta propia "Coldcarbon"; Neovim, oxocarbon.
- [ ] Instalar solo lo que falta: `nvim --headless "+Lazy! install" +qa` y después `"+Lazy! clean"`.
- [ ] Verificar: `git diff nvim/lazy-lock.json` no añade cambios de versión respecto al estado previo (comparar con una copia en `$S` hecha antes), salvo las dos entradas previstas.
- [ ] Verificar: en un `.md`, `package.loaded["render-markdown"]` existe y `vim.wo.wrap` es true; `<leader>bd` y `require("mini.bufremove")` funcionan.

### Task 7: Verificación final
- [ ] `nvim --headless +qa` sin errores (se ignora el aviso de image.nvim sobre el terminal, propio del modo headless).
- [ ] `checkhealth conform nvim-treesitter vim.deprecated`: sin `ERROR` y sin formateadores ausentes. Informar cualquier aviso restante.
- [ ] `ghostty +validate-config` y `zsh -ic exit` sin errores.
- [ ] Revisar `git status` y `git diff`: solo cambios previstos.
- [ ] Pedir al usuario la comprobación visual: recargar Ghostty (`cmd+shift+,`), abrir un split con `cmd+d`, y abrir un `.md` en nvim.
