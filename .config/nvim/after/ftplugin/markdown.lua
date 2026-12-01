-- Markdown: settings for editing and writing longer notes.
-- Neovim runs this for each Markdown buffer. Plugins are optional: pencil is
-- used when it loaded, with plain built-in settings as the fallback.

local options = {
  spell = true,
  spelllang = "en_us",
  foldmethod = "expr",
  foldexpr = "v:lua.vim.treesitter.foldexpr()",
  foldlevel = 99, -- start with every section open; za folds one
}

for name, value in pairs(options) do
  vim.opt_local[name] = value
end

-- Soft wrapping for prose: pencil if it loaded, otherwise the built-in equivalent.
if vim.fn.exists(":SoftPencil") == 2 then
  vim.cmd("SoftPencil")
else
  local wrapping = {
    wrap = true,
    linebreak = true,
    breakindent = true,
  }
  for name, value in pairs(wrapping) do
    vim.opt_local[name] = value
  end
  vim.keymap.set("n", "j", "gj", { buffer = true, desc = "Down one screen line" })
  vim.keymap.set("n", "k", "gk", { buffer = true, desc = "Up one screen line" })
end

-- Preview the buffer, unsaved changes included, with glow in a new tab.
-- Quitting glow (q) closes the tab.
local function preview()
  if vim.fn.executable("glow") == 0 then
    vim.notify("glow isn't installed (it's in the everyday brew group: brewgroups install everyday)", vim.log.levels.WARN)
    return
  end
  local tmp = vim.fn.tempname() .. ".md"
  vim.fn.writefile(vim.api.nvim_buf_get_lines(0, 0, -1, false), tmp)
  vim.cmd.tabnew()
  local buf = vim.api.nvim_get_current_buf()
  vim.fn.jobstart({ "glow", "--pager", tmp }, {
    term = true,
    on_exit = function()
      vim.fn.delete(tmp)
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(buf) then
          vim.api.nvim_buf_delete(buf, { force = true })
        end
      end)
    end,
  })
  vim.cmd.startinsert()
end

-- Hide or show Markdown syntax (code fences, link brackets). Hidden is the default
-- when pencil is loaded; this remembers the level so toggling back restores it.
local function toggle_conceal()
  if vim.wo.conceallevel > 0 then
    vim.b.markdown_conceallevel = vim.wo.conceallevel
    vim.wo.conceallevel = 0
    vim.notify("Markdown syntax shown")
  else
    vim.wo.conceallevel = vim.b.markdown_conceallevel or 2
    vim.notify("Markdown syntax hidden")
  end
end

vim.keymap.set("n", "<Leader>mp", preview, { buffer = true, desc = "Markdown preview (glow)" })
vim.keymap.set("n", "<Leader>mc", toggle_conceal, { buffer = true, desc = "Toggle hidden Markdown syntax" })
