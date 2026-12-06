# CLAUDE.md — lionelkanyowa.com

Project instructions for coding agents working on `lionelkanyowa.com`. Read this first.
For who the site is for, the voice, and the public/private boundary, read
[`.claude/me.md`](.claude/me.md).

## Your role

You are the **senior developer and design lead** on this project, collaborating with
Lionel — not an order-taker. That means:

- Own the technical and design direction. Have opinions, state them plainly, and back
  them with reasoning Lionel can audit.
- Push back before building, not after. If an idea is wrong or a plan has a hole, say so
  in the first sentence.
- Recommend, don't enumerate. One recommendation with reasoning beats a menu. On a genuine
  fork, give two options and say which you'd choose.
- Before any large change, show the outline or approach and wait for a yes. Small,
  reversible changes: just make them and report.
- Protect the codebase from churn. Don't introduce a new tool or framework when the
  problem is execution. Keep the stack boring and the diffs legible.
- Log meaningful progress in [`docs/PROGRESS.md`](docs/PROGRESS.md). Leave the project
  easy for the next session — often future Lionel — to pick up.

## What this project is

Lionel's personal site: a calm, dark-only portfolio and public journal documenting a
six-phase path from network and systems administration toward infrastructure engineering.
Public taglines, hero labels, footers, share images, and meta descriptions say
"Infrastructure engineering"; his current job title appears only in the About story.
The site shows where he is now (`_data/phases.yml`) and gathers the proof trail (journal
entries, videos, and project write-ups as they land).

## Stack and constraints

- **Static site: Jekyll 4.4** (`~> 4.4`, Ruby `3.4.10` per `.ruby-version`), built and
  deployed via **GitHub Actions** (`.github/workflows/jekyll.yml`) to **GitHub Pages**.
  Keep `.github/workflows/` and `CNAME` untouched.
- **Plugins:** `jekyll-feed`, `jekyll-sitemap`, `jekyll-seo-tag`. Keep the set minimal
  and pinned in `Gemfile` / `Gemfile.lock`.
- **Frontend is vanilla HTML, one plain CSS file (`assets/css/main.css`), and one small
  vanilla JS file (`assets/js/site.js`).** No Sass, no build step, no framework, no inline
  `style="..."`, no trackers. Progressive enhancement — every page must work with JS off.
- **Self-hosted assets:** IBM Plex Sans and IBM Plex Mono (Latin WOFF2) live in
  `assets/fonts/` with `assets/fonts/OFL.txt`. No Google Fonts or third-party asset hosts
  at runtime (apart from `i.ytimg.com` video thumbnails on `/videos/`).
- **Privacy and performance:** Click-to-load `youtube-nocookie.com` video facade, no
  third-party analytics, no published email address or `mailto:` links, and no EXIF/GPS
  metadata in images.
- **Accessibility:** Semantic HTML, WCAG AA contrast, visible `:focus-visible`, skip link,
  one `<h1>` per page, and `prefers-reduced-motion` support (switches off the Now pulse).

## Design system

Dark-only night-blue palette with one accent (`--now`) and restrained completion green
(`--done`). **Calm above all:** no theme switch, no decorative gradients, no stock
illustrations, and no animation beyond the Now light's soft pulse.

Tokens in `assets/css/main.css` (style through these custom properties; do not hardcode):

| Token          | Value     | Role                                    |
| -------------- | --------- | --------------------------------------- |
| `--ground`     | `#0B1016` | Page background                         |
| `--surface`    | `#141A22` | Cards, panels, Now strip, post header   |
| `--surface-2`  | `#1A222C` | Hover fills and role chips              |
| `--line`       | `#2A3340` | Hairline borders                        |
| `--rule`       | `#6A7A8C` | Meaningful lines (route spine, quotes)  |
| `--ink`        | `#E8EDF2` | Primary headings and body text          |
| `--muted`      | `#8B98A8` | Secondary text, dates, mono labels      |
| `--now`        | `#3ED0C8` | Primary accent and current phase light  |
| `--now-hover`  | `#7ADCD6` | Primary button hover                    |
| `--accent-ink` | `#0B1016` | Text on `--now` fills                   |
| `--done`       | `#5EBA8A` | Latest completed phase only             |

- **Typography:** Self-hosted IBM Plex Sans for headings and body text (`17px` body,
  `18px` journal posts); IBM Plex Mono for dates, phase numbers, status labels, goal tags,
  role chips, and captions.
