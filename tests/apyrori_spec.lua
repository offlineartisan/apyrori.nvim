local config = require('apyrori.config')
local util = require('apyrori.util')
local eq = assert.are.same

describe('apyrori', function()
  describe('util.string_split', function()
    it('splits colon-delimited vimgrep lines with max_count', function()
      eq(
        { 'src/a.py', '12', '1', 'from pkg import Foo' },
        util.string_split('src/a.py:12:1:from pkg import Foo', ':', 4)
      )
      eq(
        { 'src/a.py', '12', '1', 'import os # note' },
        util.string_split('src/a.py:12:1:import os # note: extra', ':', 4)
      )
    end)

    it('skips leading, trailing, and consecutive delimiters', function()
      eq({ 'a', 'b', 'c', 'd' }, util.string_split('::a::b::c::d::e', ':', 4))
      eq({ 'a', 'b' }, util.string_split(':::a:::b:::'))
      eq({}, util.string_split('::::', ':'))
      eq({}, util.string_split('', ':'))
      eq({}, util.string_split('a:b:c', ':', 0))
    end)

    it('supports custom separators and character classes', function()
      eq({ 'one', 'two', 'three' }, util.string_split('one,two,three', ','))
      eq({ 'a', 'b', 'c' }, util.string_split('a  b\tc', '%s'))
    end)
  end)

  describe('config rg parser', function()
    it('counts fourth colon-separated import statements accurately', function()
      local parser = config.get_default().parser
      local counts = parser({
        'pkg/a.py:10:1:from pkg.services import MagicRequests',
        'pkg/b.py:2:1:from pkg.services import MagicRequests',
        'pkg/c.py:5:1:import MagicRequests',
        'pkg/d.py:1:1:from pkg.services import MagicRequests # note: extra',
        'malformed_line_without_four_fields:10:1',
        '::x::y::z::from weird import Foo:bar',
        '',
      })

      eq({
        ['from pkg.services import MagicRequests'] = 2,
        ['import MagicRequests'] = 1,
        ['from pkg.services import MagicRequests # note'] = 1,
        ['from weird import Foo'] = 1,
      }, counts)
    end)
  end)
end)
