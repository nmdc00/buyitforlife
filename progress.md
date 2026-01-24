# Progress

## Goal
Build a product-quality degradation database with a compliant Reddit ingestion pipeline and a simple UI for timelines and reports.

## Milestones
1) Repo scaffold + ingestion MVP
2) Data model + storage
3) Timeline UI prototype
4) Search + filters
5) Beta onboarding + feedback

## Current sprint
- [x] Repo scaffold
- [ ] Reddit ingestion MVP (official API)
- [x] Minimal data model + storage
- [ ] First dataset from r/BuyItForLife
- [x] Timeline page prototype

## Implementation checklist
### Ingestion
- [ ] Reddit app registration
- [ ] OAuth credentials stored via env vars
- [x] Ingest service/task (subreddit + keyword filters)
- [x] Store minimal text + permalink
- [x] Dedup + rate-limit handling

### Data model
- [x] Brand
- [x] Product
- [x] Report
- [x] Evidence
- [x] Event (quality change)
- [x] Source (Reddit)

### UI
- [x] Brand timeline page
- [x] Report submission form
- [ ] Search + filters

## Notes
- Use only official Reddit API.
- Store only necessary fields; link to source.
- Avoid bulk rehosting full comments.
- Seed data added for local UI testing (`bin/rails db:seed`).
