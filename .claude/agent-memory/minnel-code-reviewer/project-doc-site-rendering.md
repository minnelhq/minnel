---
name: project-doc-site-rendering
description: How the doc site renders — vendored Mermaid and its CDN fallback, chart direction, native redirects, and the assets it loads from outside
metadata:
  type: project
---

Split from [[project-doc-site]] on 2026-12-02.

**Why:** rendering defects pass `--strict` and show only in a browser, at desktop width and on a
phone.

**How to apply:**
- **Mermaid.** A vendored `docs/assets/vendor/mermaid-<ver>/mermaid.min.js` loads from a raw
  `<script>` at the end of each page with a `mermaid` fence. Zensical's bundle falls back to
  `unpkg.com/mermaid@12` when `mermaid` is undefined, so a page missing the tag, or with a wrong
  `src`, still renders and passes `--strict`. The `docs.yml` step resolves each `src` against the
  page dir and checks the major against the bundle's fallback; on a Zensical upgrade, re-check that
  major. Licence: mermaid is MIT, but the file bundles DOMPurify (Apache-2.0 OR MPL-2.0), lodash and
  cytoscape (MIT), noted in a comment at its end (read it with `python3 -I`; the line is too long
  for grep). On an upgrade, `cmp` the vendored files against the registry tarball after checking
  its integrity hash. `.gitattributes` marks the vendor dir `binary`.
- **Chart direction.** Solo product discipline's (§8) lifecycle chart went `LR` → `TB` in b5729ea
  (2026-11-24): an `LR` chart rendered in a short frame with labels illegible at 375 px, and the
  `TB` one got a frame sized to the chart (the coordinator's observation on a scratch branch; I
  didn't see it). So a `TB` chart here isn't a finding; the user's global rendered-docs rule now
  asks for top-to-bottom past four nodes too (read 2026-11-25). Ask for a render check at desktop
  and 375 px. The site renders offline when `site/` is served over localhost; opened as a file it
  doesn't. Skills and commands' (§10) cadence chart (0.13.0 branch): subgraph titles were crossed by
  the arrows on the built site, so it names cadences on edges instead.
- **Redirects (the plugin guide's renames, 2026-11-25 and 2026-12-30).** `mkdocs.yml` has a
  `redirects` plugin that sends `packaging-as-a-plugin.md` and `plugin.md` to `plugin-guide.md`. Zensical 0.1.3 implements it natively (`zensical/config.py`
  normalises `redirect_maps`); no new dependency, and the page keeps the `#anchor`. Its first
  reason (v0.6.0 installs' `plugin/README.md` links it) lapsed with the 2026-11-25 move: those
  links name the old Pages host, which 404s. Keeping or dropping it is the user's call. No
  MkDocs-compatibility notes: the user's Zensical rule in `~/.claude/rules/` says so, and
  keeps ADRs and released changelog entries that name MkDocs as records (added 2026-11-25).
- The site is not "own assets only": the theme links Google Fonts, and the bundle loads a
  `resize-observer-polyfill` from unpkg on old browsers.
