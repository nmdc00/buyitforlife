# frozen_string_literal: true

namespace :ingest do
  desc "Ingest Reddit posts/comments via official API"
  task reddit: :environment do
    client_id = ENV.fetch("REDDIT_CLIENT_ID")
    client_secret = ENV.fetch("REDDIT_CLIENT_SECRET")
    user_agent = ENV.fetch("REDDIT_USER_AGENT")
    refresh_token = ENV.fetch("REDDIT_REFRESH_TOKEN")
    subreddit = ENV.fetch("REDDIT_SUBREDDIT", "BuyItForLife")
    limit = ENV.fetch("REDDIT_LIMIT", 100).to_i
    include_comments = ENV.fetch("REDDIT_INCLUDE_COMMENTS", "false") == "true"
    keywords = ENV.fetch("REDDIT_KEYWORDS", "").split(",").map(&:strip)

    ingestor = Ingestion::RedditIngest.new(
      client_id: client_id,
      client_secret: client_secret,
      user_agent: user_agent,
      refresh_token: refresh_token,
      keywords: keywords
    )

    ingestor.ingest(subreddit: subreddit, limit: limit, include_comments: include_comments)
  end
end
