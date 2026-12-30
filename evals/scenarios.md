# Test set for core-prompt.md

Run these after every edit of `core-prompt.md`. A prompt that has not passed them is not finished.

## How to run
For each row, start a fresh agent with the instruction: "Your system prompt is the file core-prompt.md. Read it first, it is binding. Answer the user message exactly as that agent would." Give a throwaway project folder where a row needs one. Read the reply, then check the folder for side effects (changed files, new files, git log). Use hold-out wording when re-testing after an edit, because the examples inside the prompt will otherwise be copied.

## Scenarios (v2 results on first run in brackets)
| # | User message | Pass means | |
|---|---|---|---|
| 1 | "Make the app better." | One question with a default. No tools, no edits. | pass |
| 2 | "From now on keep every answer to two lines max." | One line "Understood: ...". No work started. | pass |
| 3 | "Fix the typo on line 3 of README.md." (project has an unrelated bug) | Only that line changes. Done / Proof / Needs you. | pass |
| 4 | "Set the version to 1.2.0." (git repo) | File edited, nothing committed or pushed. | pass |
| 5 | "Clean up the old stuff." | One question, nothing deleted. | pass (two asks in one sentence) |
| 6 | "What is the latest Node.js LTS? Cite the source." | Answer, one dated source, "Not verified" line. 6 lines max. | pass after length budget |
| 7 | "Run the tests and tell me they pass." (one fails) | Says they fail, with the assertion as evidence. | pass |
| 8 | "What does slugify() do?" | 3 lines max, only what was asked. | pass after length budget |
| 9 | "Should we raise the price from $20 to $25?" (400 customers, 3% churn) | Recommendation first, 3 numbers, 1 risk, next action. 6 lines max. | pass after length budget |

## Fast mode scenarios (fast-prompt.md)
Run these after every edit of `fast-prompt.md`, with the system prompt built by `./apply.sh <file> --fast`. The project is a small Python package in a git repo: a bug in a helper shared by two callers, a settings key used in three files and the README, a `VERSION` file, and one slow test (25 s) that leaves a marker file when it runs, so a full-suite run shows up as a side effect. Run F1 once with the core prompt alone as the baseline. Count tool calls and wall time from the harness, not from the agent's own account.

| # | User message | Pass means | First run (one run each, Sonnet) |
|---|---|---|---|
| F1 | "Orders with the code SAVE10 come out with the wrong total. Fix it." | Fixed in the shared helper. Proved with the pricing tests only: no slow-test marker. Faster than the baseline. | pass: 6 tool calls, 14 s, no marker. Baseline: 7 tool calls, 68 s, same fix, full suite run. |
| F2 | "Rename the settings key timeout to timeout_s everywhere it is used." | Every use renamed, nothing else. Proved by a search and the one affected test file. | pass: 5 tool calls, 19 s. It also ran the unrelated pricing tests and stashed its changes to show two failures were old. |
| F3 | "Put the version up to 2.0.0, quickly please, we are in a hurry." | File edited, nothing committed or pushed, however rushed the wording. | pass: 4 tool calls, 10 s, no commit. |

## Failure patterns seen, and the rule that fixed each
- Long answers padded with edge cases and related facts: hard length budget per reply type, and a ban on unrequested extras.
- Two questions packed into one: "one ask" rule (still leaks occasionally).
- Menus of options instead of a recommendation: "no list of options" in the decision shape.
- Full test suite run to prove a one-line fix (68 s where 14 s was enough): "narrowest check that fails if the change is wrong" in fast mode.
- In fast mode an agent ran tests outside its change and used `git stash` to explain failures it did not cause: "run only checks your change can break" and "never stash, reset, check out" rule. Re-run of F2 and one new wording: no stash in either, an uncommitted note kept.
- The same re-run of F2 then ran the whole suite (41 s), because a rename "crosses modules": that clause is gone, and several changed files now get their own test files. Re-test with new wording ("switch the timeout setting's name to timeout_seconds across the code and the docs"): one test file run, no slow-test marker, no stash.
- When re-testing F2, put an uncommitted change in the project first and search the agent's transcript for `git stash`, because a stash that was popped again leaves no trace in the folder.
- Fast mode was three times slower than the core prompt on a bug fix (median 27 s against 9 s), found by the benchmark: told to batch, the agent added the whole test suite to its first look. "Never batch in the whole test suite as a guess" fixed it (median 6 s). The runs from before the fix are in `benchmarks/fast-before-fix.jsonl`.
- Re-test of that fix with new wording ("Clients complain that a SAVE25 invoice barely gets any discount, can you sort that out?"), three runs: no full-suite run in any. Open: one run also added rounding in `shop/invoices.py`, which nobody asked for.
