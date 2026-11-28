-- pack: load each plugin file in lua/pack/ on its own.
-- A file that errors is reported and skipped; the rest still load.
-- See what failed with  :lua =require("pack").failed
local M = { failed = {} }

function M.load(name, fn)
  local ok, err = pcall(fn)
  if not ok then
    table.insert(M.failed, name)
    vim.notify(("plugin %s failed to load: %s"):format(name, err), vim.log.levels.WARN)
  end
end

function M.load_all()
  local dir = vim.fn.stdpath("config") .. "/lua/pack"
  local names = {}
  for file, kind in vim.fs.dir(dir) do
    if kind == "file" and file:match("%.lua$") and file ~= "init.lua" then
      table.insert(names, file:sub(1, -5))
    end
  end
  table.sort(names)
  for _, name in ipairs(names) do
    M.load(name, function() require("pack." .. name) end)
  end
end

return M
