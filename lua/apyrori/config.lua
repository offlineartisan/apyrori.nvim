local config = {}

config._saved = {}
config._current = 'rg'

function config.new(name, values, set_default)
  config._saved[name] = {
    command=values.command,
    args=values.args,
    parser=values.parser,
  }

  if set_default then
    config.set_default(name)
  end
end

function config.get_default()
  return config._saved[config._current]
end

function config.set_default(name)
  config._current = name
end


local byte = string.byte
local find = string.find
local sub = string.sub

local function extract_fourth_colon_field(line)
  local len = #line
  local pos = 1

  for _ = 1, 3 do
    while pos <= len and byte(line, pos) == 58 do
      pos = pos + 1
    end
    if pos > len then
      return nil
    end

    local next_sep = find(line, ":", pos, true)
    if not next_sep then
      return nil
    end
    pos = next_sep + 1
  end

  while pos <= len and byte(line, pos) == 58 do
    pos = pos + 1
  end
  if pos > len then
    return nil
  end

  local next_sep = find(line, ":", pos, true)
  if next_sep then
    return sub(line, pos, next_sep - 1)
  end
  return sub(line, pos, len)
end

-- Add & set default rg code
config.new(
  'rg',
  {
    command ='rg',

    args    = function(text)
      return {"--vimgrep", "--type", "py", "-w", string.format("import %s", text)}
    end,

    parser  = function(results)
      local counts = {}

      for _, result in ipairs(results) do
        local value = extract_fourth_colon_field(result)

        if value ~= nil then
          counts[value] = (counts[value] or 0) + 1
        end
      end

      return counts
    end
  },
  true
)

return config
