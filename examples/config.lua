-- Example configurations for git-line-blame.nvim
-- Copy the one you like to your init.lua or config file

-- ============================================
-- EXAMPLE 1: Minimal GitLens-style
-- ============================================
require("git-line-blame").setup({
  format = "${author}, ${date_relative}",
  prefix = "   ",
  delay_ms = 300,
})

-- ============================================
-- EXAMPLE 2: Detailed Information
-- ============================================
require("git-line-blame").setup({
  format = "${hash_short} • ${author} • ${date_absolute} • ${summary}",
  max_length = 120,
  delay_ms = 200,
})

-- ============================================
-- EXAMPLE 3: Custom Colors
-- ============================================
-- First, define your custom highlight groups
vim.api.nvim_set_hl(0, "GitBlameNormal", { 
  fg = "#7aa2f7", 
  italic = true 
})

vim.api.nvim_set_hl(0, "GitBlameUncommitted", { 
  fg = "#ff9e64", 
  italic = true,
  bold = true,
})

require("git-line-blame").setup({
  highlight = "GitBlameNormal",
  format = "${author} • ${date_relative}",
})

-- ============================================
-- EXAMPLE 4: Large Repository Optimized
-- ============================================
require("git-line-blame").setup({
  delay_ms = 500,  -- Longer delay for slower git operations
  max_length = 60, -- Shorter text
  format = "${author} (${date_relative})",
})

-- ============================================
-- EXAMPLE 5: With Keymaps
-- ============================================
require("git-line-blame").setup({
  enabled = false,  -- Start disabled, toggle manually
  format = "${author} • ${date_relative} • ${summary}",
})

-- Set up keymaps
vim.keymap.set('n', '<leader>gb', '<cmd>GitLineBlameToggle<cr>', 
  { desc = 'Toggle git blame', noremap = true, silent = true })

vim.keymap.set('n', '<leader>gB', function()
  local blame = require("git-line-blame").get_current_blame()
  if blame then
    print(string.format(
      "Commit: %s\nAuthor: %s <%s>\nDate: %s\nMessage: %s",
      blame.hash_short or blame.hash:sub(1,7),
      blame.author,
      blame.author_mail,
      os.date("%Y-%m-%d %H:%M", blame.author_time),
      blame.summary
    ))
  else
    print("No blame information available")
  end
end, { desc = 'Show full blame info', noremap = true, silent = true })

-- ============================================
-- EXAMPLE 6: Different Formats for Different Users
-- ============================================
local function get_author_format()
  -- You could customize based on user, project, etc.
  local git_user = vim.fn.system("git config user.name"):gsub("\n", "")
  
  -- Shorter format for your own commits
  return {
    format = "${date_relative} • ${summary}",
    highlight = "GitBlameNormal",
  }
end

require("git-line-blame").setup(get_author_format())

-- ============================================
-- EXAMPLE 7: Lazy.nvim Integration
-- ============================================
-- Add this to your lazy.nvim plugins
{
  "your-username/git-line-blame.nvim",
  event = "VeryLazy",  -- Load on demand
  config = function()
    require("git-line-blame").setup({
      format = "${author} • ${date_relative}",
      delay_ms = 300,
    })
    
    -- Optional keymaps
    vim.keymap.set('n', '<leader>gb', '<cmd>GitLineBlameToggle<cr>')
  end
}

-- ============================================
-- EXAMPLE 8: Only Show Author and Time
-- ============================================
require("git-line-blame").setup({
  format = "${author} (${date_relative})",
  prefix = "  ",
  max_length = 50,
})

-- ============================================
-- EXAMPLE 9: Show Hash for Easy Copy
-- ============================================
require("git-line-blame").setup({
  format = "${hash_short} - ${summary}",
  prefix = "  git: ",
})

-- Optional: Add keymap to copy hash
vim.keymap.set('n', '<leader>gy', function()
  local blame = require("git-line-blame").get_current_blame()
  if blame and blame.hash then
    vim.fn.setreg('+', blame.hash)
    print("Copied commit hash: " .. blame.hash:sub(1,7))
  end
end, { desc = 'Copy commit hash' })
