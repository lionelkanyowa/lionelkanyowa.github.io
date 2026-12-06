# Website runbook

Practical guide for maintaining `lionelkanyowa.com`.
The site is a Jekyll 4 static site hosted on GitHub Pages and deployed by GitHub Actions.

## Quick reference

| Task | File or command |
| --- | --- |
| Preview locally | `bundle exec jekyll serve --livereload` |
| Run acceptance tests | `rake test` |
| Production build check | `JEKYLL_ENV=production bundle exec jekyll build` |
| Site settings and navigation | `_config.yml` |
| Current phase and six-phase path | `_data/phases.yml` |
| Journal entries | `_posts/YYYY-MM-DD-title.md` |
| Videos | `_data/videos.yml` |
| Medium essays | `_data/articles.yml` |
| Optional About photo strip | `_data/about.yml` |
| Shared role chips (Home and About) | `_includes/role-chips.html` |
| Page copy | Root `.html` and `.md` files |
| Site styles | `assets/css/main.css` |
| Video facade script | `assets/js/site.js` |
| Header/footer monogram | `_includes/brand-mark.html` |
| Favicons | `favicon.svg` and `assets/images/favicons/` |
| Default social card | `assets/images/og-image.svg` and `.png` |
| Deployment workflow | `.github/workflows/jekyll.yml` |
| Domain | `CNAME` |

## First-time local setup

The required Ruby version is stored in `.ruby-version`. Install that version with your
Ruby version manager (for example `mise`), then install Bundler and the locked gems:

```sh
ruby --version
gem install bundler
bundle install
```

Check that `ruby --version` matches `.ruby-version`. Do not regenerate `Gemfile.lock`
just to work around a version mismatch; select the matching Ruby version first.

## Safe workflow for any change

Start from an up-to-date `main`, then create a short-lived feature branch:

```sh
git switch main
git pull --ff-only
git switch -c short-description
git status
```

Make the edit, preview it, and verify the build and acceptance tests:

```sh
bundle exec jekyll serve --livereload
JEKYLL_ENV=production bundle exec jekyll build
rake test
git diff --check
git diff
```

The preview is normally available at `http://127.0.0.1:4000`. Stop it with `Ctrl-C`.
Jekyll writes the generated site to `_site/` and test fixtures to `tmp/`; never edit or
commit those directories, and never commit `_design/`.

When the change is ready, stage explicit paths only:

```sh
git add path/to/changed-file
git commit -m "chore: describe the change"
git push -u origin short-description
```

Open a pull request, review the rendered change, and merge into `main`. Pushing to `main`
triggers `.github/workflows/jekyll.yml`, which builds with `JEKYLL_ENV=production` and
deploys to GitHub Pages.

## Update the current phase

Edit `_data/phases.yml` only. Never hardcode phase numbers or titles in layouts or pages;
the Now strip, Home Now panel, compact route, and Journey page all read from this file.

Each phase has:
- `id`: `1` to `6`
- `title`: phase title
- `status`: `done`, `current`, or `upcoming` (`Next` and `Later` are derived automatically)
- `track`: `core` or `specialty`
- `expected`: optional plain finish string such as `March 2027` (rendered as `Expected March 2027`; no start dates or date ranges)
- `summary`: one plain sentence describing current work and goal
- `now_note`: optional short note for the `current` phase shown in the Home Now panel (do not type the date into the note)
- `goals`: list of target exam names (rendered with the `Goal` label)

Keep only one phase marked `current`. When moving to the next phase, change the finished
phase to `done`, change the next phase to `current`, move `now_note` if desired, and run
`rake test`.

## Publish a journal entry

Write entries when there is something honest to record; there is no fixed cadence promise.

Create `_posts/YYYY-MM-DD-short-title.md`:

```markdown
---
layout: post
title: "A clear, specific title"
date: 2026-12-10 19:30:00 -0500
description: "One plain sentence used in previews and search results."
excerpt: "Copy the post's real opening sentence or two here."
---

Write the entry here.
```

