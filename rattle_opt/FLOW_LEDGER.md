# Flow Ledger: `tjdevries/apyrori.nvim`

## Upstream Audit (Step 1)
- Base commit: `upstream/master` (`683616e`)
- License: MIT (root `LICENSE`, all source files MIT; permissive only, `rattle-opt` publishable)
- AI policy: none declared
- Open PRs: PR #1 touches only `lua/apyrori.lua`; zero overlap with `lua/apyrori/config.lua` and `lua/apyrori/util.lua`.

## Proved Rattle Kernels (Steps 2-3)
- `//base:apyrori_base` (`#![total]`, `proved = True`, 0 axioms): `skip_sep_base`, `scan_nonsep_base`, `next_run_base`, `extract_field4_base`.
- `//opt:apyrori_opt` (`#![total]`, `proved = True`, 0 axioms): `extract_field4_opt` proved to satisfy `is_fourth_run`.
- Bridge: `//:apyrori_bridge` -> `//:libapyrori_rattle.so`.
- Planted-bug check (Rattle): changed `next_run_base(s, sep, b2)` to `b1` in `opt/src/lib.rt` -> rejected by `bazel test //opt:apyrori_opt_test`; restored and re-passed.

## Pinned CPU-0 Benchmarks (`taskset -c 0`, AMD Ryzen 9 7900X3D, Linux x86-64)
- Runtime: Neovim v0.12.6 (LuaJIT 2.1.1795877850), 25 interleaved rounds after 3 warm-up rounds.
- `rg_1k_lines` (1,000 `rg --vimgrep` lines): upstream `0.219 ms` -> backport `0.028 ms` (**7.70x**).
- `rg_20k_lines` (20,000 `rg --vimgrep` lines): upstream `6.767 ms` -> backport `0.634 ms` (**10.67x**).
- `split_5k_lines` (`util.string_split` 5,000 lines): upstream `3.694 ms` -> backport `1.424 ms` (**2.59x**).
- Parity: 0 differences across edge cases and 1k/20k corpora.
