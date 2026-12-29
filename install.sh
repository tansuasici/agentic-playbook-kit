#!/usr/bin/env bash
#
# install.sh — Agentic Playbook Kit installer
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
#   --skills-only For agents that read .agents/skills/: write playbook/ and
#                 .agents/ (the skills, and the kit's version) only, nothing
#                 under .claude/
#   --upgrade     Update files you haven't edited since they were installed
#   --gitignore   Add the kit's files to the target's .gitignore (keep the kit local)
#   --dry-run     Print what would happen; change nothing
#   --force       Replace every kit file, including ones you edited; a skill
#                 folder the kit didn't install is never replaced
#
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
TARGET="$PWD"
UPGRADE=0; GITIGNORE=0; DRYRUN=0; FORCE=0; SKILLS_ONLY=0

while [ $# -gt 0 ]; do
  case "$1" in
    --skills-only) SKILLS_ONLY=1; shift ;;
    --upgrade) UPGRADE=1; shift ;;
    --gitignore) GITIGNORE=1; shift ;;
    --dry-run) DRYRUN=1; shift ;;
    --force) FORCE=1; shift ;;
    -h|--help) sed -n '2,22p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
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
  echo "  bash /path/to/agentic-playbook-kit/install.sh \"\$PWD\"" >&2
  exit 2
fi

# The manifest lists what the kit installed, with a checksum per file. Upgrades
# and uninstall use it to leave alone what you wrote or edited.
MANIFEST="$TARGET/playbook/.kit-manifest"
installed() { # installed PREFIX → does the manifest list a file under it?
  [ -f "$MANIFEST" ] && awk -v p="$1" 'index($3, p) == 1 { f = 1 } END { exit !f }' "$MANIFEST"
}

# Which skills to write: .claude/ (default) or .agents/ (--skills-only). An
# upgrade also refreshes the other set, but never adds a set you didn't install.
CLAUDE_SET=1; AGENTS_SET=0
if [ "$SKILLS_ONLY" = "1" ]; then
  CLAUDE_SET=0; AGENTS_SET=1
elif [ "$UPGRADE" = "1" ] && installed ".agents/"; then
  AGENTS_SET=1
  installed ".claude/" || CLAUDE_SET=0
fi

folders=( playbook )
[ "$CLAUDE_SET" = "0" ] || folders+=( .claude .claude/skills .claude/rules )
[ "$AGENTS_SET" = "0" ] || folders+=( .agents .agents/skills .agents/kits .agents/kits/playbook-kit )
for d in "${folders[@]}"; do
  if [ -e "$TARGET/$d" ] && [ ! -d "$TARGET/$d" ]; then
    echo "install: $TARGET/$d is a file, and the kit needs a folder there. Nothing was changed." >&2
    exit 2
  fi
done
if [ "$AGENTS_SET" = "1" ] && [ -d "$TARGET/.agents/skills" ]; then
  case "$(cd "$TARGET/.agents/skills" && pwd -P)/" in
    "$(cd "$TARGET" && pwd -P)/.claude/"*)
      echo "install: .agents/skills links into .claude/, which --skills-only must not touch. Nothing was changed." >&2
      echo "Run init without --skills-only: the skills it writes are visible through that link." >&2
      exit 2 ;;
  esac
fi

NEW_MANIFEST="$(mktemp)"
RENDERED="$(mktemp)"
trap 'rm -f "${NEW_MANIFEST:?}" "${RENDERED:?}"' EXIT

say() { printf '%s\n' "$1"; }
sum() { cksum < "$1"; }  # "crc size", the same on macOS and Linux
recorded() { # recorded REL → the checksum in the manifest, or nothing
  [ -f "$MANIFEST" ] || return 0
  awk -v p="$1" '$3 == p { print $1 " " $2 }' "$MANIFEST"
}
record() { printf '%s %s\n' "$1" "$2" >> "$NEW_MANIFEST"; }

