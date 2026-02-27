-- git-line-blame.nvim
-- A Neovim plugin for showing git blame information for the current line

if vim.fn.has("nvim-0.7.0") == 0 then
  vim.api.nvim_err_writeln("git-line-blame.nvim requires Neovim >= 0.7.0")
  return
end

-- Prevent loading the plugin twice
if vim.g.loaded_git_line_blame then
  return
end
vim.g.loaded_git_line_blame = true

-- Setup default highlight groups
local function setup_highlights()
  vim.api.nvim_set_hl(0, "GitLineBlameUncommitted", { 
    link = "Comment",
    default = true 
  })
end

setup_highlights()

-- Create user commands
vim.api.nvim_create_user_command("GitLineBlameToggle", function()
  require("git-line-blame").toggle()
end, { desc = "Toggle git line blame" })

vim.api.nvim_create_user_command("GitLineBlameEnable", function()
  require("git-line-blame").enable()
end, { desc = "Enable git line blame" })

vim.api.nvim_create_user_command("GitLineBlameDisable", function()
  require("git-line-blame").disable()
end, { desc = "Disable git line blame" })

vim.api.nvim_create_user_command("GitLineBlameRefresh", function()
  require("git-line-blame").refresh()
end, { desc = "Refresh git line blame cache" })
