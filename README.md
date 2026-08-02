# Neovim Config

A small, hand-rolled Neovim configuration. No distro, no framework — just
[lazy.nvim](https://github.com/folke/lazy.nvim), a flat list of plugins, and one
config file per plugin.

Built and tested against **Neovim 0.12+** (it uses the modern `vim.lsp.config()`
API, so older versions won't work).

## Layout

```
init.lua                  entry point — leader key, PATH, load order
lazy-lock.json            pinned plugin revisions (committed on purpose)
jdtls/lombok.jar          Lombok agent for the Java language server
lua/
├── lazy-config.lua       bootstraps lazy.nvim, then loads lua/plugins.lua
├── plugins.lua           the plugin list — specs only, no configuration
├── keymap.lua            every keybinding, in one which-key table
└── config/
    ├── options.lua       editor options + colorscheme
    ├── lsp.lua           language server definitions
    ├── cmp.lua           completion
    ├── treesitter.lua    parsers + highlighting
    ├── dap.lua           debugger
    ├── telescope.lua     fuzzy finder
    └── ...               one file per remaining plugin
```

The organizing idea: **`plugins.lua` says *what* is installed, `lua/config/*.lua`
says *how* it behaves.** Plugin specs stay one-liners wherever possible so the
list stays skimmable; anything that needs real setup gets its own file.

## Load order

`init.lua` is deliberately explicit rather than globbing the config directory,
because a few things care about ordering:

1. **Leader is set first** (`,`) — lazy.nvim reads it while registering keys.
2. **netrw is disabled** before anything else, so nvim-tree owns file browsing.
3. **`lazy-config`** bootstraps the plugin manager (clones it on first launch if
   missing) and installs everything from `plugins.lua`.
4. **Plugin configs** run next, in the order listed. `config.lackluster` must
   come before `config.options`, which is where `colorscheme` is actually applied.
5. **`keymap`** runs last, once every plugin command it references exists.

Adding a plugin is a two-step move: add the spec to `plugins.lua`, and — if it
needs configuring — add `lua/config/<name>.lua` and a `require` line in
`init.lua`.

## The load-bearing plugins

Plugins come and go from `plugins.lua`. These are the ones the config is actually
built around, and swapping any of them out means rewriting other files too.

### which-key — the keybinding layer

`lua/keymap.lua` doesn't use `vim.keymap.set` at all. Every mapping goes through
`wk.add({ ... })` with a `desc`, which means the popup help is always accurate by
construction — there's no separate list to keep in sync. Pressing `<leader>` (or
`<leader>?` for buffer-local maps) shows what's available.

Bindings are grouped by concern: file tree under `<leader>e`, Telescope under
`<leader>f`, git under `<leader>g`, LSP navigation on the bare `g` prefix, code
actions on `c`, and the debugger on the function keys.

### nvim-cmp — completion

`lua/config/cmp.lua` wires LSP → LuaSnip → buffer as completion sources, in that
priority order, plus separate setups for `/` search and `:` cmdline completion.

Two deliberate choices: documentation windows are **off by default** (`<C-k>`
toggles them, so the popup stays narrow until you ask), and `<CR>` confirms the
selected item rather than inserting a newline.

nvim-autopairs hooks cmp's `confirm_done` event, so accepting a function
completion also closes its parens.

### LSP — `lua/config/lsp.lua`

Servers are declared with `vim.lsp.config()` and switched on with
`vim.lsp.enable()`. No mason, no lspconfig — **language servers are expected to
be on your `PATH` already**, installed however you normally install them.
`init.lua` prepends `~/.cargo/bin` and `/opt/homebrew/bin` to `PATH` to help with
that.

Currently wired up: `jdtls` (Java), `lua_ls`, `rust-analyzer`, `pylsp`,
`postgres_lsp`, `yamlls`, and `ts_ls`.

Two pieces worth knowing about:

- **Java** loads `jdtls/lombok.jar` as a JVM agent (the file is vendored in this
  repo; see the comment in `lsp.lua` for how to update it), and keeps its
  workspace data in `stdpath("cache")/jdtls/<project-name>` so projects don't
  collide. A `BufReadCmd` autocmd handles `jdt://` URIs, which is what makes
  "go to definition" work when it lands inside a decompiled dependency.
- **Formatting** is custom. `cf` runs `format_buffer()` in `keymap.lua`, which
  picks a formatter based on the attached client — `google-java-format` for Java,
  `stylua` for Lua when it's installed — and falls back to `vim.lsp.buf.format()`
  for everything else.

### Treesitter

`lua/config/treesitter.lua` uses the `main` branch API. Parsers are listed in one
`ensure_installed` table, and a `FileType` autocmd starts highlighting and sets
the treesitter-based `indentexpr` for exactly those filetypes. Adding a language
means adding one string to that table.

### Telescope

Standard fuzzy finder, but `lua/config/telescope.lua` remaps the picker
navigation to be homerow-friendly: `<C-j>`/`<C-k>` move the selection,
`<C-n>`/`<C-p>` cycle prompt history, and `<Tab>` multi-selects. `<C-q>` sends
results to the quickfix list.

Only two pickers are bound by default — `<leader>ff` for files and `<leader>ft`
for grep — everything else is via `:Telescope`.

### DAP

`lua/config/dap.lua` configures `rust-gdb` as the only adapter, with three
launch/attach configurations. nvim-dap-ui opens automatically when a session
starts and closes when it ends. Other languages are unconfigured.

## Theme

`lackluster` — a low-saturation grayscale theme, tweaked in
`lua/config/lackluster.lua` (green strings, orange types, gray keywords, darker
background). A few other colorschemes stay installed in `plugins.lua` for quick
`:colorscheme` switching; the active one is set in `lua/config/options.lua`.

Borders are `single` everywhere — set globally via `vim.o.winborder`, and
repeated in the cmp, gitsigns, and LSP configs for the windows that don't inherit it.

## Editor defaults

Two-space indent, no line wrap, absolute line numbers, system clipboard for
yank/paste (`unnamedplus`), and incremental search. All in
`lua/config/options.lua`.

## External dependencies

Beyond Neovim itself:

- **git** — lazy.nvim clones plugins
- **A Nerd Font** — icons in the file tree, statusline, and dashboard
- **ripgrep** — Telescope `live_grep`
- **Language servers** for whatever you edit (see the LSP section)
- **`google-java-format`** / **`stylua`** — optional, for the `cf` formatter
- **`rust-gdb`** — optional, for debugging

## Install

```sh
git clone <this-repo> ~/.config/nvim
nvim
```

First launch bootstraps lazy.nvim, installs everything at the revisions pinned in
`lazy-lock.json`, and compiles treesitter parsers. Run `:checkhealth` afterwards
to find anything missing from `PATH`.
