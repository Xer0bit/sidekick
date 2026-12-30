#!/usr/bin/env bash
# Checks apply.sh, install.sh and the skill files. No model, no network: ./tests/test_scripts.sh
set -uo pipefail
R=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cd "$T" || exit 1
fails=0
ok() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails + 1)); fi; }
count() { grep -cxF -- "$1" "$2"; }
S='<!-- sidekick:start -->'; E='<!-- sidekick:end -->'

printf '# Owner rules\nkeep me\n' > orig.md; cp orig.md p.md
"$R/apply.sh" p.md --dry-run > /dev/null
ok "dry run writes nothing" 'cmp -s p.md orig.md && [ "$(ls p.md.bak-* 2>/dev/null | wc -l)" = 0 ]'
"$R/apply.sh" p.md > /dev/null
ok "adds one block" '[ "$(count "$S" p.md)$(count "$E" p.md)" = 11 ]'
ok "owner text kept" 'head -2 p.md | cmp -s - orig.md'
ok "second run changes nothing" '[ "$("$R/apply.sh" p.md)" = "no change" ]'
"$R/apply.sh" p.md --fast > /dev/null
ok "--fast adds fast mode inside the block" '[ "$(count "## Fast mode" p.md)$(count "$S" p.md)" = 11 ] && [ "$(tail -1 p.md)" = "$E" ]'
"$R/apply.sh" p.md > /dev/null
ok "plain run drops fast mode" '[ "$(count "## Fast mode" p.md)" = 0 ]'
"$R/apply.sh" p.md --remove > /dev/null
ok "remove restores the file" 'cmp -s p.md orig.md'
ok "every change kept its own backup" '[ "$(ls p.md.bak-* | wc -l)" = 4 ]'
ok "the first backup is the original" 'cmp -s "$(ls -tr p.md.bak-* | head -1)" orig.md'

printf 'a\n%s\nowner text\n' "$S" > broken.md; cp broken.md broken.orig
ok "refuses a start marker with no end" '! "$R/apply.sh" broken.md > /dev/null 2>&1 && cmp -s broken.md broken.orig'
ok "refuses an unknown option" '! "$R/apply.sh" p.md --nope > /dev/null 2>&1'
ok "refuses a missing file" '! "$R/apply.sh" none.md > /dev/null 2>&1'

CLAUDE_SKILLS_DIR="$T/skills" "$R/install.sh" > /dev/null
ok "install copies every file the skill reads" '(for f in SKILL.md core-prompt.md fast-prompt.md apply.sh; do cmp -s "$R/$f" "skills/sidekick/$f" || exit 1; done)'
ok "installed apply.sh works" 'cp orig.md q.md && skills/sidekick/apply.sh q.md --fast > /dev/null && [ "$(count "## Fast mode" q.md)" = 1 ]'
# A plain YAML value may not contain ": ". Strict readers reject the whole skill when it does.
ok "SKILL.md description is valid YAML" 'grep -qE "^description: (\"[^\"]*\"|[^\"]*)$" "$R/SKILL.md" && ! grep -E "^description: [^\"].*: " "$R/SKILL.md"'

[ "$fails" = 0 ] && echo "all passed" || { echo "$fails failed"; exit 1; }
