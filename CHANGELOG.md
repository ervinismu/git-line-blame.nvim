# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Planned Features
- Floating window display mode
- Statusline integration
- Color-code by commit age (heat map)
- Navigation between commits (previous/next)
- Integration with telescope/fzf
- Show commit diff in popup
- Support for GitHub/GitLab URLs
- Vim support (VimScript version)

## [0.1.0] - 2026-02-27

### Added
- Initial release
- Basic git blame for current line
- Virtual text display at end of line
- Async git blame execution with caching
- Configurable format with template variables
- Support for relative and absolute dates
- Debounced cursor movement updates
- User commands: Toggle, Enable, Disable, Refresh
- Handle uncommitted changes
- Auto-clear on insert mode

### Format Variables
- `${author}` - Author name
- `${author_mail}` - Full email
- `${email}` - Email username
- `${date_relative}` - Relative time (e.g., "2 days ago")
- `${date_absolute}` - Absolute date
- `${summary}` - Commit message
- `${hash}` - Full commit hash
- `${hash_short}` - Short hash (7 chars)

### Configuration Options
- `enabled` - Enable on startup
- `delay_ms` - Debounce delay
- `format` - Template string for blame text
- `prefix` - Text before blame info
- `max_length` - Maximum text length
- `highlight` - Highlight group
- `show_in_non_git` - Show in non-git buffers
- `date_format` - "relative" or "absolute"
