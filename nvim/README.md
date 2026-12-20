# Neovim config

## Requirements

- Neovim 0.11+
- `git`, `rg` (ripgrep), `fd`
- `node`/`npm` on `PATH` (Mason uses npm to install some language servers)
- `wl-clipboard` on Wayland (or `xclip` on X11) for system clipboard support

Formatters are run on save. Missing external formatters are skipped and LSP
formatting is used as a fallback.

## Language support

| Language                  | LSP                                    | Formatter                   |
| ------------------------- | -------------------------------------- | --------------------------- |
| JavaScript / TypeScript   | `vtsls`                                | Prettier, else LSP          |
| HTML / CSS / SCSS         | `html`, `cssls`                        | Prettier, else LSP          |
| Tailwind CSS              | `tailwindcss`                          | —                           |
| Go                        | `gopls`                                | `gofmt`                     |
| Rust                      | `rust_analyzer`                        | `rustfmt`                   |
| Zig                       | `zls`                                  | `zig fmt`                   |
| Lua                       | `lua_ls`                               | `stylua`                    |
| Python (disabled)         | uncomment in `lazy/lsp.lua`            | uncomment in `lazy/conform.lua` |

## Layout

```
init.lua
lua/sdm/
  init.lua        -- autocommands, LSP keymaps
  set.lua         -- editor options
  remap.lua       -- global keymaps
  lazy_init.lua   -- lazy.nvim bootstrap
  lazy/           -- plugin specs (one file per concern)
```

## Useful keymaps

- `<leader>pv` — file explorer
- `<leader>pf` — find files
- `<C-p>` — git files
- `<leader>ps` — grep
- `<leader>gs` — git status
- `<leader>f` — format buffer
- `<C-e>` — Harpoon menu
- `<leader>tt` — Trouble diagnostics
- `<leader>u` — undo tree
- `<leader>` (pause) — which-key groups (normal mode only)

**Git hunks (gitsigns)**
- `]h` / `[h` — next / previous hunk
- `<leader>gp` — preview hunk
- `<leader>gb` — blame line
- `<leader>gS` — stage hunk (works on a visual selection)
- `<leader>gr` — reset hunk (works on a visual selection)
- `<leader>gR` — reset buffer
- `<leader>gd` / `<leader>gD` — diff this / against HEAD

**OpenCode**
- `<leader>oa` — ask about cursor/selection (`@this`)
- `<leader>os` — select prompt/action
- `<leader>ob` — ask about buffer
- `<leader>od` — ask about diagnostics
- `go` + motion / `goo` — send range / line to OpenCode
- In edit diffs: `da` accept all, `dr` reject all, `dp` accept hunk, `do` reject hunk, `]c`/`[c` next/prev change, `q` close

**Writing**
- `ys{motion}{char}`, `cs{char}{char}`, `ds{char}` — surround add/change/delete
- Visual `S{char}` — surround selection, `gS{char}` — linewise surround

**LSP**
- `gd`, `gD`, `gI`, `gy` — definition, declaration, implementation, type definition
- `K` — hover
- `<leader>vws` — workspace symbol
- `<leader>vd` — line diagnostics
- `<leader>vca` — code action
- `<leader>vrr` / `<leader>vrn` — references / rename
- `<leader>vi` — toggle inlay hints
- `]d` / `[d` — next / previous diagnostic

### OpenCode session setup

OpenCode sessions are directory-scoped. Keep the OpenCode TUI running in the
same working directory as Neovim and submit at least one prompt there so a
session exists for that directory (the start screen alone has none). Then
`<leader>oa` etc. target the most recently updated session for the cwd. Save
your buffer before asking — OpenCode reads referenced files from disk.
