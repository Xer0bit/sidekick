# Contributing

## Before you open a pull request

```bash
./tests/test_scripts.sh
```

```bash
python3 benchmarks/bench.py selftest && python3 benchmarks/bench.py report --check
```

Both run without a model and take a few seconds. CI runs the same.

## Changing a prompt

1. Change one thing, for one failure you observed. Say which in the pull request.
2. Run the benchmark: move `benchmarks/results.jsonl` away, then `bench.py run` and `bench.py report`. Commit the new raw runs with the new results, including the runs that failed.
3. If the benchmark has no task for your failure, add one to `TASKS` in [`benchmarks/bench.py`](benchmarks/bench.py), with a good and a bad case in `cmd_selftest`. Word the message differently from the examples in the prompt, because agents copy those.
4. For behaviour that code cannot grade, add a row to [`evals/scenarios.md`](evals/scenarios.md).

A rule that does not change a result does not belong in the prompt. Every line costs tokens in every session.
