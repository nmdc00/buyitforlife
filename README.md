# Product Quality Degradation Database

Track when product quality declines over time using user reports, evidence, and source links.

## Repo layout
- `app/` Rails app
- `docs/` specs and reference notes
- `lib/tasks/` ingestion tasks

## Getting started (Rails)
1) Install gems: `bundle install`
2) Prepare DB: `bin/rails db:setup`
3) Run server: `bin/rails s`

Seed data:
- `bin/rails db:seed`

## Minimal UI
- Brands index: `/` or `/brands`
- Brand timeline + reports: `/brands/:id`
- Reports index: `/reports`
- Report submission: `/reports/new`

## Getting started (Reddit ingestion)
1) Create a Reddit app and get credentials.
2) Set env vars: `REDDIT_CLIENT_ID`, `REDDIT_CLIENT_SECRET`, `REDDIT_USER_AGENT`, `REDDIT_REFRESH_TOKEN`.
3) Run: `bin/rails ingest:reddit` (optional: `REDDIT_SUBREDDIT`, `REDDIT_LIMIT`, `REDDIT_INCLUDE_COMMENTS=true`, `REDDIT_KEYWORDS=quality dropped,used to last`).

Notes:
- The ingest task includes basic retry/backoff for timeouts and 429s.
- Keep limits low to avoid rate-limit issues during testing.
- The search fallback uses the same Reddit OAuth credentials; without them it returns no results.

## Status
See `progress.md` for the current plan and checklist.
