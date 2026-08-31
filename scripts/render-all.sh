#!/usr/bin/env bash
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$ROOT/build"
FAILED=0

mkdir -p "$BUILD/mermaid" "$BUILD/dot" "$BUILD/plantuml" "$BUILD/tikz"
mkdir -p "$BUILD/logs"

run() {
  printf '==> %s\n' "$*"
  if ! "$@"; then
    printf 'FAILED: %s\n' "$*" >&2
    FAILED=1
  fi
}

if command -v mmdc >/dev/null 2>&1; then
  for src in "$ROOT"/examples/mermaid/*.mmd; do
    name="$(basename "${src%.mmd}")"
    run mmdc -i "$src" -o "$BUILD/mermaid/$name.svg" -b transparent
  done
else
  printf 'SKIP: mmdc 不在 PATH 中\n' >&2
fi

if command -v dot >/dev/null 2>&1; then
  for src in "$ROOT"/examples/dot/*.dot; do
    name="$(basename "${src%.dot}")"
    run dot -Tsvg "$src" -o "$BUILD/dot/$name.svg"
  done
else
  printf 'SKIP: dot 不在 PATH 中\n' >&2
fi

if command -v plantuml >/dev/null 2>&1; then
  for src in "$ROOT"/examples/plantuml/*.puml; do
    run plantuml -charset UTF-8 -tsvg -o "$BUILD/plantuml" "$src"
  done
else
  printf 'SKIP: plantuml 不在 PATH 中\n' >&2
fi

if command -v lualatex >/dev/null 2>&1; then
  for src in "$ROOT"/examples/tikz/*.tex; do
    name="$(basename "${src%.tex}")"
    printf '==> lualatex %s\n' "$src"
    if ! lualatex \
        -interaction=nonstopmode \
        -halt-on-error \
        -output-directory="$BUILD/tikz" \
        "$src" >"$BUILD/logs/$name-lualatex.log" 2>&1; then
      printf 'FAILED: lualatex %s（详见 %s）\n' \
        "$src" "$BUILD/logs/$name-lualatex.log" >&2
      tail -n 20 "$BUILD/logs/$name-lualatex.log" >&2
      FAILED=1
      continue
    fi

    if command -v pdftocairo >/dev/null 2>&1; then
      run pdftocairo -svg \
        "$BUILD/tikz/$name.pdf" "$BUILD/tikz/$name.svg"
      run pdftocairo -png -singlefile -r 180 \
        "$BUILD/tikz/$name.pdf" "$BUILD/tikz/$name"
    else
      printf 'FAILED: pdftocairo 不在 PATH 中，无法生成 TikZ SVG/PNG\n' >&2
      FAILED=1
    fi
  done
  rm -f "$BUILD"/tikz/*.aux "$BUILD"/tikz/*.log
else
  printf 'SKIP: lualatex 不在 PATH 中\n' >&2
fi

if (( FAILED != 0 )); then
  printf '\n至少一个示例渲染失败。\n' >&2
  exit 1
fi

printf '\n渲染完成，产物位于 %s\n' "$BUILD"
