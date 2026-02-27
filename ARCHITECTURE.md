# Architecture Overview

This document explains the internal architecture of git-line-blame.nvim.

## Project Structure

```
git-line-blame.nvim/
├── lua/
│   └── git-line-blame/
│       ├── init.lua       # Main entry point and API
│       ├── blame.lua      # Git blame execution and caching
│       ├── display.lua    # Virtual text formatting and display
│       └── utils.lua      # Helper functions
├── plugin/
│   └── git-line-blame.lua # Plugin initialization and commands
├── examples/
│   └── config.lua         # Example configurations
├── README.md
├── CHANGELOG.md
└── LICENSE
```

## Module Breakdown

### 1. init.lua (Main Module)

**Responsibilities:**
- Plugin setup and configuration
- Event handling (autocmds)
- State management
- Public API

**Key Functions:**
- `setup(opts)` - Initialize plugin with config
- `enable()` / `disable()` - Control plugin state
- `toggle()` - Toggle plugin on/off
- `update_blame()` - Trigger blame update for current line
- `setup_autocmds()` - Register event handlers

**State Variables:**
- `config` - Merged user configuration
- `enabled` - Plugin enabled state
- `ns_id` - Namespace ID for virtual text
- `current_line` - Last processed line number
- `current_buf` - Last processed buffer
- `timer` - Debounce timer

### 2. blame.lua (Git Integration)

**Responsibilities:**
- Execute git blame commands
- Parse git blame output
- Cache blame results

**Key Functions:**
- `get_blame_for_line(filepath, line_number, callback)` - Async git blame
- `parse_blame_output(output, line_number)` - Parse porcelain format
- `clear_cache(filepath)` - Invalidate cache
- `get_cached_blame(buf, line)` - Retrieve cached data

**Data Structure:**
```lua
blame_info = {
  hash = "abc123...",
  author = "John Doe",
  author_mail = "<john@example.com>",
  author_time = 1234567890,
  committer = "Jane Smith",
  committer_time = 1234567890,
  summary = "Fix bug in parser",
  filename = "src/main.lua",
  is_uncommitted = false,
}
```

**Cache Structure:**
```lua
cache = {
  [filepath] = {
    [line_number] = blame_info,
    ...
  },
  ...
}
```

### 3. display.lua (Display Layer)

**Responsibilities:**
- Format blame info using templates
- Render virtual text
- Handle time formatting

**Key Functions:**
- `show_blame(buf, line, blame_info, ns_id, config)` - Display blame
- `format_blame_text(blame_info, config)` - Apply template
- `format_relative_time(timestamp)` - Convert to "X ago"
- `format_absolute_time(timestamp)` - Convert to date string

**Template Variables:**
All `${variable}` placeholders are replaced with actual values.

### 4. utils.lua (Utilities)

**Responsibilities:**
- Git repository detection
- Logging
- Helper functions

**Key Functions:**
- `is_git_repo(filepath)` - Check if file is in git repo
- `log(msg, level)` - Simple logging
- `debounce(fn, ms)` - Debounce utility (future use)

## Data Flow

```
1. User moves cursor
   ↓
2. CursorMoved autocmd fires
   ↓
3. Debounce timer starts (delay_ms)
   ↓
4. Timer expires → update_blame()
   ↓
5. Check if same line/buffer (skip if yes)
   ↓
6. Clear previous virtual text
   ↓
7. Check if in git repo (skip if no)
   ↓
8. Call blame.get_blame_for_line()
   ↓
9. Check cache (return cached if available)
   ↓
10. Execute git blame asynchronously
   ↓
11. Parse output → blame_info
   ↓
12. Cache result
   ↓
13. Call display.show_blame()
   ↓
14. Format text with template
   ↓
15. Set virtual text extmark
```

## Performance Optimizations

### 1. Caching
- Per-file, per-line caching
- Cache persists until file changes
- Reduces git calls dramatically

### 2. Debouncing
- Timer-based debounce on cursor movement
- Prevents excessive updates during rapid movement
- Default 200ms delay

### 3. Async Execution
- `vim.fn.jobstart()` for non-blocking git calls
- Results processed with `vim.schedule()`
- UI remains responsive

### 4. Minimal Git Calls
- Only blame current line (`-L line,line`)
- Porcelain format for easy parsing
- Single line means fast git execution

### 5. Smart Update Logic
- Skip if same line in same buffer
- Clear virtual text on insert mode
- Only run in git repositories

## Event Handling

### Autocmds

1. **CursorMoved**
   - Triggered on every cursor movement
   - Starts debounce timer
   - Cancels previous timer

2. **CursorHold**
   - Triggered after cursor stops
   - Immediate update (no debounce)

3. **InsertEnter**
   - Clear virtual text
   - Keeps edit area clean

4. **BufEnter**
   - Reset state
   - Delayed update (50ms)

## Extension Points

### Adding New Display Modes

1. Create new display function in `display.lua`
2. Add mode to config
3. Call from `init.update_blame()`

### Adding New Template Variables

1. Add variable to `format_blame_text()` in `display.lua`
2. Document in README
3. Add example to config

### Adding New Features

1. Create new module in `lua/git-line-blame/`
2. Import in `init.lua`
3. Integrate into data flow
4. Update README and CHANGELOG

## Git Blame Output Format

We use `git blame --line-porcelain` which outputs:

```
<hash> <original-line> <final-line> <num-lines>
author <author-name>
author-mail <author-email>
author-time <timestamp>
author-tz <timezone>
committer <committer-name>
committer-mail <committer-email>
committer-time <timestamp>
committer-tz <timezone>
summary <commit-message>
filename <file>
	<actual line content>
```

We parse this to extract the needed information.

## Future Architecture Considerations

### Planned Extensions

1. **Floating Window Mode**
   - New display module
   - Popup window with full info
   - Scrollable content

2. **Statusline Integration**
   - Export statusline function
   - Format for minimal display
   - Update on timer

3. **Navigation**
   - Track commit history for file
   - Previous/next commit navigation
   - Jump to commit in fugitive

4. **Heat Map**
   - Age-based highlighting
   - Color gradient by commit age
   - Sign column indicators

## Testing Strategy

### Manual Testing
- Test in different git repos
- Test with uncommitted changes
- Test performance with large files
- Test in non-git buffers

### Future Automated Testing
- Unit tests for parsing
- Integration tests with test repo
- Performance benchmarks
- Cache behavior tests
