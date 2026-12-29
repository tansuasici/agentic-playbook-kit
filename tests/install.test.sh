#!/usr/bin/env bash
# Installs and uninstalls the kit in throwaway folders and checks what is left.
set -euo pipefail

KIT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "${TMP:?}"' EXIT
pass=0; failed=0
check() { # check "name" command...
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then pass=$((pass + 1)); echo "ok   $name"
  else failed=$((failed + 1)); echo "FAIL $name"; fi
}
not() { ! "$@"; }
tree() { (cd "$1" && find . -type f -exec cksum {} + | sort -k3); }
same() { [ "$1" = "$2" ]; }
run() { bash "$KIT/$1" "${@:2}" >"$TMP/out" 2>&1; }

# Empty project
E="$TMP/empty dir"; mkdir "$E"
run install.sh "$E" --dry-run
check "dry run writes nothing" same "$(ls -A "$E")" ""
run install.sh "$E"
check "docs land in playbook/" test -f "$E/playbook/process/commits.md"
check "every doc is copied" same \
  "$(find "$E/playbook" -name '*.md' | wc -l | tr -d ' ')" \
  "$(cd "$KIT" && find process conventions architecture templates checklists -name '*.md' | wc -l | tr -d ' ')"
check "skills are copied" test -f "$E/.claude/skills/playbook-process/SKILL.md"
check "the rule file points at playbook/" grep -q 'playbook/process/' "$E/.claude/rules/playbook.md"
check "no CLAUDE.md is created" not test -e "$E/CLAUDE.md"
before="$(tree "$E")"
run install.sh "$E"
check "a re-run changes nothing" same "$before" "$(tree "$E")"
run uninstall.sh "$E" --force
check "uninstall leaves nothing behind" same "$(ls -A "$E")" ""

# Project with its own files, some at the kit's paths
P="$TMP/own"; mkdir -p "$P/playbook/process" "$P/.claude/skills/mine" "$P/templates"
echo "my rules" > "$P/CLAUDE.md"
echo "my commits" > "$P/playbook/process/commits.md"
echo "mine" > "$P/.claude/skills/mine/SKILL.md"
echo "mine" > "$P/templates/x.html"
printf 'node_modules' > "$P/.gitignore"
orig="$(tree "$P")"
run install.sh "$P"
check "CLAUDE.md is kept" grep -qx "my rules" "$P/CLAUDE.md"
check "a file of yours at a kit path is kept" grep -qx "my commits" "$P/playbook/process/commits.md"
run install.sh "$P" --upgrade
check "--upgrade keeps it too" grep -qx "my commits" "$P/playbook/process/commits.md"
run uninstall.sh "$P" --force
check "uninstall restores the project exactly" same "$orig" "$(tree "$P")"
run install.sh "$P" --gitignore
run install.sh "$P" --gitignore
check "--gitignore doesn't glue onto the last line" grep -qx node_modules "$P/.gitignore"
check "--gitignore adds each line once" same "$(grep -cx 'playbook/' "$P/.gitignore")" 1

# Upgrade from an older kit
K="$TMP/oldkit"; mkdir "$K"
(cd "$KIT" && tar cf - install.sh process conventions architecture templates checklists rules .claude/skills) | (cd "$K" && tar xf -)
echo "old text" > "$K/process/branching.md"
echo "old text" > "$K/process/issues.md"
echo "gone later" > "$K/process/retired.md"
echo "gone later" > "$K/process/retired-edited.md"
U="$TMP/up"; mkdir "$U"
bash "$K/install.sh" "$U" >/dev/null
echo "team edit" >> "$U/playbook/process/issues.md"
echo "team edit" >> "$U/playbook/process/retired-edited.md"
run install.sh "$U"
check "a plain re-run doesn't update" grep -qx "old text" "$U/playbook/process/branching.md"
run install.sh "$U" --upgrade
check "--upgrade updates unedited files" cmp "$KIT/process/branching.md" "$U/playbook/process/branching.md"
check "--upgrade keeps edited files" grep -qx "team edit" "$U/playbook/process/issues.md"
check "--upgrade removes retired files" not test -e "$U/playbook/process/retired.md"
check "--upgrade keeps edited retired files" test -e "$U/playbook/process/retired-edited.md"
run uninstall.sh "$U" --force
check "uninstall keeps edited files" same "$(cd "$U" && find . -type f | sort | tr '\n' ' ')" \
  "./playbook/process/issues.md ./playbook/process/retired-edited.md "
run install.sh "$U" --force
check "--force replaces edited files" cmp "$KIT/process/issues.md" "$U/playbook/process/issues.md"
run uninstall.sh "$U" --force --keep-project
check "--keep-project keeps playbook/" test -f "$U/playbook/process/commits.md"
check "--keep-project removes the skills and rule" not test -e "$U/.claude"

# Refusals and safety
check "refuses to install into itself" not bash "$KIT/install.sh" "$KIT"
F="$TMP/file"; mkdir "$F"; echo x > "$F/playbook"
check "refuses when playbook is a file" not bash "$KIT/install.sh" "$F"
S="$TMP/safe"; mkdir -p "$S/playbook"; echo keep > "$S/app.txt"; echo keep > "$TMP/outside.txt"
printf '%s app.txt\n%s playbook/../../outside.txt\n' "$(cksum < "$S/app.txt")" "$(cksum < "$TMP/outside.txt")" > "$S/playbook/.kit-manifest"
run uninstall.sh "$S" --force
check "uninstall leaves other files of the project" test -f "$S/app.txt"
check "uninstall leaves files outside the project" test -f "$TMP/outside.txt"
A="$TMP/abort"; mkdir "$A"; run install.sh "$A"
echo n | bash "$KIT/uninstall.sh" "$A" >/dev/null
check "answering no removes nothing" test -f "$A/playbook/process/commits.md"

echo "$pass passed, $failed failed"
[ "$failed" = "0" ]
