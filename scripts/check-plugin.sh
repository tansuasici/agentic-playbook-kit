#!/usr/bin/env bash
#
# check-plugin.sh — assert the plugin and the npm package match what they load.
#
# This script fails if:
#   - plugin.json declares `agents` or `hooks` (Claude Code loads those from
#     default paths; this kit has neither)
#   - the version differs between VERSION, package.json, plugin.json,
#     marketplace.json and the release-please manifest
#   - a .claude/skills/<name>/SKILL.md lacks `name: <name>` or a one-line
#     `description:` (what `cpk skills` and Claude Code read)
#   - a skill or rules/playbook.md points at a doc that doesn't exist, or a doc
#     isn't listed in any skill
#
# Usage:
#   ./scripts/check-plugin.sh

set -euo pipefail
cd "$(dirname "$0")/.."

python3 - <<'PY'
import glob, json, os, re, sys

ok = True
def fail(msg):
    global ok
    ok = False
    print("FAIL " + msg)

plugin = json.load(open(".claude-plugin/plugin.json"))
market = json.load(open(".claude-plugin/marketplace.json"))
for key in ("agents", "hooks"):
    if key in plugin:
        fail(f"plugin.json declares `{key}`; remove the key")

versions = {
    "VERSION": open("VERSION").read().split("#")[0].strip(),
    "package.json": json.load(open("package.json"))["version"],
    "plugin.json": plugin["version"],
    "marketplace.json metadata": market["metadata"]["version"],
    "marketplace.json plugin": market["plugins"][0]["version"],
    ".release-please-manifest.json": json.load(open(".release-please-manifest.json"))["."],
}
if len(set(versions.values())) != 1:
    fail(f"versions differ: {versions}")
else:
    print(f"ok   version {versions['VERSION']} everywhere")

dirs = ("process", "conventions", "architecture", "templates", "checklists")
docs = {f for d in dirs for f in glob.glob(f"{d}/*.md")}
listed = set()
skills = sorted(glob.glob(".claude/skills/*/SKILL.md"))
if not skills:
    fail("no skills found")
for path in skills:
    name = path.split("/")[-2]
    text = open(path).read()
    m = re.match(r"---\n(.*?)\n---\n", text, re.S)
    front = m.group(1).split("\n") if m else []
    if f"name: {name}" not in front:
        fail(f"{path}: frontmatter needs `name: {name}`")
    if not any(re.match(r"description: *[^ >|]", line) for line in front):
        fail(f"{path}: frontmatter needs a one-line `description:`")
    refs = set(re.findall(r"`((?:%s)/[\w-]+\.md)`" % "|".join(dirs), text))
    for ref in sorted(refs - docs):
        fail(f"{path}: {ref} doesn't exist")
    listed |= refs
    print(f"ok   skill {name} ({len(refs)} docs)")
for doc in sorted(docs - listed):
    fail(f"{doc} isn't listed in any skill; add a row to one")

for d in re.findall(r"`playbook/([\w-]+)/`", open("rules/playbook.md").read()):
    if not os.path.isdir(d):
        fail(f"rules/playbook.md: {d}/ doesn't exist")

sys.exit(0 if ok else 1)
PY
