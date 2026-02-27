# Quick Start Guide

Get git-line-blame.nvim up and running in 5 minutes!

## Installation

### Option 1: lazy.nvim (Recommended)

Add to your `~/.config/nvim/lua/plugins/git-line-blame.lua`:

```lua
return {
  "your-username/git-line-blame.nvim",
  config = function()
    require("git-line-blame").setup()
  end
}
```

Or inline in your lazy.nvim setup:

```lua
require("lazy").setup({
  {
    "your-username/git-line-blame.nvim",
    config = function()
      require("git-line-blame").setup()
    end
  },
  -- ... other plugins
})
```

### Option 2: packer.nvim

Add to your `~/.config/nvim/lua/plugins.lua`:

```lua
use {
  "your-username/git-line-blame.nvim",
  config = function()
    require("git-line-blame").setup()
  end
}
```

### Option 3: Manual

```bash
# Clone to your Neovim plugins directory
cd ~/.local/share/nvim/site/pack/plugins/start/
git clone https://github.com/your-username/git-line-blame.nvim.git

# Add to your init.lua
lua require("git-line-blame").setup()
```

## Basic Usage

After installation, the plugin works automatically! Just open a file in a git repository:

```bash
cd your-git-project
nvim src/main.lua
```

Move your cursor to any line and wait 200ms (default delay). You'll see blame info appear at the end of the line.

## Common Configurations

### GitLens Style (Minimal)

```lua
require("git-line-blame").setup({
  format = "${author}, ${date_relative}",
  prefix = "   ",
})
```

### Detailed View

```lua
require("git-line-blame").setup({
  format = "${hash_short} • ${author} • ${date_absolute} • ${summary}",
  max_length = 100,
})
```

### Start Disabled (Toggle Manually)

```lua
require("git-line-blame").setup({
  enabled = false,
})

-- Add keymap
vim.keymap.set('n', '<leader>gb', '<cmd>GitLineBlameToggle<cr>')
```

## Commands

Try these commands:

```vim
:GitLineBlameToggle    " Toggle on/off
:GitLineBlameEnable    " Enable
:GitLineBlameDisable   " Disable  
:GitLineBlameRefresh   " Clear cache and refresh
```

## Keymaps

Add to your config:

```lua
-- Toggle blame
vim.keymap.set('n', '<leader>gb', '<cmd>GitLineBlameToggle<cr>')

-- Show full blame info
vim.keymap.set('n', '<leader>gB', function()
  local blame = require("git-line-blame").get_current_blame()
  if blame then
    print(vim.inspect(blame))
  end
end)
```

## Testing It Works

1. Open a file in a git repository:
```bash
cd ~/your-git-project
nvim README.md
```

2. Move cursor to a line with commits
3. Wait ~200ms
4. You should see blame info at end of line!

Example output:
```
# My Project                   John Doe • 2 days ago • Initial commit
```

## Troubleshooting

### Nothing appears?

Check if you're in a git repo:
```vim
:!git status
```

Enable non-git buffer messages:
```lua
require("git-line-blame").setup({
  show_in_non_git = true,
})
```

### Virtual text not visible?

Try a different highlight:
```lua
require("git-line-blame").setup({
  highlight = "Normal",
})
```

### Too slow?

Increase delay:
```lua
require("git-line-blame").setup({
  delay_ms = 500,
})
```

### Want to disable temporarily?

```vim
:GitLineBlameDisable
```

## Next Steps

- Check out [examples/config.lua](examples/config.lua) for more configurations
- Read the full [README.md](README.md) for all features
- See [ARCHITECTURE.md](ARCHITECTURE.md) to understand how it works
- Contribute via [CONTRIBUTING.md](CONTRIBUTING.md)

## Example Full Config

Here's a complete example config:

```lua
-- In your init.lua or lazy.nvim config
return {
  "your-username/git-line-blame.nvim",
  config = function()
    -- Setup plugin
    require("git-line-blame").setup({
      enabled = true,
      delay_ms = 300,
      format = "${author} • ${date_relative} • ${summary}",
      prefix = "  ",
      max_length = 80,
      highlight = "Comment",
    })
    
    -- Add keymaps
    vim.keymap.set('n', '<leader>gb', '<cmd>GitLineBlameToggle<cr>', 
      { desc = 'Toggle git blame' })
    
    vim.keymap.set('n', '<leader>gB', function()
      local blame = require("git-line-blame").get_current_blame()
      if blame then
        vim.notify(string.format(
          "Author: %s\nDate: %s\nMessage: %s",
          blame.author,
          os.date("%Y-%m-%d", blame.author_time),
          blame.summary
        ))
      end
    end, { desc = 'Show full blame' })
  end
}
```

That's it! You're ready to go. Happy coding! 🚀
