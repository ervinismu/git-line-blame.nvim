local M = {}

-- Format relative time
local function format_relative_time(timestamp)
  local now = os.time()
  local diff = now - timestamp
  
  if diff < 60 then
    return "just now"
  elseif diff < 3600 then
    local mins = math.floor(diff / 60)
    return mins == 1 and "1 minute ago" or mins .. " minutes ago"
  elseif diff < 86400 then
    local hours = math.floor(diff / 3600)
    return hours == 1 and "1 hour ago" or hours .. " hours ago"
  elseif diff < 604800 then
    local days = math.floor(diff / 86400)
    return days == 1 and "1 day ago" or days .. " days ago"
  elseif diff < 2592000 then
    local weeks = math.floor(diff / 604800)
    return weeks == 1 and "1 week ago" or weeks .. " weeks ago"
  elseif diff < 31536000 then
    local months = math.floor(diff / 2592000)
    return months == 1 and "1 month ago" or months .. " months ago"
  else
    local years = math.floor(diff / 31536000)
    return years == 1 and "1 year ago" or years .. " years ago"
  end
end

-- Format absolute time
local function format_absolute_time(timestamp)
  return os.date("%Y-%m-%d %H:%M", timestamp)
end

-- Format blame info according to template
local function format_blame_text(blame_info, config)
  if blame_info.is_uncommitted then
    return "Uncommitted changes"
  end
  
  -- Prepare variables for template
  local vars = {
    author = blame_info.author,
    author_mail = blame_info.author_mail,
    email = blame_info.author_mail:match("<(.-)@") or "",
    hash = blame_info.hash,
    hash_short = blame_info.hash:sub(1, 7),
    summary = blame_info.summary,
    date = config.date_format == "relative" 
      and format_relative_time(blame_info.author_time)
      or format_absolute_time(blame_info.author_time),
    date_relative = format_relative_time(blame_info.author_time),
    date_absolute = format_absolute_time(blame_info.author_time),
  }
  
  -- Replace template variables
  local text = config.format
  for key, value in pairs(vars) do
    text = text:gsub("%${" .. key .. "}", value)
  end
  
  -- Truncate if too long
  if #text > config.max_length then
    text = text:sub(1, config.max_length - 3) .. "..."
  end
  
  return text
end

-- Show blame info as virtual text
function M.show_blame(buf, line, blame_info, ns_id, config)
  local text = format_blame_text(blame_info, config)
  local full_text = config.prefix .. text
  
  -- Determine highlight group
  local hl_group = config.highlight
  if blame_info.is_uncommitted then
    hl_group = "GitLineBlameUncommitted"
  end
  
  -- Set virtual text
  vim.api.nvim_buf_set_extmark(buf, ns_id, line - 1, 0, {
    virt_text = { { full_text, hl_group } },
    virt_text_pos = "eol",
    priority = 100,
  })
end

-- Show a simple message
function M.show_message(buf, line, message, ns_id, config)
  local full_text = config.prefix .. message
  
  vim.api.nvim_buf_set_extmark(buf, ns_id, line - 1, 0, {
    virt_text = { { full_text, config.highlight } },
    virt_text_pos = "eol",
    priority = 100,
  })
end

return M
