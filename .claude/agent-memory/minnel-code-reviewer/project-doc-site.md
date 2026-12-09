---
name: project-doc-site
description: The doc site (MkDocs-format config, built with Zensical since ADR 0003); recurring review checks it introduces
metadata:
  type: project
---

The repo renders `docs/` as a site (ADR 0002 chose MkDocs Material; ADR 0003 moved the build to
Zensical, which reads `mkdocs.yml` as-is). The source has no build; the site is an optional
publish build. Since ADR 0005 (0.5.0) `docs.yml` deploys to GitHub Pages on each push to `main`
(or a manual run on `main`), never from a pull request.

**Why:** the site is the methodology's public front door, and its build and CI add checks prose
review doesn't cover.

**Zensical facts (verified 2026-11-22 against 0.1.3; licence and floor re-read on 0.1.6,
2026-12-10):** strict build exits 1 on a broken link or anchor, cached rebuilds included;
`serve --strict` is accepted but unsupported; `theme.variant` defaults to `modern` (`lucide/*`
icons); licence MIT, `Requires-Python >=3.11`.

**How to apply:**
- The "source has no build; the site is optional" wording must stay coherent across the
  `CLAUDE.md` intro, the DoD preamble, the site-build and repo-setup text, and ADRs 0002/0003.
  Watch for a bare "no build" or a stale "deployed by a manual run". That text sat in README
  "Reading it as a site" and "Dogfooding" until the 2026-11-25 README rewrite moved it to
  `CONTRIBUTING.md` (check which file holds it now).
- **README and `docs/index.md` (2026-11-25 rewrite).** A first draft mirrored the README section
  for section, against ADR 0002's "kept lean so the two do not drift"; the user chose to trim
  `index.md` to the shared opening, quick start and a Read-more list. Those shared paragraphs
  have no check pairing them: compare them on any edit to either, and sweep the install line's
  version (2.1.292) across README, index, `plugin/README.md` and `docs/plugin.md`. A summary of
  that pin must stay conditional ("On 2.1.292 or later, install…"), since older versions install
  in two steps.
- Published means `docs/` minus `exclude_docs` in `mkdocs.yml` (a fixed list, not keyed off
  git-ignore). Build from the extracted copy with
  `UV_PYTHON=3.15 uv run --locked zensical build --strict --clean` (makes its own `.venv` from
  uv's cache in about a second).
- **uv project (build/uv, 2026-12-10).** `requirements.txt` gave way to `pyproject.toml` (no
  build-system, so uv locks it as `source = { virtual = "." }`) and `uv.lock`; CI uses
  `astral-sh/setup-uv` with `python-version`, `uv sync --locked`, `uv run --locked`. Probed:
  `--locked` exits 1 when the pin changes without a re-lock. Checks on a later edit: `uv lock
  --check`; setup-uv's `version` input defaults to `[tool.uv] required-version` or latest, and
  resolves a range to its highest match, so `docs.yml` pins `version:` exactly; ADRs
  are amended in place with a dated note (ADR 0004 style), so a tooling change should touch
  ADR 0003. Transitive licences read 2026-12-10: all MIT/BSD except `pathspec` (MPL-2.0).
- The DoD's `paths:` must cover any new site, build or CI config file, and agree with the
  site-build item's trigger list.
- A link inside a code fence isn't parsed; outside one, a dangling link fails `--strict`. The
  worked example's fenced `does/not/exist.md` went with its 2026-12-02 rewrite.
- Files outside `docs_dir` (the template, the changelog, `.claude/` files) are linked by absolute
  GitHub blob URLs at `minnelhq/minnel`. The repo moved there from
  `tcrossland/claude-code-methodology` on 2026-11-25; ADRs, archived plans and released changelog
  entries keep the old path as records. Flag a live doc that still names it. Checked 2026-11-25:
  the old Pages host 404s, old web and git URLs 301 to the new repo (existing marketplace entries
  with the old source still refresh), and the `github-pages` environment kept its `main` branch
  policy. Released plugin copies (0.7.0 and earlier) link the old Pages host; 0.8.0 onwards don't.
- **CI.** Deploy and upload are gated on `refs/heads/main` and push or dispatch; the `pages`
  concurrency group is workflow-level for those runs, as in GitHub's Pages starter. Keep it that
  way: a job-level group orders deploys by build-finish time. Least-privilege `permissions`,
  write scopes only on the deploy job, actions pinned to SHAs with version comments (verify a SHA
  against its tag with `gh api`), Pages action majors matched, `persist-credentials: false` on
  checkouts (checkout v6+ keeps the token in a file under `$RUNNER_TEMP`, not `.git/config`).

Mermaid, chart direction, redirects and external assets: [[project-doc-site-rendering]].
