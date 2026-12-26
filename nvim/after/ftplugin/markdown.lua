-- print("ft mark") -- TODO: why two times for one open? see https://github.com/folke/lazy.nvim/issues/573 for more.

-- <leader>nw: append the next 7 days as `- [ ] YYYY-MM-DD Ddd` items,
-- continuing from the last dated checkbox line in the buffer.
local DAYS = { "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat" }
-- local PATTERN = "^(%s*)%- %[.%] (%d%d%d%d)%-(%d%d)%-(%d%d)"
local PATTERN = "^(%s*)#%s+(%d%d%d%d)%-(%d%d)%-(%d%d)"

local function add_next_week()
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local lnum, indent, y, m, d
  for i = #lines, 1, -1 do
    indent, y, m, d = lines[i]:match(PATTERN)
    if y then
      lnum = i
      break
    end
  end

  local base
  if lnum then
    base = os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 12 })
  else
    -- no dated item yet: start from today at the cursor
    lnum, indent = vim.fn.line("."), ""
    local now = os.date("*t")
    base = os.time({ year = now.year, month = now.month, day = now.day - 1, hour = 12 })
  end

  local new = {}
  for k = 1, 7 do
    local t = os.date("*t", base + k * 86400) -- noon base keeps DST shifts harmless
    new[k] = string.format("%s# %04d-%02d-%02d %s", indent, t.year, t.month, t.day, DAYS[t.wday])
  end
  vim.api.nvim_buf_set_lines(0, lnum, lnum, false, new)
end

vim.keymap.set("n", "<leader>nw", add_next_week, { buffer = true, desc = "Add next 7 dated todo items" })
