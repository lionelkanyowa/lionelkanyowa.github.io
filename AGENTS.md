# AGENTS.md

This repository's canonical project instructions live in [`CLAUDE.md`](CLAUDE.md).
Read that file completely before making changes. Also read [`.claude/me.md`](.claude/me.md)
before editing public copy; it defines Lionel's voice, audience, and privacy boundary.

These instructions apply to every coding agent, regardless of vendor or tool:

- **Stack and verification:** Preserve the existing Jekyll 4 and vanilla HTML/CSS/JavaScript
  stack (no Sass, no framework, no trackers). Run `rake test` and
  `JEKYLL_ENV=production bundle exec jekyll build` before handing off changes when the local
  Ruby toolchain is available; report clearly when it is not.
- **Visual design:** Dark only, calm, and personal. Reuse the night-blue tokens in
  `assets/css/main.css`; do not add a theme switch, decorative gradients, stock
  illustrations, or unnecessary animation (only the Now light's soft pulse, off under
  `prefers-reduced-motion`).
- **Voice and copy framing:** Plain first-person tone with no marketing language. State
  current work and the goal without disclaimers or defensive wording (no "not yet earned",
  "not certificates I hold", or internal roadmap hedges). Never invent biographical
  details, project outcomes, metrics, or quotes.
- **Content boundaries:** Never name the former course provider or its chatbot. Do not add
  lab gear or hardware terms until Lionel introduces them. Do not publish an email address,
  origin/childhood countries, or school names. Public taglines, hero labels, footers,
  share images, and meta descriptions say "Infrastructure engineering"; his current job
  title appears only in the About story.
- **Data-driven updates:** Treat `_data/*.yml` and Markdown as the normal content interface.
  Update the current phase by editing `_data/phases.yml` only; add journal entries, videos,
  and essays as documented in [`docs/RUNBOOK.md`](docs/RUNBOOK.md).
- **Git hygiene:** Work on a feature branch; never push to `main`, merge, or deploy unless
  Lionel asks. Stage explicit paths only and never commit `_design/`.
- **Progress log:** Record meaningful milestones in `docs/PROGRESS.md` and leave the next
  action explicit.

For routine ownership tasks, follow [`docs/RUNBOOK.md`](docs/RUNBOOK.md).
