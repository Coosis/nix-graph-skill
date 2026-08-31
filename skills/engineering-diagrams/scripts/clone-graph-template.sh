#!/usr/bin/env bash
set -euo pipefail

if (( $# != 2 )); then
  printf 'usage: %s TEMPLATE_REPO WORK_COPY\n' "$0" >&2
  exit 2
fi

template="$1"
work_copy="$2"

git -C "$template" rev-parse --is-inside-work-tree >/dev/null

if [[ -e "$work_copy" ]]; then
  printf 'destination already exists: %s\n' "$work_copy" >&2
  exit 1
fi

printf '%s\n' '--- canonical template status before clone ---'
template_status="$(git -C "$template" status --short)"
printf '%s\n' "$template_status"

if [[ -n "$template_status" ]]; then
  printf '%s\n' \
    'WARNING: git clone copies committed HEAD only; the canonical working-tree changes listed above will not be included.' \
    >&2
fi

git clone --no-hardlinks "$template" "$work_copy"

if ! git -C "$work_copy" grep -q 'poppler-utils' HEAD -- flake.nix; then
  printf '%s\n' \
    'cloned template is missing poppler-utils; update the committed canonical template before rendering TikZ' \
    >&2
  exit 1
fi

printf 'working clone: %s\n' "$work_copy"
printf 'canonical template: %s (do not modify)\n' "$template"