Use Michigan's current UTC offset (`-0400` during daylight saving time, `-0500` otherwise).
Keep filename date and front-matter date aligned. Future-dated posts stay unpublished
until their timestamp (`future: false`).

For an optional lead image, place a compressed landscape JPEG or WebP (stripped of EXIF
and GPS metadata) in `assets/images/studylog/` and add:

```yaml
image: /assets/images/studylog/example.jpg
image_alt: "A literal description of the image"
```

Before publishing, verify the title, opening-line excerpt, date, alt text, code blocks at
375px, previous/next links, and `rake test`.

## Add a YouTube video

Add the newest entry at the top of `_data/videos.yml`:

```yaml
- id: VIDEO_ID
  title: A plain video title
  meta: March 2027 · short context
```

`id` is the value after `v=` in a standard YouTube URL. Preview `/videos/` and click the
thumbnail once to verify `assets/js/site.js` loads the `youtube-nocookie.com` player, and
check that the card stays a plain YouTube link with JavaScript off.

## Add a Medium essay

Add the newest entry at the top of `_data/articles.yml`:

```yaml
- title: Essay title
  url: https://medium.com/@lionelkanyowa/essay-slug
  date: 2027-01-15
```

When `_data/articles.yml` is non-empty, Writing appears automatically in the Home doorways
and the footer Pages list (it stays out of the header navigation). Medium holds the full
text; `/writing/` links out to it.

## Add a project write-up

When a Phase 1 (or later) project write-up is ready and cleaned for a public repository,
replace the empty-state panel in `projects.md` with structured project entries covering:

1. The problem and why it mattered.
2. The constraints.
3. The decisions and tradeoffs.
4. What broke and what you learned.

Do not publish employer-specific internals, secrets, or lab gear/hardware lists unless you
explicitly choose to introduce them.

## Brand mark, favicons, and social card

The site uses the night-blue `LK` monogram (`_includes/brand-mark.html`): `L` in `#E8EDF2`,
`K` in `#3ED0C8`, inside a `#2A3340` hairline rounded square on `#0B1016`.

- `favicon.svg` drops the outer hairline square so the 16px and 32px icons stay legible.
- `assets/images/favicons/apple-touch-icon.svg` keeps the hairline square on full-bleed
  `#0B1016` at 180×180.
- `assets/images/og-image.svg` is a 1200×630 card with outlined IBM Plex Sans paths
  ("Lionel Kanyowa" and "Infrastructure engineering") so `rsvg-convert` reproduces it
  identically on any machine without installed fonts. Public taglines, hero labels,
  footers, share images, and meta descriptions say "Infrastructure engineering"; his
  current job title appears only in the About story.

Regenerate PNGs from the repository root after editing the SVGs:

```sh
rsvg-convert --width 16 --height 16 favicon.svg --output assets/images/favicons/favicon-16x16.png
rsvg-convert --width 32 --height 32 favicon.svg --output assets/images/favicons/favicon-32x32.png
rsvg-convert --width 180 --height 180 assets/images/favicons/apple-touch-icon.svg --output assets/images/favicons/apple-touch-icon.png
rsvg-convert --width 1200 --height 630 assets/images/og-image.svg --output assets/images/og-image.png
```

## Images and privacy

- Strip EXIF, GPS, and camera metadata from photographs before committing (`identify -verbose`
  or JPEG APP-marker check).
- Use descriptive lowercase filenames with hyphens and real `alt` text.
- Do not publish personal email addresses, school names, origin/childhood countries,
  employer specifics, or the former course provider's name.

## Styling changes

Use the custom properties in `assets/css/main.css`. Keep the site dark-only and calm.
Check 375px, 768px, and 1280px viewports, keyboard `:focus-visible`, and
`prefers-reduced-motion`. Do not add inline styles, frameworks, tracking scripts, external
fonts, or eager YouTube iframes.

## Roll back a bad deployment

Use a normal revert commit so history stays intact:

```sh
git switch main
git pull --ff-only
git revert BAD_COMMIT_SHA
git push origin main
```

Do not use `git reset --hard` or force-push `main`.
