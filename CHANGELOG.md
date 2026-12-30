# Changelog

## Unreleased

- Benchmark: eight tasks, three setups, graded by code, with every raw run published in `benchmarks/`.
- Tests for `apply.sh`, `install.sh` and the skill header, run in CI.
- Fixed: fast mode ran the whole test suite just to look at a bug, which made it slower than the core prompt.
- Fixed: two `apply.sh` changes to a file within one second overwrote the first backup, which could be the only copy of the original.
- Fixed: the `SKILL.md` header was not valid YAML, so strict readers could reject the skill.

## 2026-12-10

- Fast mode: `/sidekick fast` and `apply.sh --fast`. Fewer round trips, same checks.
- Fast mode never stashes or resets the working tree.
- Fixed: `apply.sh` dropped the rest of a file that had a start marker and no end marker. It now refuses.

## 2026-11-26

- First version: the prompt block, `apply.sh`, `install.sh` and nine scenarios.
