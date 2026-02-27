local M = {}

-- Default configuration
local default_config = {
  enabled = true,
  delay_ms = 200,
  format = "${author} • ${date_relative} • ${summary}",
  prefix = "  ",
  max_length = 80,
  highlight = "Comment",
  show_in_non_git = false,
  date_format = "relative", -- "relative" or "absolute"
}

-- Module state
M.config = {}
M.enabled = true
M.ns_id = vim.api.nvim_create_namespace("git-line-blame")
M.current_line = -1
M.current_buf = -1
M.timer = nil

-- Load other modules
local blame = require("git-line-blame.blame")
local display = require("git-line-blame.display")
local utils = require("git-line-blame.utils")

-- Setup function
function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", default_config, opts or {})
  
  if M.config.enabled then
    M.enable()
  end
end

-- Enable the plugin
function M.enable()
  M.enabled = true
  M.setup_autocmds()
  utils.log("git-line-blame enabled")
end

-- Disable the plugin
function M.disable()
  M.enabled = false
  M.clear_virtual_text()
  if M.timer then
    M.timer:stop()
    M.timer = nil
  end
  utils.log("git-line-blame disabled")
end

-- Toggle the plugin
function M.toggle()
  if M.enabled then
    M.disable()
  else
    M.enable()
  end
end

-- Clear virtual text from current buffer
function M.clear_virtual_text()
  local buf = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_clear_namespace(buf, M.ns_id, 0, -1)
end

-- Update blame for current line
function M.update_blame()
  if not M.enabled then
    return
  end
  
  local buf = vim.api.nvim_get_current_buf()
  local line = vim.api.nvim_win_get_cursor(0)[1]
  
  -- Skip if same line in same buffer
  if M.current_line == line and M.current_buf == buf then
    return
  end
  
  M.current_line = line
  M.current_buf = buf
  
  -- Clear previous virtual text
  M.clear_virtual_text()
  
  -- Check if buffer is in a git repo
  local filepath = vim.api.nvim_buf_get_name(buf)
  if filepath == "" then
    return
  end
  
  if not utils.is_git_repo(filepath) then
    if M.config.show_in_non_git then
      display.show_message(buf, line, "Not in git repo", M.ns_id, M.config)
    end
    return
  end
  
  -- Get blame info asynchronously
  blame.get_blame_for_line(filepath, line, function(blame_info)
    -- Verify we're still on the same line
    local current_line = vim.api.nvim_win_get_cursor(0)[1]
    if current_line ~= line then
      return
    end
    
    if blame_info then
      display.show_blame(buf, line, blame_info, M.ns_id, M.config)
    end
  end)
end

-- Setup autocmds
function M.setup_autocmds()
  local group = vim.api.nvim_create_augroup("GitLineBlame", { clear = true })
  
  -- Update on cursor hold (after delay)
  vim.api.nvim_create_autocmd("CursorHold", {
    group = group,
    callback = function()
      M.update_blame()
    end,
  })
  
  -- Update on cursor movement (debounced)
  vim.api.nvim_create_autocmd("CursorMoved", {
    group = group,
    callback = function()
      -- Cancel existing timer
      if M.timer then
        M.timer:stop()
      end
      
      -- Create new timer
      M.timer = vim.defer_fn(function()
        M.update_blame()
      end, M.config.delay_ms)
    end,
  })
  
  -- Clear on insert mode
  vim.api.nvim_create_autocmd("InsertEnter", {
    group = group,
    callback = function()
      M.clear_virtual_text()
    end,
  })
  
  -- Update on buffer enter
  vim.api.nvim_create_autocmd("BufEnter", {
    group = group,
    callback = function()
      M.current_line = -1 -- Force update
      vim.defer_fn(function()
        M.update_blame()
      end, 50)
    end,
  })
end

-- Public API
M.get_current_blame = function()
  return blame.get_cached_blame(M.current_buf, M.current_line)
end

M.refresh = function()
  blame.clear_cache()
  M.current_line = -1
  M.update_blame()
end

return M
