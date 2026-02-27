local M = {}

-- Cache for blame data
-- Structure: cache[filepath] = { [line_number] = blame_info, ... }
M.cache = {}

-- Parse git blame porcelain output
local function parse_blame_output(output, line_number)
  local lines = vim.split(output, "\n")
  local blame_info = {
    hash = "",
    author = "",
    author_mail = "",
    author_time = 0,
    committer = "",
    committer_time = 0,
    summary = "",
    filename = "",
    is_uncommitted = false,
  }
  
  for _, line in ipairs(lines) do
    -- Parse the header line (hash original_line final_line num_lines)
    if not blame_info.hash or blame_info.hash == "" then
      local hash = line:match("^(%x+)")
      if hash then
        blame_info.hash = hash
        -- Check if uncommitted (all zeros)
        if hash:match("^0+$") then
          blame_info.is_uncommitted = true
        end
      end
    end
    
    -- Parse metadata
    if line:match("^author ") then
      blame_info.author = line:gsub("^author ", "")
    elseif line:match("^author%-mail ") then
      blame_info.author_mail = line:gsub("^author%-mail ", "")
    elseif line:match("^author%-time ") then
      blame_info.author_time = tonumber((line:gsub("^author%-time ", "")))
    elseif line:match("^committer ") then
      blame_info.committer = line:gsub("^committer ", "")
    elseif line:match("^committer%-time ") then
      blame_info.committer_time = tonumber((line:gsub("^committer%-time ", "")))
    elseif line:match("^summary ") then
      blame_info.summary = line:gsub("^summary ", "")
    elseif line:match("^filename ") then
      blame_info.filename = line:gsub("^filename ", "")
    end
  end
  
  return blame_info
end

-- Execute git blame for a specific line
function M.get_blame_for_line(filepath, line_number, callback)
  -- Check cache first
  if M.cache[filepath] and M.cache[filepath][line_number] then
    callback(M.cache[filepath][line_number])
    return
  end
  
  -- Build git blame command
  local cmd = string.format(
    "git -C %s blame --line-porcelain -L %d,%d -- %s",
    vim.fn.shellescape(vim.fn.fnamemodify(filepath, ":h")),
    line_number,
    line_number,
    vim.fn.shellescape(vim.fn.fnamemodify(filepath, ":t"))
  )
  
  -- Execute asynchronously
  vim.fn.jobstart(cmd, {
    stdout_buffered = true,
    on_stdout = function(_, data)
      if data and #data > 0 then
        local output = table.concat(data, "\n")
        local blame_info = parse_blame_output(output, line_number)
        
        -- Cache the result
        if not M.cache[filepath] then
          M.cache[filepath] = {}
        end
        M.cache[filepath][line_number] = blame_info
        
        -- Call callback
        vim.schedule(function()
          callback(blame_info)
        end)
      end
    end,
    on_stderr = function(_, data)
      if data and #data > 0 then
        local err = table.concat(data, "\n")
        if err:match("%S") then -- Not empty
          vim.schedule(function()
            callback(nil)
          end)
        end
      end
    end,
  })
end

-- Clear cache for a file or all files
function M.clear_cache(filepath)
  if filepath then
    M.cache[filepath] = nil
  else
    M.cache = {}
  end
end

-- Get cached blame info
function M.get_cached_blame(buf, line)
  local filepath = vim.api.nvim_buf_get_name(buf)
  if M.cache[filepath] and M.cache[filepath][line] then
    return M.cache[filepath][line]
  end
  return nil
end

return M
