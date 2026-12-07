-- vim-fugitive: git inside Neovim. :Git opens a status window where you stage files
-- and hunks, and commit. The commit message opens in a Neovim buffer, so the git
-- hooks fill it in and check it, the same as committing from the shell.
vim.pack.add(
  { "https://github.com/tpope/vim-fugitive" },
  { load = true }
)
