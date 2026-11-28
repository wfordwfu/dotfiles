-- lualine: status line and window bars.
-- devicons supplies the icons (needs a Nerd Font in the terminal).
vim.pack.add({
  "https://github.com/nvim-tree/nvim-web-devicons",
  "https://github.com/nvim-lualine/lualine.nvim",
}, { load = true })

local function window_number()
  return vim.api.nvim_win_get_number(0)
end

require("lualine").setup({
  options = {
    icons_enabled = true,
    theme = "nord",
    component_separators = "|",
    section_separators = "",
    globalstatus = true,
  },
  sections = {
    lualine_a = { window_number },
    lualine_b = { "branch", "diagnostics" },
    lualine_c = { "mode" },
  },
  inactive_sections = {},
  winbar = {
    lualine_a = { window_number },
    lualine_c = {
      { "filename", file_status = true, newfile_status = false, path = 3 },
    },
  },
  inactive_winbar = {
    lualine_a = { window_number },
    lualine_c = {
      { "filename", file_status = true, newfile_status = false, path = 1 },
    },
  },
})
