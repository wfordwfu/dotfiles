-- obsidian.nvim: work with the Obsidian vault at $OBSIDIAN_PATH.
-- Commands use the :Obsidian <subcommand> form, e.g. :Obsidian today.
-- Search and completion use ripgrep (rg) when it's installed.
local obsidian_path = os.getenv("OBSIDIAN_PATH")
if not obsidian_path then
  return
end

vim.pack.add({
  { src = "https://github.com/obsidian-nvim/obsidian.nvim", version = vim.version.range("*") },
}, { load = true })

require("obsidian").setup({
  legacy_commands = false,
  workspaces = {
    { name = "personal", path = obsidian_path },
  },
  templates = {
    folder = "system/templates",
  },
  daily_notes = {
    folder = "inbox",
    template = "daily",
  },
})
