-- vim-pencil: writing mode for prose (soft wrapping, prose-friendly motions).
-- Turn it on in a buffer with :Pencil (or :SoftPencil / :HardPencil).
vim.g["pencil#wrapModeDefault"] = "soft"

vim.pack.add(
  { "https://github.com/preservim/vim-pencil" },
  { load = true }
)
