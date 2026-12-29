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
(cd "$KIT" && tar cf - install.sh process conventions architecture templates checklists rules VERSION .claude/skills) | (cd "$K" && tar xf -)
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

# --skills-only
O="$TMP/agents-empty"; mkdir "$O"
run install.sh "$O" --skills-only --dry-run
check "skills-only: dry run writes nothing" same "$(ls -A "$O")" ""
run install.sh "$O" --skills-only
check "skills-only: writes only playbook/ and .agents/" same "$(ls -A "$O")" "$(printf '.agents\nplaybook')"
check "skills-only: every skill is there" same "$(ls "$O/.agents/skills")" "$(ls "$KIT/.claude/skills")"
check "skills-only: no plugin or .claude path in the skills" not grep -rqE 'CLAUDE_PLUGIN_ROOT|\.claude/' "$O/.agents"
check "skills-only: the project's own rules file wins" grep -q 'AGENTS.md, CLAUDE.md' "$O/.agents/skills/playbook-process/SKILL.md"
paths_exist() { # every playbook path in the skills exists, and there are no others
  local p n=0
  # shellcheck disable=SC2016  # literal backticks
  while IFS= read -r p; do n=$((n + 1)); [ -f "$1/$p" ] || return 1
  done < <(grep -rhoE '`[a-z/-]+\.md`' "$1/.agents" | tr -d '`')
  [ "$n" -gt 30 ]
}
check "skills-only: every path in the skills exists" paths_exist "$O"
before="$(tree "$O")"
run install.sh "$O" --skills-only
check "skills-only: a re-run changes nothing" same "$before" "$(tree "$O")"
run install.sh "$O" --upgrade
check "skills-only: --upgrade alone doesn't add .claude/" same "$before" "$(tree "$O")"
run uninstall.sh "$O" --force
check "skills-only: uninstall leaves nothing behind" same "$(ls -A "$O")" ""

G="$TMP/agents-own"; mkdir -p "$G/.claude" "$G/.agents/skills/theirs" "$G/.agents/skills/playbook-process"
for f in AGENTS.md CLAUDE.md GEMINI.md .claude/settings.json .agents/skills/theirs/SKILL.md .agents/skills/playbook-process/notes.txt; do
  echo "mine: $f" > "$G/$f"
done
orig="$(tree "$G")"
own() { tree "$G" | grep -vE ' \./playbook/| \./\.agents/kits/playbook-kit/VERSION$| \./\.agents/skills/playbook-(architecture|checklists|conventions)/'; }
run install.sh "$G" --skills-only
check "skills-only: warns about a name clash" grep -q 'WARNING: name clash.*playbook-process' "$TMP/out"
check "skills-only: AGENTS.md and the rest are untouched" same "$orig" "$(own)"
check "skills-only: the other skills are installed" test -f "$G/.agents/skills/playbook-checklists/SKILL.md"
run install.sh "$G" --skills-only --force
check "skills-only: --force leaves a clashing folder alone" same "$orig" "$(own)"
run uninstall.sh "$G" --force
check "skills-only: uninstall restores the project exactly" same "$orig" "$(tree "$G")"

V="$TMP/agents-up"; mkdir "$V"
bash "$KIT/install.sh" "$V" --skills-only >/dev/null
(cd "$K" && cp "$KIT/install.sh" . && printf '\nold line\n' >> .claude/skills/playbook-process/SKILL.md && printf '\nold line\n' >> .claude/skills/playbook-checklists/SKILL.md)
W="$TMP/agents-old"; mkdir "$W"
bash "$K/install.sh" "$W" --skills-only >/dev/null
echo "team edit" >> "$W/.agents/skills/playbook-checklists/SKILL.md"
run install.sh "$W" --skills-only --upgrade
check "skills-only: --upgrade updates unedited skills" cmp "$V/.agents/skills/playbook-process/SKILL.md" "$W/.agents/skills/playbook-process/SKILL.md"
check "skills-only: --upgrade keeps edited skills" grep -qx "team edit" "$W/.agents/skills/playbook-checklists/SKILL.md"

# The version file of a --skills-only install
NUM="$(node -p 'require(process.argv[1]).version' "$KIT/package.json")"
VER=".agents/kits/playbook-kit/VERSION"
echo "0.9.0 # x-release-please-version" > "$K/VERSION"
N="$TMP/version"; mkdir "$N"
bash "$K/install.sh" "$N" --skills-only >/dev/null
check "version: a fresh install writes the number only" same "$(od -c < "$N/$VER")" "$(echo 0.9.0 | od -c)"
check "version: the manifest lists it" grep -q " $VER\$" "$N/playbook/.kit-manifest"
old_skill="$(cksum < "$N/.agents/skills/playbook-process/SKILL.md")"
run install.sh "$N" --skills-only
check "version: a plain re-run from a newer kit keeps the number" grep -qx 0.9.0 "$N/$VER"
check "version: and the old skills it belongs to" same "$old_skill" "$(cksum < "$N/.agents/skills/playbook-process/SKILL.md")"
check "version: and still lists it" grep -q " $VER\$" "$N/playbook/.kit-manifest"
run install.sh "$N"
check "version: installing .claude/ too keeps the number" grep -qx 0.9.0 "$N/$VER"
run install.sh "$N" --upgrade --dry-run
check "version: a dry run changes nothing" grep -qx 0.9.0 "$N/$VER"
run install.sh "$N" --upgrade
check "version: --upgrade writes the new number" grep -qxF "$NUM" "$N/$VER"
run uninstall.sh "$N" --skills-only --force
check "version: uninstall --skills-only removes it and its folders" not test -e "$N/.agents"
run uninstall.sh "$N" --force
check "version: nothing is left after a full uninstall" same "$(ls -A "$N")" ""