VERSION_REL=".agents/kits/playbook-kit/VERSION"
KEPT=0; CLASHES=0
put() { # put SRC_FILE TARGET_REL
  local from="$1" rel="$2" to="$TARGET/$2" was now why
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

# The .agents/ copy of a skill: no plugin to fall back on, so every path is
# written out under playbook/.
render_agents_skill() { # render_agents_skill SRC_FILE → stdout
  # shellcheck disable=SC2016  # literal backticks and ${...}
  sed -E \
    -e 's#`(process|conventions|architecture|templates|checklists)/#`playbook/\1/#g' \
    -e 's#^Use `playbook/` in the project when it exists: .*#In `playbook/` at the project root. They are the team'"'"'s own copy and may be edited.#' \
    "$1"
}

put_skills() { # put_skills TARGET_SKILLS_DIR
  local base="$1" f name rel from
  while IFS= read -r f; do
    name="$(basename "$(dirname "$f")")"; rel="$base/$name/SKILL.md"; from="$f"
    if [ "$base" = ".agents/skills" ]; then
      render_agents_skill "$f" > "$RENDERED"; from="$RENDERED"
    fi
    # A folder of that name the kit didn't install belongs to you or another kit.
    if [ -e "$TARGET/$base/$name" ] && ! installed "$base/$name/" && ! cmp -s "$from" "$TARGET/$rel"; then
      say "  WARNING: name clash, not installed: $base/$name/ already exists and isn't this kit's"
      CLASHES=$((CLASHES + 1)); continue
    fi
    put "$from" "$rel"
  done < <(find "$SRC/.claude/skills" -type f -path '*/playbook-*/SKILL.md' | sort)
}

say ""
say "Agentic Playbook Kit → $TARGET"
say "  source: $SRC"
[ "$DRYRUN" = "1" ] && say "  (dry run — no changes)"
say ""

for dir in process conventions architecture templates checklists; do
  while IFS= read -r f; do
    put "$f" "playbook/${f#"$SRC"/}"
  done < <(find "$SRC/$dir" -type f -name '*.md' | sort)
done
if [ "$CLAUDE_SET" = "1" ]; then
  put_skills ".claude/skills"
  put "$SRC/rules/playbook.md" ".claude/rules/playbook.md"
fi
if [ "$AGENTS_SET" = "1" ]; then
  put_skills ".agents/skills"
  # The version of the skills above, the number only. A plain re-run keeps older
  # skills, so it keeps their number, and adds none to an install without one.
  if [ -e "$TARGET/$VERSION_REL" ] || [ "$UPGRADE$FORCE" != "00" ] || ! installed ".agents/skills/"; then
    sed 's/[[:space:]]*#.*//' "$SRC/VERSION" > "$RENDERED"
    put "$RENDERED" "$VERSION_REL"
  fi
fi

# The rest of the old manifest: files this run didn't handle stay listed, and
# --upgrade removes the ones the kit no longer ships.
if [ -f "$MANIFEST" ]; then
  while read -r crc size rel; do
    case "$rel" in
      *..*) continue ;;
      playbook/*) from="${rel#playbook/}" ;;
      .claude/skills/playbook-*) from="$rel" ;;
      .agents/skills/playbook-*) from=".claude/${rel#.agents/}" ;;
      "$VERSION_REL") from="VERSION" ;;
      .claude/rules/playbook.md) from="rules/playbook.md" ;;
      *) continue ;;
    esac
    awk -v p="$rel" '$3 == p { f = 1 } END { exit !f }' "$NEW_MANIFEST" && continue
    [ -e "$TARGET/$rel" ] || continue
    if [ ! -e "$SRC/$from" ] && [ "$UPGRADE" = "1" ] && [ "$(sum "$TARGET/$rel")" = "$crc $size" ]; then
      if [ "$DRYRUN" = "1" ]; then say "  would remove (no longer in the kit)  $rel"
      else rm -f "${TARGET:?}/${rel:?}"; say "  removed (no longer in the kit)  $rel"; fi
    else
      record "$crc $size" "$rel"
    fi
  done < "$MANIFEST"
fi

if [ "$DRYRUN" = "1" ]; then say ""; say "Dry run — nothing changed."; exit 0; fi
mkdir -p "$TARGET/playbook"
sort -k3 "$NEW_MANIFEST" > "$MANIFEST"

if [ "$GITIGNORE" = "1" ]; then
  GI="$TARGET/.gitignore"
  if [ -s "$GI" ] && [ -n "$(tail -c 1 "$GI")" ]; then echo >> "$GI"; fi
  lines=( "playbook/" )
  [ "$CLAUDE_SET" = "0" ] || lines+=( ".claude/skills/playbook-*/" ".claude/rules/playbook.md" )
  [ "$AGENTS_SET" = "0" ] || lines+=( ".agents/skills/playbook-*/" ".agents/kits/playbook-kit/" )
  for line in "${lines[@]}"; do
    grep -qxF "$line" "$GI" 2>/dev/null || echo "$line" >> "$GI"
  done
  say "  updated .gitignore"
fi

say ""
[ "$KEPT" = "0" ] || say "$KEPT existing file(s) kept as they were (listed above)."
[ "$CLASHES" = "0" ] || say "$CLASHES skill(s) not installed because of a name clash (listed above). Rename your folder and rerun to get them."
say "Done. Next steps:"
if [ "$CLAUDE_SET" = "1" ]; then
  say "  1. Start a Claude Code session. .claude/rules/playbook.md points Claude at playbook/."
else
  say "  1. Start your agent. It finds the playbook-* skills in .agents/skills/."
fi
say "  2. Edit the files in playbook/ to match your team; --upgrade keeps your edits."
if [ "$CLAUDE_SET" = "1" ] && [ ! -e "$TARGET/CLAUDE.md" ]; then
  say "  3. No CLAUDE.md here yet? playbook/templates/claude-md-starter.md is a starting point."
fi
say ""
