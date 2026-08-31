# Rendering notes

## Standard build

Run all renderers from the cloned work copy:

```bash
nix develop -c ./scripts/render-all.sh
```

The template writes generated files to `build/`.

The flake includes `poppler-utils`; TikZ rendering can therefore produce PDF, SVG, and PNG without a separate
`nix shell` invocation. The repository's `render-all.sh` performs all three conversions.

## Mermaid and Chrome Headless Shell

`mermaid-cli` launches a browser through Puppeteer. On Apple Silicon, Nixpkgs Chromium may be unavailable for the host platform. Do not add unsupported `chromium` to `flake.nix`.

First check the standard cache:

```bash
fd -a -t x '^chrome-headless-shell$' "${XDG_CACHE_HOME:-$HOME/.cache}/puppeteer"
```

If absent and the user approves a network download, use the Puppeteer binary bundled with the active `mmdc` package:

```bash
MMDC="$(command -v mmdc)"
MERMAID_ROOT="$(cd "$(dirname "$MMDC")/.." && pwd)"
fd -a -t f -t l '^puppeteer$' "$MERMAID_ROOT" | rg '/node_modules/\.bin/puppeteer$'
```

Run the discovered executable:

```bash
/discovered/node_modules/.bin/puppeteer browsers install chrome-headless-shell
```

This installs the browser under `~/.cache/puppeteer`; record that fact in the final response. After installation, `mmdc` normally discovers it automatically.

## TikZ

Compile with LuaLaTeX. For portable Chinese fonts, prefer:

```tex
\usepackage[fontset=fandol]{ctex}
```

Keep compile logs under `build/logs/`, remove `.aux` and `.log` files from the artifact directory, and preserve PDFs.

For a focused TikZ build:

```bash
mkdir -p build/tikz build/logs
lualatex -interaction=nonstopmode -halt-on-error \
  -output-directory=build/tikz input.tex >build/logs/input-lualatex.log 2>&1
pdftocairo -svg build/tikz/input.pdf build/tikz/input.svg
pdftocairo -png -singlefile -r 180 build/tikz/input.pdf build/tikz/input
```

Open the PNG after rendering and inspect it visually. A successful LuaLaTeX exit and a valid PDF do not detect label
collisions, clipped callouts, unreadably short bars, or a layout that drifted from the previous diagram in a series.

## Validation commands

```bash
fd -t f -e svg -e pdf . build -x file
fd -t f -S 0b . build
```
