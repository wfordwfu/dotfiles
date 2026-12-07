-- vim-fugitive: git inside Neovim. :Git opens a status window where you stage files
-- and hunks, and commit. The commit message opens in a Neovim buffer, so the git
-- hooks fill it in and check it, the same as committing from the shell.
-- In the status window, press g? for fugitive's own keys (s stage, u unstage, = diff, cc commit).
vim.pack.add(
  { "https://github.com/tpope/vim-fugitive" },
  { load = true }
)

-- Keys live here rather than in lua/keymap, so they only exist when fugitive does.
local keys = {
  { "<Leader>gs", "<Cmd>Git<CR>",              "Status: stage, unstage, diff, commit (g? for keys)" },
  { "<Leader>gd", "<Cmd>Gdiffsplit<CR>",       "Diff this file against what's staged" },
  { "<Leader>gw", "<Cmd>Gwrite<CR>",           "Stage this whole file" },
  { "<Leader>gc", "<Cmd>Git commit<CR>",       "Commit what's staged" },
  { "<Leader>gb", "<Cmd>Git blame<CR>",        "Blame: who last changed each line" },
  { "<Leader>gl", "<Cmd>Git log --oneline<CR>", "Log of commits" },
  { "<Leader>gp", "<Cmd>Git push<CR>",         "Push" },
}
for _, k in ipairs(keys) do
  vim.keymap.set("n", k[1], k[2], { desc = k[3] })
end