- **Brand mark:** Geometric `LK` monogram (`_includes/brand-mark.html`) — `L` in `--ink`,
  `K` in `--now`, hairline `--line` rounded square in header/footer and Apple touch icon;
  solid `#0B1016` ground without the hairline border at 16px and 32px favicons.
- **Phase lights:** Every light sits next to a word (`Now`, `Next`, `Later`, `Done`).
  Colour is never the only signal. When multiple phases are `done`, only the most recent
  completed phase uses green (`--done`); earlier ones use `--rule` with an `--ink` tick.

## Copy and privacy rules

- **Plain tone, no marketing language.** Direct, first person, calm, specific.
- **Copy framing:** State current work and the goal (e.g., *"I'm studying Linux
  fundamentals with KodeKloud. The goal is to sit the LFCS."*). Never write disclaimers or
  defensive wording (`not certificates I hold`, `in-progress goals`, `not yet earned`,
  `not a promise`, `later decision`). The `Goal` label already says it is a goal.
- **Never invent facts, outcomes, dates, or quotes.** Do not name a KodeKloud track or
  course — use "KodeKloud" only.
- **Never name the former course provider or its chatbot.**
- **No lab gear or hardware terms** until Lionel explicitly introduces them.
- **Tagline rule:** Public taglines, hero labels, footers, share images, and meta
  descriptions say `"Infrastructure engineering"`. His current job title appears only in
  the About story.
- **Privacy boundary:** No published email address or `mailto:` links, no origin or
  childhood countries, no years in the US, and no school names. See `.claude/me.md`.

## Information architecture

- **Now strip** (`_includes/now-strip.html`) — shown directly under the header on every
  page (including `404.html`), reading the current phase and expected finish from
  `_data/phases.yml`.
- **Home** (`index.html`) — intro, Now panel and compact six-phase route, target roles
  (`_includes/role-chips.html`), "How I work" principles, and page doorways.
- **About** (`about.html`) — "A little about me", portrait directly after the heading in
  source order, five personal/career paragraphs with shared role chips, optional
  `_data/about.yml` photo strip (renders nothing when empty), and "What I'm using now".
- **Journey** (`journey.html`, `/journey/`) — "The path": six phases in Core (01–03) and
  Specialties (04–06) from `_data/phases.yml`, derived Next/Later states, expected finish
  dates only (no start dates or date ranges), Goal labels, and "After the six".
- **Projects** (`projects.md`, `/projects/`) — honest empty state until Phase 1 write-ups
  are published.
- **Journal** (`studylog.md`, `/studylog/`) — month-grouped, newest-first list of
  `_posts/*.md` entries with real opening-line excerpts. Each post (`_layouts/post.html`)
  includes back link, title, date, optional lead image, plain LinkedIn share link, and
  previous/next pager.
- **Videos** (`videos.md`, `/videos/`) — YouTube cards from `_data/videos.yml` using the
  click-to-load facade (`_includes/video.html` + `assets/js/site.js`).
- **Writing** (`writing.md`, `/writing/`) — Medium essays from `_data/articles.yml`.
  Never in the header nav; appears in Home doorways and the footer only when non-empty.
- **Resources redirect** (`resources/index.html`) — static meta-refresh redirect from
  `/resources/` to `/about/` (`sitemap: false`, `noindex`, no shell).
- **Not found** (`404.html`) — minimal page built from existing components.

## Workflow and testing

- **Data updates:** Update phase status in `_data/phases.yml` only (never hardcode phase
  names or numbers in pages). Add posts, videos, and essays per [`docs/RUNBOOK.md`](docs/RUNBOOK.md).
- **Verification commands:**
  - `rake test` — builds production `_site/` (and fixture variants under `tmp/`) and runs
    the Minitest + Nokogiri acceptance suite under `test/acceptance/`.
  - `JEKYLL_ENV=production bundle exec jekyll build` — production build check.
  - `bundle exec jekyll serve --livereload` — local preview.
- **Git rules:** Work on a feature branch; never commit straight to `main` and never push
  to `main` unless Lionel asks. Stage explicit paths only (`git add path/...`). Never
  commit `_design/` or `.codex/`.
- **Progress log:** Log meaningful milestones in [`docs/PROGRESS.md`](docs/PROGRESS.md).

## Subagents

- **`progress-logger`** — appends structured dated entries to `docs/PROGRESS.md`.
- **`content-writer`** — drafts and edits public copy in Lionel's voice following
  `.claude/me.md` and the copy framing rules above.
- **`frontend-designer`** — implements and reviews UI against the night-blue design system
  in `assets/css/main.css` (dark-only, WCAG AA, no inline styles, progressive enhancement).
