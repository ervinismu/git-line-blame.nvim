# Contributing to git-line-blame.nvim

Thank you for your interest in contributing! This document provides guidelines and information for contributors.

## Getting Started

### Prerequisites
- Neovim >= 0.7.0
- Git
- Basic knowledge of Lua
- Familiarity with Neovim plugin development

### Setting Up Development Environment

1. Fork and clone the repository:
```bash
git clone https://github.com/your-username/git-line-blame.nvim.git
cd git-line-blame.nvim
```

2. Create a test Neovim configuration:
```bash
mkdir -p ~/.config/nvim-test
```

3. Create a minimal init.lua for testing:
```lua
-- ~/.config/nvim-test/init.lua
vim.opt.runtimepath:append("~/path/to/git-line-blame.nvim")

require("git-line-blame").setup({
  debug = {
    enabled = true,
  }
})
```

4. Run Neovim with test config:
```bash
nvim -u ~/.config/nvim-test/init.lua
```

## Development Workflow

### Making Changes

1. Create a new branch:
```bash
git checkout -b feature/your-feature-name
```

2. Make your changes in the appropriate files:
   - `lua/git-line-blame/` - Core plugin code
   - `plugin/` - Plugin initialization
   - `examples/` - Example configurations
   - Documentation (README, ARCHITECTURE, etc.)

3. Test your changes thoroughly:
   - Test in different git repositories
   - Test with uncommitted changes
   - Test performance with large files
   - Test edge cases

4. Update documentation:
   - Update README.md if adding features
   - Update CHANGELOG.md with your changes
   - Add examples if relevant

### Code Style

- Use 2 spaces for indentation
- Follow Lua naming conventions:
  - `snake_case` for functions and variables
  - `PascalCase` for modules/classes
- Add comments for complex logic
- Keep functions focused and small

#### Example:
```lua
-- Good
local function parse_blame_output(output, line_number)
  -- Parse git blame porcelain format
  local lines = vim.split(output, "\n")
  -- ...
end

-- Avoid
local function doEverything(x, y, z)
  -- 200 lines of mixed concerns...
end
```

### Commit Messages

Follow conventional commits format:

```
type(scope): brief description

Longer description if needed

- Bullet points for details
- Multiple lines OK
```

Types:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `refactor`: Code refactoring
- `perf`: Performance improvement
- `test`: Adding tests
- `chore`: Maintenance tasks

Examples:
```
feat(display): add floating window mode

Implement floating window display as alternative to virtual text.
Includes configuration options and keybindings.

fix(blame): handle files with spaces in path

Properly escape file paths when calling git blame.

docs: update installation instructions for lazy.nvim
```

## Areas for Contribution

### High Priority
- [ ] Floating window display mode
- [ ] Vim support (VimScript compatibility)
- [ ] Unit tests
- [ ] Performance benchmarks
- [ ] Better error handling

### Medium Priority
- [ ] Statusline integration
- [ ] Heat map (age-based coloring)
- [ ] Telescope integration
- [ ] Navigation between commits
- [ ] GitHub/GitLab URL support

### Low Priority / Nice to Have
- [ ] More template variables
- [ ] Custom date formatters
- [ ] Sign column indicators
- [ ] Commit diff popup
- [ ] Integration with more git plugins

### Documentation
- [ ] Video tutorial
- [ ] More examples
- [ ] Troubleshooting guide
- [ ] FAQ section

## Testing

### Manual Testing Checklist

Before submitting a PR, test:

- [ ] Works in git repository
- [ ] Shows "Uncommitted changes" for modified lines
- [ ] Handles files not tracked by git
- [ ] Works in non-git directories (with appropriate config)
- [ ] Toggle/Enable/Disable commands work
- [ ] Refresh command works
- [ ] Virtual text clears on insert mode
- [ ] No errors in `:messages`
- [ ] No performance issues with large files
- [ ] Config options work as expected

### Test Repository Setup

Create a test git repo with various scenarios:
```bash
mkdir ~/test-git-blame
cd ~/test-git-blame
git init
echo "line 1" > test.txt
git add test.txt
git commit -m "Initial commit"
echo "line 2" >> test.txt
git commit -am "Add line 2"
echo "line 3" >> test.txt  # Uncommitted
```

## Submitting Changes

### Pull Request Process

1. Update CHANGELOG.md:
```markdown
## [Unreleased]

### Added
- Your new feature

### Fixed
- Your bug fix
```

2. Push your branch:
```bash
git push origin feature/your-feature-name
```

3. Create a Pull Request on GitHub:
   - Clear title describing the change
   - Reference any related issues
   - Describe what was changed and why
   - Include screenshots if UI changes
   - List any breaking changes

4. Respond to review feedback:
   - Make requested changes
   - Push new commits
   - Re-request review

### PR Template

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Testing
- [ ] Tested in git repository
- [ ] Tested with uncommitted changes
- [ ] Tested configuration options
- [ ] No errors in :messages

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-reviewed code
- [ ] Commented complex code
- [ ] Updated documentation
- [ ] Updated CHANGELOG.md
```

## Questions?

- Open an issue for questions
- Check existing issues first
- Be respectful and constructive

## Recognition

Contributors will be:
- Listed in README.md
- Mentioned in release notes
- Part of the project history

Thank you for contributing! 🎉
