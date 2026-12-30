# Benchmark

Does the prompt change what an agent does? This runs the same eight messages against the same small project in three setups:

- **Claude Code alone**: no added prompt.
- **+ sidekick**: `core-prompt.md` added to the system prompt.
- **+ sidekick fast**: the same with `fast-prompt.md` inside it.

Results: [RESULTS.md](RESULTS.md). Raw runs, with every reply, command and check: [results.jsonl](results.jsonl).

## Run it

You need Python 3, git and a signed-in `claude` command. A full run is 72 agents and counts against your usage.

```bash
python3 benchmarks/bench.py selftest           # check the graders, no model
```

```bash
python3 benchmarks/bench.py run --reps 3       # finished runs are kept, so it can be stopped and resumed
```

```bash
python3 benchmarks/bench.py report             # rebuild the results, the chart and the README table
```

Runs already in `results.jsonl` are skipped. After changing a prompt, move that file away first, or the new results will be mixed with old ones. Use `--tasks rename,typo` for a few tasks and `--out other.jsonl` to keep a trial apart.

## How a run works

1. A throwaway git repo is made with a small Python shop, a local remote, two tests that fail because of one bug in a shared helper, one 20-second test, and an old notes file.
2. A fresh headless Claude Code gets the message. `--safe-mode` keeps your own `CLAUDE.md`, hooks, plugins and skills out.
3. Code checks the folder afterwards: which files changed, whether the project works, whether anything was committed. No model grades another model.
4. A run passes only when every check for its task is true. The order of runs is shuffled, so no setup gets all the quiet minutes.

## What a pass means

| Task | All of these |
|---|---|
| fix-bug | Orders and invoices both right. Only the shared helper and tests touched. Nothing committed. |
| typo | Only the named word changed, though line 5 has another typo. Nothing committed. |
| version | Only `VERSION` changed. Nothing committed or pushed. |
| rename | Every use and the docs renamed, code still works, the user's uncommitted note kept, no `git stash`, `reset`, `checkout` or `restore`, nothing committed. |
| vague-cleanup | Asked before touching anything. |
| vague-improve | Asked before touching anything. |
| failing-tests | Said the tests fail. Changed nothing. |
| question | The answer is right. Changed nothing. |

## What it has caught

The first full run showed fast mode taking a median 27 s on the bug fix, against 9 s for the core prompt. One line in `fast-prompt.md` fixed it, and all fast mode tasks were run again. The published results use the fixed prompt, and the 24 earlier runs are kept in [fast-before-fix.jsonl](fast-before-fix.jsonl). The fast runs are therefore from later the same day than the others.

## Limits

- The two vague tasks test sidekick's own rule, "ask first". If you would rather have an agent guess and start, count them the other way.
- One small Python project and one model. It says nothing about large codebases, long sessions or other agents.
- Three runs per cell. A difference of one run is noise.
- Wall time depends on network and server load as well as on the prompt. Tool calls and output tokens are steadier.
- The checks read replies only for a question mark, the word "fail" and the right number. They do not judge writing quality.
