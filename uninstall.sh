#!/usr/bin/env bash
#
# uninstall.sh — remove Agentic Playbook Kit from a project
#
#   bash uninstall.sh [TARGET_DIR] [flags]
#
# Removes only what install.sh recorded in playbook/.kit-manifest. Files you
# edited since then stay, and so does everything the kit didn't write.
#
# Flags:
#   --dry-run        Show what would be removed; change nothing
#   --keep-project   Keep all of playbook/; remove only the skills and the rule file
#   --force          Remove without confirmation (edited files still stay)
#   --skills-only    Remove a --skills-only install. If the kit is also in
#                    .claude/, that install and playbook/ stay
#
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
TARGET="$PWD"; DRYRUN=0; KEEP_PROJECT=0; FORCE=0; SKILLS_ONLY=0
while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRYRUN=1; shift ;;
    --keep-project) KEEP_PROJECT=1; shift ;;
    --force) FORCE=1; shift ;;
    --skills-only) SKILLS_ONLY=1; shift ;;
    -h|--help) sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) echo "Unknown flag: $1" >&2; exit 2 ;;
    *) TARGET="$1"; shift ;;
  esac
done

[ -d "$TARGET" ] || { echo "uninstall: $TARGET is not a folder." >&2; exit 2; }
TARGET="$(cd "$TARGET" && pwd)"
if [ "$SRC" = "$TARGET" ]; then
  echo "uninstall: refusing to uninstall the kit from its own checkout." >&2
  exit 2
fi

MANIFEST="$TARGET/playbook/.kit-manifest"
if [ ! -f "$MANIFEST" ]; then
  echo "uninstall: no playbook/.kit-manifest in $TARGET, so there is nothing to remove."
  exit 0
fi

# Both installs share playbook/ and the manifest, so --skills-only leaves those
# alone while the .claude/ install still uses them.
SHARED=0
if [ "$SKILLS_ONLY" = "1" ]; then
  has_agents=0
  while read -r _ _ rel; do
    [ -f "$TARGET/$rel" ] || continue
    case "$rel" in .claude/*) SHARED=1 ;; .agents/*) has_agents=1 ;; esac
  done < "$MANIFEST"
  if [ "$SHARED" = "1" ] && [ "$has_agents" = "0" ]; then
    echo "uninstall: no --skills-only install in $TARGET, only the one in .claude/. Nothing was removed."
    echo "To remove that one, run uninstall without --skills-only."
    exit 0
  fi
fi

echo ""
echo "Agentic Playbook Kit uninstall → $TARGET"
[ "$DRYRUN" = "1" ] && echo "  (dry run)"
echo ""
to_remove=()
while read -r crc size rel; do
  # Only paths the kit can write, whatever the manifest says.
  case "$rel" in
    *..*) continue ;;
    playbook/*) [ "$KEEP_PROJECT" = "0" ] || continue ;;
    .claude/skills/playbook-*|.agents/skills/playbook-*|.claude/rules/playbook.md) ;;
    .agents/kits/playbook-kit/VERSION) ;;
    *) continue ;;
  esac
  if [ "$SHARED" = "1" ]; then
    case "$rel" in .agents/*) ;; *) continue ;; esac
  fi
  [ -f "$TARGET/$rel" ] || continue
  if [ "$(cksum < "$TARGET/$rel")" != "$crc $size" ]; then
    echo "  keep (you edited it)  $rel"; continue
  fi
  echo "  remove  $rel"
  to_remove+=( "$rel" )
done < "$MANIFEST"

if [ "$DRYRUN" = "1" ]; then echo ""; echo "Dry run — nothing removed."; exit 0; fi
if [ "$FORCE" = "0" ]; then
  printf "\nProceed? [y/N] "; read -r ans || ans=n
  case "$ans" in y|Y|yes) ;; *) echo "Aborted."; exit 0 ;; esac
fi

for rel in ${to_remove[@]+"${to_remove[@]}"}; do rm -f "${TARGET:?}/${rel:?}"; done
if [ "$SHARED" = "1" ]; then
  # Unlist what was just removed; the .claude/ install keeps its manifest.
  kept="$(while read -r crc size rel; do
    [ -f "$TARGET/$rel" ] && echo "$crc $size $rel"
  done < "$MANIFEST" || true)"
  printf '%s\n' "$kept" > "$MANIFEST"
else
  rm -f "${TARGET:?}/playbook/.kit-manifest"
fi
# Drop the folders the kit created, but only once they are empty.
for d in "$TARGET"/playbook/* "$TARGET/playbook" "$TARGET"/.claude/skills/playbook-* \
  "$TARGET/.claude/skills" "$TARGET/.claude/rules" "$TARGET/.claude" \
  "$TARGET"/.agents/skills/playbook-* "$TARGET/.agents/skills" \
  "$TARGET/.agents/kits/playbook-kit" "$TARGET/.agents/kits" "$TARGET/.agents"; do
  if [ -d "$d" ]; then rmdir "$d" 2>/dev/null || true; fi
done
echo ""
echo "Removed."
