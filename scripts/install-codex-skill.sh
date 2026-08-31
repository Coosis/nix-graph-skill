#!/usr/bin/env bash
set -euo pipefail

if (( $# > 1 )); then
  printf 'usage: %s [SKILLS_DIR]\n' "$0" >&2
  exit 2
fi

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
skill_source="$repo_root/skills/engineering-diagrams"
skills_dir="${1:-${CODEX_HOME:-$HOME/.codex}/skills}"
skill_target="$skills_dir/engineering-diagrams"

if [[ ! -f "$skill_source/SKILL.md" ]]; then
  printf 'bundled skill is incomplete: %s\n' "$skill_source" >&2
  exit 1
fi

mkdir -p "$skills_dir"

if [[ -L "$skill_target" ]]; then
  current_target="$(readlink "$skill_target")"
  if [[ "$current_target" == "$skill_source" ]]; then
    printf 'already installed: %s -> %s\n' "$skill_target" "$skill_source"
    exit 0
  fi

  printf 'refusing to replace existing symlink: %s -> %s\n' "$skill_target" "$current_target" >&2
  exit 1
fi

if [[ -e "$skill_target" ]]; then
  printf 'refusing to replace existing skill: %s\n' "$skill_target" >&2
  exit 1
fi

ln -s "$skill_source" "$skill_target"
printf 'installed: %s -> %s\n' "$skill_target" "$skill_source"
printf '%s\n' 'Keep this graph repository clone at its current path so the skill link remains valid.'
