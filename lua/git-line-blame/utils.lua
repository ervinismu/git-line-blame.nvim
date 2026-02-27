local M = {}

-- Check if file is in a git repository
function M.is_git_repo(filepath)
  if filepath == "" then
    return false
  end
  
  local dir = vim.fn.fnamemodify(filepath, ":h")
  local git_dir = vim.fn.finddir(".git", dir .. ";")
  
  return git_dir ~= ""
end

-- Simple logging function
function M.log(msg, level)
  level = level or vim.log.levels.INFO
  vim.notify("[git-line-blame] " .. msg, level)
end

-- Debounce function
function M.debounce(fn, ms)
  local timer = vim.loop.new_timer()
  return function(...)
    local argv = {...}
    timer:start(ms, 0, function()
      timer:stop()
      vim.schedule_wrap(fn)(unpack(argv))
    end)
  end
end

return M