mkdir -p "$N/.agents/kits/other-kit"; echo theirs > "$N/.agents/kits/other-kit/VERSION"; orig="$(tree "$N")"
bash "$K/install.sh" "$N" --skills-only >/dev/null
rm "$N/$VER"; grep -v " $VER\$" "$N/playbook/.kit-manifest" > "$TMP/m"; cp "$TMP/m" "$N/playbook/.kit-manifest"
run install.sh "$N" --skills-only
check "version: a plain re-run doesn't guess a missing number" not test -e "$N/$VER"
run install.sh "$N" --upgrade
check "version: --upgrade adds a missing one" grep -qxF "$NUM" "$N/$VER"
run install.sh "$N" --skills-only --gitignore
check "version: --gitignore covers it" grep -qxF ".agents/kits/playbook-kit/" "$N/.gitignore"
rm "$N/.gitignore"
run uninstall.sh "$N" --force
check "version: uninstall leaves another kit's folder alone" same "$orig" "$(tree "$N")"

C="$TMP/claude-only"; mkdir "$C"; run install.sh "$C"
check "version: a .claude/ install doesn't get the file" not test -e "$C/.agents"

# The package npm would publish
mkdir "$TMP/npm" "$TMP/from-npm"
(cd "$TMP/npm" && npm pack --silent --ignore-scripts "$KIT" >/dev/null && tar xzf ./*.tgz)
(cd "$TMP/from-npm" && node "$TMP/npm/package/bin/agentic-playbook-kit.js" init --skills-only >/dev/null)
check "npm package: --skills-only writes the version" grep -qxF "$NUM" "$TMP/from-npm/$VER"

B="$TMP/both"; mkdir "$B"
run install.sh "$B"; claude_before="$(tree "$B/.claude")"
run install.sh "$B" --skills-only
check "both: --skills-only leaves an existing .claude/ alone" same "$claude_before" "$(tree "$B/.claude")"
before="$(tree "$B")"
run install.sh "$B" --upgrade
check "both: --upgrade covers both sets" same "$before" "$(tree "$B")"
run uninstall.sh "$B" --force
check "both: uninstall removes both sets" same "$(ls -A "$B")" ""
# uninstall --skills-only
X="$TMP/un-agents"; mkdir "$X"; echo mine > "$X/AGENTS.md"; orig="$(tree "$X")"
run install.sh "$X" --skills-only; before="$(tree "$X")"
run uninstall.sh "$X" --skills-only --dry-run
check "uninstall --skills-only: dry run removes nothing" same "$before" "$(tree "$X")"
run uninstall.sh "$X" --skills-only --force
check "uninstall --skills-only: restores the project exactly" same "$orig" "$(tree "$X")"
Y="$TMP/un-claude"; mkdir "$Y"
run install.sh "$Y"; before="$(tree "$Y")"
run uninstall.sh "$Y" --skills-only --force
check "uninstall --skills-only: changes nothing in a .claude/ install" same "$before" "$(tree "$Y")"
run install.sh "$Y" --skills-only
run uninstall.sh "$Y" --skills-only --force
check "uninstall --skills-only: with both, leaves the .claude/ install as it was" same "$before" "$(tree "$Y")"
run install.sh "$Y" --skills-only
echo "team edit" >> "$Y/.agents/skills/playbook-process/SKILL.md"
run uninstall.sh "$Y" --skills-only --force
check "uninstall --skills-only: keeps an edited skill" grep -qx "team edit" "$Y/.agents/skills/playbook-process/SKILL.md"
check "uninstall --skills-only: and still lists it" grep -q "\.agents/skills/playbook-process" "$Y/playbook/.kit-manifest"

L="$TMP/link"; mkdir -p "$L/.claude/skills" "$L/.agents"; ln -s ../.claude/skills "$L/.agents/skills"
check "skills-only: refuses when .agents/skills links into .claude/" not bash "$KIT/install.sh" "$L" --skills-only
check "skills-only: and writes nothing" not test -e "$L/playbook"

# Upgrading from the last release under the old name (Claude Playbook Kit)
if git -C "$KIT" rev-parse -q --verify "refs/tags/v1.2.0" >/dev/null; then
  OLD="$TMP/v1.2.0"; mkdir "$OLD"; git -C "$KIT" archive v1.2.0 | tar -x -C "$OLD"
  R="$TMP/renamed"; mkdir "$R"; echo mine > "$R/CLAUDE.md"; orig="$(tree "$R")"
  bash "$OLD/install.sh" "$R" >/dev/null; bash "$OLD/install.sh" "$R" --skills-only >/dev/null
  run install.sh "$R" --upgrade
  check "from v1.2.0: --upgrade brings in the new docs" cmp "$KIT/templates/claude-md-starter.md" "$R/playbook/templates/claude-md-starter.md"
  check "from v1.2.0: no old name is left" not grep -rqiE "claude.?playbook.?kit" "$R"
  run uninstall.sh "$R" --force
  check "from v1.2.0: uninstall restores the project exactly" same "$orig" "$(tree "$R")"
else
  echo "skip from v1.2.0: the tag isn't in this checkout"
fi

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
