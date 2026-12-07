-- which-key: shows a pop-up of your leader keys and what they do.
-- The group names below label each <Leader> prefix used in lua/keymap, the terminal and ftplugins.
vim.pack.add(
  { "https://github.com/folke/which-key.nvim" },
  { load = true }
)

local wk = require("which-key")
wk.setup({})

local groups = {
  f = "find",
  w = "window",
  x = "copy",
  b = "buffer",
  t = "terminal",
  r = "run",
  m = "markdown",
  g = "git",
}

for key, name in pairs(groups) do
  wk.add({ { "<Leader>" .. key, group = name } })
end
