#!/usr/bin/env bash
#
# install.sh — Claude Playbook Kit installer
#
# Copies the playbook into a project. Run from inside a kit checkout:
#
#   bash install.sh [TARGET_DIR] [flags]
#
# It writes playbook/ (the docs), .claude/skills/playbook-*/ and
# .claude/rules/playbook.md (which points Claude at the docs), and nothing else.
# Your CLAUDE.md is never touched.
#
# Flags:
#   --upgrade     Update files you haven't edited since they were installed
#   --gitignore   Add the kit's files to the target's .gitignore (keep the kit local)
#   --dry-run     Print what would happen; change nothing
#   --force       Replace every kit file, including ones you edited
#
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
TARGET="$PWD"
UPGRADE=0; GITIGNORE=0; DRYRUN=0; FORCE=0

while [ $# -gt 0 ]; do
  case "$1" in
    --upgrade) UPGRADE=1; shift ;;
    --gitignore) GITIGNORE=1; shift ;;
    --dry-run) DRYRUN=1; shift ;;
    --force) FORCE=1; shift ;;
    -h|--help) sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) echo "Unknown flag: $1" >&2; exit 2 ;;
    *) TARGET="$1"; shift ;;
  esac
done

if [ ! -d "$TARGET" ]; then
  if [ "$DRYRUN" = "1" ]; then
    echo "install: $TARGET doesn't exist yet; the kit would be installed into a new folder there."; exit 0
  fi
  mkdir -p "$TARGET"
fi
TARGET="$(cd "$TARGET" && pwd)"
if [ "$SRC" = "$TARGET" ]; then
  echo "install: refusing to install the kit into itself ($SRC)." >&2
  echo "Run this from your project, pointing at a kit checkout:" >&2
  echo "  bash /path/to/claude-playbook-kit/install.sh \"\$PWD\"" >&2
  exit 2
fi
for d in playbook .claude .claude/skills .claude/rules; do
  if [ -e "$TARGET/$d" ] && [ ! -d "$TARGET/$d" ]; then
    echo "install: $TARGET/$d is a file, and the kit needs a folder there. Nothing was changed." >&2
    exit 2
  fi
done

# The manifest lists what the kit installed, with a checksum per file. Upgrades
# and uninstall use it to leave alone what you wrote or edited.
MANIFEST="$TARGET/playbook/.kit-manifest"
NEW_MANIFEST="$(mktemp)"
trap 'rm -f "${NEW_MANIFEST:?}"' EXIT

say() { printf '%s\n' "$1"; }
sum() { cksum < "$1"; }  # "crc size", the same on macOS and Linux
recorded() { # recorded REL → the checksum in the manifest, or nothing
  [ -f "$MANIFEST" ] || return 0
  awk -v p="$1" '$3 == p { print $1 " " $2 }' "$MANIFEST"
}
record() { printf '%s %s\n' "$1" "$2" >> "$NEW_MANIFEST"; }

KEPT=0
put() { # put SRC_REL TARGET_REL
  local from="$SRC/$1" rel="$2" to="$TARGET/$2" was now why
  if [ -e "$to" ]; then
    if cmp -s "$from" "$to"; then
      record "$(sum "$to")" "$rel"; return 0
    fi
    was="$(recorded "$rel")"; now="$(sum "$to")"
    if [ "$FORCE" = "0" ] && { [ "$UPGRADE" = "0" ] || [ "$was" != "$now" ]; }; then
      if [ -z "$was" ]; then why="yours, not the kit's"
      elif [ "$was" != "$now" ]; then why="you edited it"
      else why="use --upgrade to update"; fi
      say "  kept ($why)  $rel"
      KEPT=$((KEPT + 1))
      [ -z "$was" ] || record "$was" "$rel"
      return 0
    fi
  fi
  if [ "$DRYRUN" = "1" ]; then say "  would copy  $rel"; return 0; fi
  mkdir -p "$(dirname "$to")"
  cp "$from" "$to"
  record "$(sum "$to")" "$rel"
  say "  copied  $rel"
}

say ""
say "Claude Playbook Kit → $TARGET"
say "  source: $SRC"
[ "$DRYRUN" = "1" ] && say "  (dry run — no changes)"
say ""

for dir in process conventions architecture templates checklists; do
  while IFS= read -r f; do
    rel="${f#"$SRC"/}"; put "$rel" "playbook/$rel"
  done < <(find "$SRC/$dir" -type f -name '*.md' | sort)
done
while IFS= read -r f; do
  rel="${f#"$SRC"/}"; put "$rel" "$rel"
done < <(find "$SRC/.claude/skills" -type f -path '*/playbook-*/*.md' | sort)
put "rules/playbook.md" ".claude/rules/playbook.md"

# Files an earlier version installed and this one no longer ships.
if [ -f "$MANIFEST" ]; then
  while read -r crc size rel; do
    case "$rel" in
      *..*) continue ;;
      playbook/*) from="${rel#playbook/}" ;;
      .claude/skills/playbook-*) from="$rel" ;;
      *) continue ;;
    esac
    [ -e "$SRC/$from" ] && continue
    [ -e "$TARGET/$rel" ] || continue
    if [ "$UPGRADE" = "1" ] && [ "$(sum "$TARGET/$rel")" = "$crc $size" ]; then
      if [ "$DRYRUN" = "1" ]; then say "  would remove (no longer in the kit)  $rel"
      else rm -f "${TARGET:?}/${rel:?}"; say "  removed (no longer in the kit)  $rel"; fi
    else
      record "$crc $size" "$rel"
    fi
  done < "$MANIFEST"
fi

if [ "$DRYRUN" = "1" ]; then say ""; say "Dry run — nothing changed."; exit 0; fi
mkdir -p "$TARGET/playbook"
cp "$NEW_MANIFEST" "$MANIFEST"

if [ "$GITIGNORE" = "1" ]; then
  GI="$TARGET/.gitignore"
  if [ -s "$GI" ] && [ -n "$(tail -c 1 "$GI")" ]; then echo >> "$GI"; fi
  for line in "playbook/" ".claude/skills/playbook-*/" ".claude/rules/playbook.md"; do
    grep -qxF "$line" "$GI" 2>/dev/null || echo "$line" >> "$GI"
  done
  say "  updated .gitignore"
fi

say ""
[ "$KEPT" = "0" ] || say "$KEPT existing file(s) kept as they were (listed above)."
say "Done. Next steps:"
say "  1. Start a Claude Code session. .claude/rules/playbook.md points Claude at playbook/."
say "  2. Edit the files in playbook/ to match your team; --upgrade keeps your edits."
if [ ! -e "$TARGET/CLAUDE.md" ]; then
  say "  3. No CLAUDE.md here yet? playbook/templates/claude-md-starter.md is a starting point."
fi
say ""
