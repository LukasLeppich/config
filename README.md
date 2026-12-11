# Neovim configuration

Requires Neovim 0.12.0 or newer, Git, a C compiler, curl, tar,
tree-sitter-cli 0.26.1+, Node.js/npm, and Go. First startup installs lazy.nvim
and missing plugins. Mason installs the language servers declared in
`lua/lukas/lazy/lsp.lua`; Treesitter installs the parsers in
`lua/lukas/lazy/treesitter.lua`. Initial downloads need network access. A
system clipboard provider (for example, `wl-clipboard` on Wayland) is needed
for the shared clipboard.

## Sharing and updating

This configuration is tracked at https://github.com/LukasLeppich/config.
On another installation, back up any existing Neovim configuration before
cloning into the configuration directory:

```sh
git clone https://github.com/LukasLeppich/config.git ~/.config/nvim
```

To update an existing checkout:

```sh
cd ~/.config/nvim
git pull --ff-only
```

Restart Neovim and run `:Lazy restore` to match the committed plugin revisions.
Install the dependencies listed above on each machine; language servers and
parsers are installed locally, not stored in this repository.

To share local changes, review and commit the intended files, then run
`git push`. Commit local changes before pulling, and never commit undo history,
swap files, or credentials.

## Maintenance

- `:Lazy` manages plugins; `lazy-lock.json` records plugin revisions.
- `:Lazy restore` restores the plugin revisions in the lockfile.
- `:Mason` shows language-server installation status. Server versions are not
  pinned by the plugin lockfile.
- `:TSUpdate` updates parsers. Treesitter uses the rewritten `main` branch;
  add or remove parsers in `lua/lukas/lazy/treesitter.lua`.
- `:checkhealth` checks external dependencies and providers.

LSP mappings are buffer-local: `gh` hover, `gd` definition, `gD` declaration,
`gi` implementation, `go` type definition, `gr` references, `gs` signature
help, F2 rename, F3 format, and F4 code actions. F3 chooses one formatter;
JavaScript/TypeScript use `ts_ls`, with ESLint fixes additionally run on save.
Enter accepts completion only after a suggestion is selected.

The file tree is neo-tree.nvim: `<leader>e` toggles it and `<leader>E` reveals
the current file. It follows the current buffer and shows dotfiles and
git-ignored files. A Nerd Font is recommended for the file icons.

Fuzzy file finding is Telescope: `<C-p>` opens `find_files`, searching from the
current working directory.

Surrounding pairs are nvim-surround: `ys{motion}{char}` adds, `ds{char}` deletes,
and `cs{old}{new}` changes a surrounding pair (`S{char}` in visual mode).

## Private state

Undo history lives in `stdpath("state") .. "/undo"` with directory permissions
0700. Swap files use Neovim's standard location for crash recovery. Common
secret filenames (`.env`, `.env.*`, `auth.json`, `credentials.json`, SSH private
keys named `id_rsa` or `id_ed25519`, and `.pem`/`.key` files) have persistent
undo, swap files, and modelines disabled. This filename heuristic is not a
complete secret-detection mechanism and does not erase existing history.

The old `undodir/` is intentionally untouched. Review it privately before
archiving or deleting it: undo history can contain past credentials. Do not
commit it. The `.gitignore` excludes this directory and common swap files.

Run the configuration smoke tests with:

```sh
nvim --headless -i NONE '+lua local ok, err = pcall(dofile, "tests/smoke.lua"); if not ok then print(err); vim.cmd("cquit 1") end'
```
