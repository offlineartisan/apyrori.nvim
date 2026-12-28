
local util = {}

local byte = string.byte
local find = string.find
local sub = string.sub

---
---@param sep string : Optional string separator. Default ":"
---@param max_count number
---@return table
function util.string_split(self, sep, max_count)
  sep = sep or ":"

  local fields = {}
  if #sep == 1 and sep ~= "%" and sep ~= "]" and sep ~= "^" and sep ~= "-" then
    if max_count ~= nil and max_count <= 0 then
      return fields
    end

    local sep_byte = byte(sep, 1)
    local len = #self
    local pos = 1
    local n = 0

    while pos <= len do
      while pos <= len and byte(self, pos) == sep_byte do
        pos = pos + 1
      end
      if pos > len then
        break
      end

      local next_sep = find(self, sep, pos, true)
      n = n + 1
      if next_sep then
        fields[n] = sub(self, pos, next_sep - 1)
        pos = next_sep + 1
      else
        fields[n] = sub(self, pos, len)
        break
      end

      if max_count and n >= max_count then
        break
      end
    end

    return fields
  end

  local pattern = string.format("([^%s]+)", sep)

  self:gsub(pattern, function(c) fields[#fields+1] = c end, max_count)

  return fields
end

return util
