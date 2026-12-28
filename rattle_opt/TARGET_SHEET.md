# Target Sheet: `tjdevries/apyrori.nvim`

## 1. Repository & Upstream Policy

- **Upstream:** `https://github.com/tjdevries/apyrori.nvim`
- **Fork:** `https://github.com/offlineartisan/apyrori.nvim`
- **Base branch:** `master` (`683616e`)
- **License:** MIT (`LICENSE` at repo root, Copyright (c) 2020 TJ DeVries). All Lua source files are MIT with no copyleft headers.
- **Open PRs:** PR #1 (`IMOKURI`: "update for latest plenary.nvim") touches only `lua/apyrori.lua` lines 47-50. Our patch touches only `lua/apyrori/config.lua` and `lua/apyrori/util.lua` (zero overlap with PR #1).
- **AI policy / CONTRIBUTING:** None in repository.

## 2. Execution Environments & Build Matrix

| Target | Hot-Path Backend | Runtime / Arch | Verification Method |
|---|---|---|---|
| Neovim (Linux x86-64) | LuaJIT 2.1 (`nvim v0.12.6`) | x86-64 Linux (AMD Ryzen 9 7900X3D) | Native run (`nvim --headless`) |
| Standalone LuaJIT | LuaJIT 2.1.1795877850 | x86-64 Linux | Native FFI parity |
| Neovim (macOS / ARM64 / Windows) | LuaJIT / Lua 5.1 | Not tested on this host | Not tested |

## 3. Configuration Options

`config.new('rg', ...)` registers the default ripgrep parser. Custom configs registered via `config.new` remain unaffected. `util.string_split(self, sep, max_count)` retains its exact signature, default `sep = ":"`, and multi-character separator fallback.

## 4. Shipped-Build Impact Truth Table

| File / Function | Callers | Reached in shipped builds? |
|---|---|---|
| `lua/apyrori/config.lua`: default `rg` `parser` | `apyrori.find_matches` | Yes (every import lookup) |
| `lua/apyrori/util.lua`: `util.string_split` | Direct callers and tests | Yes |

## 5. Exactness Contract

- **Regime A (Exact discrete equivalence):** For every input string list `results`, the default `rg` `parser(results)` must produce the exact same `counts` frequency table as unmodified `master` (`683616e`), and `util.string_split(s, sep, max_count)` must return the exact same field array for all strings, separators, consecutive delimiters, and `max_count` values.

## 6. Role of Rattle

- x86-64 Linux (`rattle-opt` branch): proves (`#![total]`, `0` axioms) that direct zero-allocation 4-run scanning (`apyrori_opt::extract_field4_opt`) produces the exact same 4th non-empty delimiter-separated byte span as table-collecting splitting (`apyrori_base::extract_field4_base`).
- Upstream PR branch: clean pure-Lua patch in `lua/apyrori/config.lua` and `lua/apyrori/util.lua` + plenary test suite with zero Rattle artifacts.
