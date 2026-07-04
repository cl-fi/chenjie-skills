#!/usr/bin/env bash
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
SCOPE="global"
PROJECT_DIR="$(pwd)"
ARG_COUNT="$#"

usage() {
  cat <<'EOF'
Usage:
  ./scripts/link-skills.sh [--scope global|project] [--project-dir PATH]

Scopes:
  global   Available across projects in Codex and Claude Code:
           $HOME/.agents/skills and $HOME/.claude/skills
  project  Available only inside one project:
           <project-dir>/.agents/skills and <project-dir>/.claude/skills

Options:
  --project-dir PATH  Project directory for project scope. Defaults to the
                      directory where the command is run.
  -h, --help          Show this help.

This script only creates or updates symlinks. It skips existing non-symlink
files or directories instead of deleting them.
EOF
}

prompt_for_scope() {
  echo "Install chenjie-skills"
  echo

  while true; do
    echo "Choose install scope:"
    echo "  1) global  - available across projects in Codex and Claude Code"
    echo "  2) project - available only inside one project"
    echo "  q) cancel"
    printf "Selection [1]: "

    if ! IFS= read -r choice; then
      echo
      echo "cancelled"
      exit 1
    fi

    case "${choice:-1}" in
      1|g|global)
        SCOPE="global"
        break
        ;;
      2|p|project)
        SCOPE="project"
        printf "Project directory [%s]: " "$PROJECT_DIR"
        if ! IFS= read -r project_input; then
          echo
          echo "cancelled"
          exit 1
        fi
        if [ -n "$project_input" ]; then
          PROJECT_DIR="$project_input"
        fi
        break
        ;;
      q|Q|quit|cancel)
        echo "cancelled"
        exit 0
        ;;
      *)
        echo "Please choose 1, 2, or q."
        echo
        ;;
    esac
  done
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --scope)
      if [ "$#" -lt 2 ]; then
        echo "error: --scope requires a value" >&2
        exit 2
      fi
      SCOPE="$2"
      shift 2
      ;;
    --scope=*)
      SCOPE="${1#*=}"
      shift
      ;;
    --project-dir)
      if [ "$#" -lt 2 ]; then
        echo "error: --project-dir requires a path" >&2
        exit 2
      fi
      PROJECT_DIR="$2"
      shift 2
      ;;
    --project-dir=*)
      PROJECT_DIR="${1#*=}"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "error: unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [ "$ARG_COUNT" -eq 0 ] && [ -t 0 ] && [ -t 1 ]; then
  prompt_for_scope
fi

case "$SCOPE" in
  global|project) ;;
  *)
    echo "error: --scope must be global or project" >&2
    exit 2
    ;;
esac

if [ "$SCOPE" = "project" ]; then
  PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"
fi

DESTS=()
if [ "$SCOPE" = "global" ]; then
  DESTS+=("$HOME/.agents/skills" "$HOME/.claude/skills")
fi
if [ "$SCOPE" = "project" ]; then
  DESTS+=("$PROJECT_DIR/.agents/skills" "$PROJECT_DIR/.claude/skills")
fi

names=()
srcs=()
while IFS= read -r -d '' skill_md; do
  src="$(dirname "$skill_md")"
  names+=("$(basename "$src")")
  srcs+=("$src")
done < <(find "$REPO/skills" -name SKILL.md -not -path '*/node_modules/*' -print0 | sort -z)

skipped=0

for DEST in "${DESTS[@]}"; do
  mkdir -p "$DEST"

  for i in "${!names[@]}"; do
    name="${names[$i]}"
    src="${srcs[$i]}"
    target="$DEST/$name"

    if [ -L "$target" ]; then
      ln -sfn "$src" "$target"
      echo "updated $name -> $src ($DEST)"
    elif [ -e "$target" ]; then
      echo "skipped $target: exists and is not a symlink" >&2
      skipped=1
    else
      ln -s "$src" "$target"
      echo "linked $name -> $src ($DEST)"
    fi
  done
done

if [ "$skipped" -ne 0 ]; then
  echo "Some skills were skipped because a non-symlink file or directory already exists." >&2
  echo "Move those paths aside manually if you want this script to manage them." >&2
  exit 1
fi
