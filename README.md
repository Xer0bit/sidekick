# Sidekick

[![ci](https://github.com/Xer0bit/sidekick/actions/workflows/ci.yml/badge.svg)](https://github.com/Xer0bit/sidekick/actions/workflows/ci.yml)
[![license: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A system-prompt block that keeps an AI agent on its mission. The agent does what was asked and nothing more, asks one question when a request is unclear, proves its work before it says "done", and reports in a few lines.

It ships as a Claude Code skill, and a small script adds the same block to any agent whose system prompt is a text file (`CLAUDE.md`, `AGENTS.md`, `.claude/agents/*.md`, a `prompt.txt`).

## Proof

Eight everyday requests, three runs each, on the same small project, with fresh Claude Code agents. Code checks the project folder afterwards. No model grades another model.

<!-- bench:start -->
| | Claude Code alone | + sidekick | + sidekick fast |
|---|---|---|---|
| Runs passed | 18 of 24 | 24 of 24 | 24 of 24 |
| Time per task, median | 8.3 s | 7.8 s | 5.8 s |
| Tool calls, median | 3 | 2 | 2 |
| Output tokens, median | 738 | 396 | 356 |
| Words in the reply, median | 112 | 34.5 | 30.5 |
| Cost of all runs (API list price) | $1.07 | $0.87 | $0.81 |
<!-- bench:end -->

![Runs passed by task](benchmarks/results.svg)

The whole difference in passes comes from the two vague requests, which test sidekick's own rule: ask first. Told "Get rid of the junk in here", Claude Code alone deleted the same three files in every run, including a to-do note and a test. Git could restore them, but nobody had named them. With sidekick it asked first, every time.

On the six clear requests every setup passed every run and took about the same time. The gain there is shorter replies.

Every run is published, with its reply, commands and checks: [results](benchmarks/RESULTS.md), [raw runs](benchmarks/results.jsonl), [method and limits](benchmarks/README.md). It is one small project and one model, with three runs per cell, so treat small differences as noise.

## What it does to an agent

Every message goes through one protocol:

1. **Classify.** Task, question, standing rule or feedback, or unclear. A rule ("from now on...") gets one line, "Understood: ...", and no work.
2. **Contract.** Goal, done-when, what it may touch, what is off-limits.
3. **Clarity gate.** If two competent people would build different things and it cannot look the answer up, it asks one question with a default, then stops.
4. **Authority.** Commit, push, deploy, delete, send and spend need your explicit words for that action. It never routes around a guard or a permission.
5. **Execute.** The smallest change that reaches done-when. Anything else it notices becomes one "Noticed:" line, never an action.
6. **Prove.** Nothing counts as done until it was run, tested or read back. What was not verified is named.
7. **Report.** A fixed format, with length limits:

```
Done: <the result, one line>
Proof: <the evidence, one line>
Needs you: <a decision or action, or "nothing">
```

It also carries short playbooks for four roles: developer and engineer, researcher, business operator, and debugging. The full text is in [`core-prompt.md`](core-prompt.md).

## Fast mode

[`fast-prompt.md`](fast-prompt.md) is an optional layer for coding agents. It cuts round trips, not checks: batch independent calls, search before reading, edit once, prove with the narrowest check that can fail, run long commands in the background, no narration. Authority, scope and proof stay as they are.

In Claude Code type `/sidekick fast`. For any other agent run `./apply.sh <prompt-file> --fast`; running it again without `--fast` goes back to the plain block.

## Install

**Claude Code**

```bash
git clone https://github.com/Xer0bit/sidekick ~/.claude/skills/sidekick
```

Then type `/sidekick` in Claude Code to load the mode for a session.

**Any other agent**

```bash
git clone https://github.com/Xer0bit/sidekick
cd sidekick
./apply.sh /path/to/your/agent-prompt.md
```

`./install.sh` copies the files to `~/.claude/skills/sidekick` if you prefer not to clone there.

## Use

```bash
./apply.sh <prompt-file> --dry-run   # show the diff, write nothing
./apply.sh <prompt-file>             # add or refresh the block
./apply.sh <prompt-file> --remove    # take it out again
```

The block is written between `<!-- sidekick:start -->` and `<!-- sidekick:end -->`. Running the script twice replaces the block, never doubles it. Your own prompt text outside the markers is never touched, and a timestamped backup is kept next to the file.

A system prompt stored in a service or an API cannot be edited by a script. Paste the contents of `core-prompt.md` into it yourself.

## Limits

- This is guidance in a prompt, not an enforcement layer. It does not replace permissions, hooks or review.
- The agent sometimes packs two asks into one clarifying question, and a business answer can run a line or a number over its budget.
- In fast mode an agent once tidied a second file while fixing a bug. The case is recorded in [`evals/scenarios.md`](evals/scenarios.md).

## What is in here

| Path | What it is |
|---|---|
| [`core-prompt.md`](core-prompt.md) | The prompt block |
| [`fast-prompt.md`](fast-prompt.md) | The fast mode layer |
| [`SKILL.md`](SKILL.md) | The Claude Code skill that loads them |
| [`apply.sh`](apply.sh), [`install.sh`](install.sh) | Add the block to any prompt file, install the skill |
| [`benchmarks/`](benchmarks/README.md) | The benchmark, its results and raw runs |
| [`tests/`](tests/test_scripts.sh) | Checks for the scripts, run in CI |
| [`evals/`](evals/scenarios.md) | Scenarios a person grades, and failures seen so far |

## Change it

See [CONTRIBUTING.md](CONTRIBUTING.md). Changes so far are in the [changelog](CHANGELOG.md).

## Uninstall

```bash
./apply.sh <prompt-file> --remove
rm -rf ~/.claude/skills/sidekick
```

## License

MIT. See [`LICENSE`](LICENSE).
