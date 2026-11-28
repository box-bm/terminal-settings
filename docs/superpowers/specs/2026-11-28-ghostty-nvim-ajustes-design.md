# Ajustes de Ghostty 1.4.0 y Neovim 0.12.6

## Intención
La configuración de Ghostty se hizo en la 1.2.3. Hay que ponerla al día, leer mejor Markdown,
distinguir los paneles divididos y reparar lo que no funciona en Neovim (empezando por `ruby_lsp`).

## Objetivos y límites
- Sí: reparar y modernizar, conservando los plugins principales y el tema.
- No: cambiar de motor de autocompletado, reorganizar archivos ni actualizar versiones de plugins.
- Sería un fallo: perder el fondo negro o la paleta fría, o dar por bueno algo sin comprobarlo.
- Restricciones: no se modifica el Ruby del sistema. `neon/` no se abre ni se sube.

## Enfoques
- **A. Reparar y modernizar (elegido):** corrige los fallos sin cambiar de entorno; requiere instalar herramientas.
- B. Renovar (`blink.cmp`, un archivo por plugin): más limpio, pero con más cambios que volver a probar.
- C. Mínimo (divisor, Markdown, Ruby, Treesitter): deja los demás fallos.

## Cambios

### Ghostty
- `split-divider-color = #33b1ff`
- `unfocused-split-opacity = 0.85`
- `copy-on-select = none` (equivale al `false` actual)

### Markdown
- `render-markdown.nvim` en Neovim, con ajuste de líneas en archivos Markdown.
- `glow` para leer desde la terminal. No cambia las respuestas de Claude Code.

### Ruby
- Instalar con `rbenv` la última versión estable, definirla como global y activar `rbenv` en zsh.
- Quitar `LDFLAGS` y `CPPFLAGS` de `/opt/homebrew/opt/ruby` si se confirma que nada los usa.
- Instalar `ruby_lsp` con Mason y comprobar que arranca en un archivo Ruby.

### Neovim
- Treesitter: instalar `tree-sitter-cli`, usar la API actual (`install` y `vim.treesitter.start`).
  La selección incremental pasa a la que trae Neovim; se asigna a `Enter` y `Backspace` si funciona
  sin romper `Enter` en quickfix y la línea de comandos.
- LSP: pasar las capacidades de `cmp-nvim-lsp`, quitar la activación redundante y
  actualizar las opciones de diagnósticos.
- Formato y linting: instalar `prettier`, `stylua`, `eslint_d` y `ruff` (con Mason y de forma
  declarada en la configuración); cambiar `lsp_fallback` por `lsp_format`.
- Imágenes: instalar `imagemagick` y `librsvg`.
- `gitsigns`: usar `nav_hunk`.
- Limpieza: un solo `<leader>bd`, `mini.bufremove` sin duplicar y fuera la referencia a `jellybeans`.
- `CLAUDE.md`: corregir el tema que describe.

### Atajos que cambian
| Antes | Después |
|---|---|
| `<leader>f` (formatear) | `<leader>cf` |
| `<leader>fgc`, `fgs`, `fgb` | `<leader>gc`, `gs`, `gB` |
| `gr`, `gi`, `gt` (LSP) | `grr`, `gri`, `grt` (los de Neovim); `gi` y `gt` recuperan su función original |

### Repositorio
- Añadir `neon/` a `.gitignore`.

## Fuera de alcance
Rust (`rust_analyzer` queda como está) y los cambios sin confirmar que ya había en el repositorio.

## Comprobaciones
- `ghostty +validate-config` sin errores. El divisor lo confirmas tú a simple vista.
- Neovim arranca sin errores; `checkhealth` sin los avisos de las herramientas instaladas.
- `ruby_lsp` y `lua_ls` se conectan en un archivo de prueba; los demás se informan según lo que se pruebe.
- Parsers instalados y resaltado activo en Ruby y Markdown; formato probado en Lua y JSON.

## A criterio de quien implemente
Opciones de `render-markdown.nvim` y el orden de los cambios.
