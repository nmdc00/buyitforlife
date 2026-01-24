# Product Quality Degradation Database

## Summary
A searchable database that tracks when product quality degrades over time. Users contribute real-world failure reports (with dates, photos, and purchase info). The system aggregates signals and highlights quality shift points (e.g., ownership changes, manufacturing moves, material substitutions) and surfaces "still good" alternatives.

## Core Value
- Preserve institutional knowledge about product quality over decades.
- Help consumers avoid declining brands and find reliable alternatives.
- Provide manufacturers and retailers with longitudinal quality insights.

## Primary Users
- Consumers researching durable goods
- Communities like r/BuyItForLife
- Reviewers, journalists, and repair shops
- Brands and retailers (B2B data buyers)

## Key Features (MVP)
- Brand and product timeline pages (quality timeline + major change events)
- Failure reports with purchase date, failure date, and evidence
- Photos and receipts upload
- Confidence scoring per brand/product/time window
- "Still good" alternatives list
- Links back to original sources (e.g., Reddit comments)

## Data Model (first pass)
- Brand
- Product
- Variant/Model
- Report (user-submitted)
- Evidence (photo, receipt, external link)
- Event (ownership change, factory move, material change)
- Source (Reddit, forums, news, warranties)

## Monetization
- Affiliate links to recommended products
- Premium memberships (alerts, deep comparisons)
- B2B licensing (retailers, manufacturers, warranty firms)

## Data Ingestion (Reddit + Other Sources)
### Is scraping Reddit possible?
Yes, but it needs to respect Reddit’s API Terms and rate limits. The safest route is:
1) Official Reddit API for posts/comments
2) Store only what is necessary (text, timestamp, subreddit, permalink)
3) Link back to the original post/comment for context

### Suggested approach (compliant)
- Use the official Reddit API (via OAuth) to fetch posts and comments via Rails service/tasks
- Filter by subreddits like r/BuyItForLife, r/Appliances, r/Tools, r/AskEngineers
- Ingest only content that matches target patterns ("quality dropped", "broke in", "used to last")
- Store only derived insights + permalink for attribution

### Caution
- Avoid aggressive scraping without API access
- Avoid rehosting full comment text at scale; summarize and link
- Provide clear attribution and a link back to Reddit

## Example Reddit Data Fields
- reddit_id
- subreddit
- author (optional or hashed)
- created_utc
- permalink
- title/body/comment_excerpt
- brand/product mentions
- failure_timing (if detectable)
- evidence_links

## Next Steps
- Define MVP taxonomy (brand/product variants)
- Build ingestion pipeline (Reddit API + simple NLP)
- Create timeline UI prototype
- Verify legal/compliance plan for user-submitted evidence
