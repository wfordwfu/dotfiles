-- Your own settings first: none of these depend on a plugin.
require "keymap"
require "options"

local obsidian_path = os.getenv("OBSIDIAN_PATH")

if obsidian_path then
    local utils = require("obsidian-utils")

    vim.api.nvim_create_user_command("SaveToFabric", function(opts)
      utils.save_to_obsidian(opts.args, "notes/fabric")
    end, {
        nargs = 1,
        desc = "Saves current buffer to notes/fabric in obsidian",
    })

    vim.api.nvim_create_user_command("FabricYT", function(opts)
      utils.process_fabricyt(opts)
    end, {
        nargs = '*',
        desc = "Process URL from clipboard through fabric cli with space separated patterns",
    })
end

require('terminal').setup({
  width_percentage = 90,      -- Width as percentage of screen
  height_percentage = 90,     -- Height as percentage of screen
  border = 'rounded',         -- Window border style
  insert_on_open = true,      -- Enter insert mode when opening terminal

  -- Skip patterns (when sending code to terminal)
  skip_patterns = {
    shebang = true,           -- Skip lines starting with #!
    shebang_pattern = "^%s*#!"
  },

  keys = {
    toggle = '<Leader>tt',    -- Toggle terminal window
    send_line = '<Leader>tl', -- Send current line
    send_selection = '<Leader>tv', -- Send visual selection
    send_to_cursor = '<Leader>tp', -- Send buffer up to cursor
    send_buffer = '<Leader>tb' -- Send entire buffer
  }
})

-- Plugins: each one loads on its own, so one failing can't stop the rest.
local pack = require("pack")

-- lazy.nvim, as a single item until every plugin has moved to lua/pack/.
-- The performance settings keep lazy.nvim from hiding plugins added by vim.pack.
pack.load("lazy.nvim", function()
  local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
  if not vim.uv.fs_stat(lazypath) then
    vim.fn.system({
      "git",
      "clone",
      "--filter=blob:none",
      "https://github.com/folke/lazy.nvim.git",
      "--branch=stable",
      lazypath,
    })
  end
  vim.opt.rtp:prepend(lazypath)
  require("lazy").setup("plugins", {
    performance = {
      reset_packpath = false,
      rtp = { reset = false },
    },
  })
end)

pack.load_all()
