---
name: engineering-diagrams
description: "Create, edit, render, and validate engineering diagrams with Mermaid, Graphviz DOT, PlantUML, and TikZ/LuaLaTeX. Use for software architecture, module design, process flows, data flows and lineage, interaction and sequence diagrams, state machines, dependency graphs, domain models, and deployment topology. Use the canonical graph template repository as a read-only source unless the user explicitly asks to maintain the template itself; for normal diagram work, first git-clone it to a separate working directory."
---

# Engineering Diagrams

## Protect the canonical template

Treat the original `graph/` repository as immutable during normal diagram work. The only exception is an explicit
user request to maintain or fix the template repository itself. In that maintenance case, record the initial status,
edit only the requested template/tooling files, test from a fresh clone, and report the resulting canonical changes.

1. Locate the canonical repository. Prefer an explicit path from the user; otherwise look for a nearby Git repository named `graph`.
2. Confirm it is a Git worktree with `git -C <template> rev-parse --is-inside-work-tree`.
3. Record `git -C <template> status --short` before starting.
4. Clone it with the bundled helper so dirty-template and toolchain problems are reported consistently:

```bash
/path/to/engineering-diagrams/scripts/clone-graph-template.sh \
  /path/to/graph /path/to/work-copy
```

Use `--no-hardlinks` for local clones so the work copy does not share object files with the template. Never use `cp -R`, never edit through symlinks, and never run formatters, renderers, or cleanup commands in the canonical repository.

A local clone contains the canonical repository's committed `HEAD`, not uncommitted working-tree changes. If the
helper reports a dirty canonical repository, do not assume those changes exist in the work copy. During explicit
template maintenance, commit the reviewed tooling fix before validating it from a fresh clone when the user has
authorized repository maintenance; otherwise test by applying the reviewed patch in the work copy and clearly report
that it is not yet part of the cloneable template.

If the user requests output in another project, clone to a temporary/work directory, modify there, then copy only the requested source diagrams and generated artifacts into the destination.

Before finishing, compare the canonical repository's status with the recorded status. Do not reset or clean pre-existing user changes.

## Choose the format

- Use **Mermaid** for Markdown-oriented documentation and quick architecture, flow, data-flow, sequence, and state diagrams.
- Use **Graphviz DOT** for dependency graphs, data lineage, large topologies, clusters, and generated graphs.
- Use **PlantUML** for sequence, component, deployment, class/domain, and activity diagrams.
- Use **TikZ** for publication-quality output and precise layout. Compile with **LuaLaTeX**, never XeLaTeX.

Read `references/diagram-selection.md` when the choice is ambiguous. Read the cloned `README.md` and `STYLE_GUIDE.md` before creating or substantially revising diagrams.

## Work from examples

In the clone, select the nearest file under:

- `examples/mermaid/`
- `examples/dot/`
- `examples/plantuml/`
- `examples/tikz/`

Copy or rename the example, then replace its domain content. Preserve the shared color and edge semantics unless the target project defines its own visual language.

Keep each diagram focused on one main question. Prefer 7–12 primary nodes in an overview and split dense diagrams into overview and detail views.

## Render and validate

Enter the cloned repository's Nix environment:

```bash
cd /path/to/work-copy
nix develop -c ./scripts/render-all.sh
```

For a focused build, run the corresponding command inside `nix develop`:

```bash
nix develop -c mkdir -p build/tikz build/logs
nix develop -c mmdc -i input.mmd -o output.svg -b transparent
nix develop -c dot -Tsvg input.dot -o output.svg
nix develop -c plantuml -charset UTF-8 -tsvg input.puml
nix develop -c lualatex -interaction=nonstopmode -halt-on-error \
  -output-directory=build/tikz input.tex
nix develop -c pdftocairo -svg build/tikz/input.pdf build/tikz/input.svg
nix develop -c pdftocairo -png -singlefile -r 180 \
  build/tikz/input.pdf build/tikz/input
```

Before starting a focused TikZ diagram, preflight both required commands from the fresh clone:

```bash
nix develop -c bash -c '
  command -v lualatex >/dev/null && command -v pdftocairo >/dev/null
'
```

Treat a failed preflight as a stale or broken template checkout. Fix or update the committed template when authorized;
do not wait until after LuaLaTeX succeeds and then patch the work clone's flake ad hoc.

TikZ sources should use:

```tex
% !TeX program = lualatex
\usepackage[fontset=fandol]{ctex}
```

The template flake includes Poppler, so use its `pdftocairo` for TikZ PDF-to-SVG/PNG conversion rather than a
one-off `nix shell nixpkgs#poppler-utils`. Mermaid CLI uses Puppeteer. If it reports a missing
`chrome-headless-shell`, follow `references/rendering.md`; do not silently add unsupported Chromium packages to the
flake.

Validate:

- every requested source file exists;
- every requested SVG/PDF is non-empty and recognized by `file`;
- arrows, labels, boundaries, and reading order are unambiguous;
- the final PNG preview has been opened and visually inspected at delivery size;
- labels do not cross event dots, milestone lines, bars, other labels, or the canvas boundary;
- no unexpected auxiliary files are copied to the target project;
- the canonical template repository remains unchanged during normal diagram work; for explicitly requested template
  maintenance, only the intended reviewed files differ from the recorded initial status.

Compilation and file-type checks are not visual validation. After every material layout revision, render the final
PNG, open it with the available image-viewing tool, inspect the whole canvas, and iterate until overlaps and clipping
are gone. Pay special attention to near-simultaneous timeline events and very short bars.

## Deliver

Report:

- the working clone path;
- source files created or changed;
- rendered artifacts and formats;
- any renderer dependency installed outside Nix, such as Puppeteer's browser cache;
- confirmation that the original `graph/` template was not modified, or—only for explicitly requested template
  maintenance—a concise list of canonical files intentionally changed and how a fresh clone was tested.
