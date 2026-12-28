local ffi = require "ffi"

ffi.cdef [[
  uint32_t apyrori_rattle_field4_base(
      const uint8_t *s_ptr, size_t s_len, uint8_t sep, size_t *out_span_ptr, size_t out_span_len);
  uint32_t apyrori_rattle_field4_opt(
      const uint8_t *s_ptr, size_t s_len, uint8_t sep, size_t *out_span_ptr, size_t out_span_len);
]]

local so_path = arg[1] or "rattle_opt/build/libapyrori_rattle.so"
local lib = ffi.load(so_path)

local cases = {
  "src/app.py:42:1:from pkg.sub import Foo",
  "src/app.py:42:1:import os  # note: trailing colon",
  "src/app.py:42:1",
  "",
  "::a::b::c::d:e",
  "::::a:b:c:d",
  "a:b:c:d",
  "a:b:c:",
  "no_colons_here",
}

local sb = ffi.new("size_t[2]")
local so = ffi.new("size_t[2]")

local function upstream_field4(s)
  local fields = {}
  s:gsub("([^:]+)", function(c) fields[#fields + 1] = c end, 4)
  return fields[4]
end

for _, s in ipairs(cases) do
  local p = ffi.cast("const uint8_t*", s)
  local rb = lib.apyrori_rattle_field4_base(p, #s, 58, sb, 2)
  local ro = lib.apyrori_rattle_field4_opt(p, #s, 58, so, 2)
  assert(rb == ro, "found mismatch on " .. s)
  if rb == 1 then
    assert(sb[0] == so[0] and sb[1] == so[1], "span mismatch on " .. s)
    local got = string.sub(s, tonumber(so[0]) + 1, tonumber(so[1]))
    assert(got == upstream_field4(s), string.format("upstream mismatch on %q: got=%q exp=%q", s, got, tostring(upstream_field4(s))))
  else
    assert(upstream_field4(s) == nil, "expected nil on " .. s)
  end
end
print("FFI PARITY PASS: apyrori upstream == rattle-base == rattle-opt on all cases")
