# git-line-blame.nvim

A lightweight Neovim plugin that shows git blame information for the current line, similar to GitLens in VSCode.

![Demo](https://via.placeholder.com/800x400?text=Demo+Screenshot)

## Features

- 🚀 **Minimal and Fast**: Shows blame info only for the current line
- 🎨 **Customizable Display**: Configure format, colors, and behavior
- ⚡ **Async Operations**: Non-blocking git blame execution
- 💾 **Smart Caching**: Caches blame data to minimize git calls
- 🎯 **Virtual Text**: Inline display at end of line (like GitLens)
- 🔧 **Configurable**: Simple Lua-based configuration

## Requirements

- Neovim >= 0.7.0
- Git installed and in PATH

## Installation

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  "your-username/git-line-blame.nvim",
  config = function()
    require("git-line-blame").setup()
  end
}
```

### Using [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use {
  "your-username/git-line-blame.nvim",
  config = function()
    require("git-line-blame").setup()
  end
}
```

### Using [vim-plug](https://github.com/junegunn/vim-plug)

```vim
Plug 'your-username/git-line-blame.nvim'

" In your init.vim or after/plugin/git-line-blame.lua
lua << EOF
require("git-line-blame").setup()
EOF
```

## Usage

### Quick Start

The plugin works out of the box with default settings. Just install and it will automatically show blame information for the current line.

### Commands

- `:GitLineBlameToggle` - Toggle the plugin on/off
- `:GitLineBlameEnable` - Enable the plugin
- `:GitLineBlameDisable` - Disable the plugin
- `:GitLineBlameRefresh` - Clear cache and refresh current line

### Default Keymaps

You can set up keymaps in your config:

```lua
vim.keymap.set('n', '<leader>gb', '<cmd>GitLineBlameToggle<cr>', { desc = 'Toggle git blame' })
```

## Configuration

### Default Configuration

```lua
require("git-line-blame").setup({
  -- Enable on startup
  enabled = true,
  
  -- Delay in milliseconds before showing blame (debounce)
  delay_ms = 200,
  
  -- Format string for blame text
  -- Available variables: ${author}, ${date_relative}, ${date_absolute}, 
  --                     ${summary}, ${hash}, ${hash_short}, ${email}
  format = "${author} • ${date_relative} • ${summary}",
  
  -- Text shown before blame info
  prefix = "  ",
  
  -- Maximum length of blame text (will truncate with ...)
  max_length = 80,
  
  -- Highlight group for blame text
  highlight = "Comment",
  
  -- Show message in non-git buffers
  show_in_non_git = false,
  
  -- Date format: "relative" (2 days ago) or "absolute" (2024-01-15)
  date_format = "relative",
})
```

### Customization Examples

#### Minimal Setup (GitLens style)

```lua
require("git-line-blame").setup({
  format = "${author}, ${date_relative}",
  prefix = "   ",
  delay_ms = 300,
})
```

#### Show Full Commit Info

```lua
require("git-line-blame").setup({
  format = "${hash_short} - ${author} (${date_absolute}): ${summary}",
  max_length = 120,
})
```

#### Custom Highlight

```lua
-- Define custom highlight
vim.api.nvim_set_hl(0, "MyGitBlame", { 
  fg = "#7aa2f7", 
  italic = true 
})

require("git-line-blame").setup({
  highlight = "MyGitBlame",
})
```

#### Slow Network/Large Repos

```lua
require("git-line-blame").setup({
  delay_ms = 500,  -- Longer debounce
})
```

## Format Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `${author}` | Author name | John Doe |
| `${author_mail}` | Full email | <john@example.com> |
| `${email}` | Email username | john |
| `${date_relative}` | Relative time | 2 days ago |
| `${date_absolute}` | Absolute date | 2024-01-15 14:30 |
| `${date}` | Based on config | (follows date_format setting) |
| `${summary}` | Commit message | Fix bug in parser |
| `${hash}` | Full commit hash | abc123def456... |
| `${hash_short}` | Short hash (7 chars) | abc123d |

## API

You can access the plugin's API programmatically:

```lua
local git_blame = require("git-line-blame")

-- Toggle
git_blame.toggle()

-- Enable/Disable
git_blame.enable()
git_blame.disable()

-- Get current blame info
local blame = git_blame.get_current_blame()
if blame then
  print(blame.author, blame.summary)
end

-- Refresh
git_blame.refresh()
```

## Performance

The plugin is designed to be lightweight and non-intrusive:

- Only runs `git blame` for the current line (not entire file)
- Caches results to avoid repeated git calls
- Async execution prevents UI blocking
- Debouncing reduces unnecessary updates on rapid cursor movement
- Clears virtual text on insert mode to avoid clutter

## Troubleshooting

### Blame not showing

1. Ensure you're in a git repository: `:!git status`
2. Check if file is tracked: `:!git ls-files %`
3. Enable debug notifications: `set_show_in_non_git = true`

### Performance issues

- Increase `delay_ms` to reduce frequency of git calls
- Check if git is slow: `:!git blame % | head`

### Virtual text not visible

- Check your color scheme supports the highlight group
- Try a different highlight group: `highlight = "Normal"`

## Similar Plugins

- [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) - Git signs in the sign column
- [vim-fugitive](https://github.com/tpope/vim-fugitive) - Git wrapper with :Git blame
- [blamer.nvim](https://github.com/APZelos/blamer.nvim) - Another git blame plugin

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License - see LICENSE file for details

## Roadmap

- [ ] Floating window display mode
- [ ] Statusline integration
- [ ] Color-code by commit age (heat map)
- [ ] Navigation between commits
- [ ] Integration with telescope/fzf
- [ ] Show commit diff in popup
- [ ] Support for GitHub/GitLab URLs
- [ ] Vim support (VimScript version)

## Acknowledgments

Inspired by GitLens for VSCode and various Neovim git plugins.
