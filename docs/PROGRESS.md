# Progress log

Running record of meaningful changes to `lionelkanyowa.com`. Newest entries first.
Earlier site history remains in git.

---

## 2026-12-06 — Infrastructure-path redesign complete (slices 1–7 and revisions 1–4)

**Done this session.**
- Rebuilt the site on branch `redesign` around Lionel's six-phase infrastructure path
  (`_data/phases.yml`), using a dark-only night-blue design system (`assets/css/main.css`),
  self-hosted Latin IBM Plex Sans/Mono WOFF2 fonts (`assets/fonts/`), a new `LK` monogram
  (`_includes/brand-mark.html`), and a sitewide Now strip (`_includes/now-strip.html`).
- Rebuilt Home (`index.html`), Journey (`journey.html`), Journal (`studylog.md` and
  `_layouts/post.html`), About (`about.html` with portrait after heading, approved copy,
  shared `_includes/role-chips.html`, empty-by-default `_data/about.yml` photo strip, and
  "What I'm using now"), Projects (`projects.md`), Videos (`videos.md`,
  `_includes/video.html`, `_data/videos.yml`, and click-to-load `assets/js/site.js`),
  Writing (`writing.md` with conditional visibility), `404.html`, and the static
  `/resources/` → `/about/` redirect (`resources/index.html`).
- Neutralized the seven August 2026 journal posts (`_posts/*.md`) and replaced their
  excerpts with opening lines while keeping original dates and URLs intact.
- Applied Lionel's copy framing, privacy, and tagline rules: current work plus goal with
  no disclaimers, no former course provider or lab gear anywhere in `_site/`, no origin
  countries or school names on About, no published email address or `mailto:` links, and
  `"Infrastructure engineering"` across hero label, footer, share image, and meta
  descriptions (keeping his current job title only in the About story).
- Redrew `favicon.svg`, `assets/images/favicons/` PNGs (16, 32, 180), and the outlined
  1200×630 `assets/images/og-image.svg` / `og-image.png`.
- Rewrote `AGENTS.md`, `CLAUDE.md`, `.claude/me.md`, `docs/RUNBOOK.md`, and
  `.claude/agents/*.md` for the redesigned site.
- Built the complete Minitest + Nokogiri + `html-proofer` acceptance suite
  (`test/acceptance/`, `rake test`): 40 checks green across Scenarios 1–26 and internal
  link/image/script validation; clean production build green; final purge check clean.

**Next.**
- Lionel reviews `_design/build/reports/slice-7.md`, confirms the neutralized `_posts/`
  diff and tone checks (manual items 8–9), merges `redesign` into `main`, and verifies
  the GitHub Actions deploy and live `/resources/` redirect (manual item 12).

---
