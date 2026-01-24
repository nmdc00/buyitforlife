require "rails_helper"
require "webmock/rspec"

RSpec.describe RedditSearch do
  describe ".recent_posts" do
    let(:token_response) { { access_token: "token" }.to_json }

    before do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with("REDDIT_CLIENT_ID").and_return("client")
      allow(ENV).to receive(:[]).with("REDDIT_CLIENT_SECRET").and_return("secret")
      allow(ENV).to receive(:[]).with("REDDIT_REFRESH_TOKEN").and_return("refresh")
      RedditSearch.instance_variable_set(:@access_token, nil)
    end

    it "returns newest posts from reddit search" do
      stub_request(:post, "https://www.reddit.com/api/v1/access_token").to_return(
        status: 200,
        body: token_response
      )
      stub_request(:get, /oauth\\.reddit\\.com\\/search/).to_return(
        status: 200,
        body: {
          data: {
            children: [
              { data: { title: "Post A", subreddit: "test", created_utc: 1_700_000_000, score: 5, num_comments: 3, permalink: "/r/test/a" } },
              { data: { title: "Post B", subreddit: "test", created_utc: 1_700_000_100, score: 2, num_comments: 1, permalink: "/r/test/b" } }
            ]
          }
        }.to_json
      )

      posts = described_class.recent_posts("Acme")

      expect(posts.size).to eq(2)
      expect(posts.first[:title]).to eq("Post B")
      expect(posts.first[:permalink]).to eq("https://www.reddit.com/r/test/b")
    end

    it "restricts to a subreddit when provided" do
      stub_request(:post, "https://www.reddit.com/api/v1/access_token").to_return(
        status: 200,
        body: token_response
      )
      stub_request(:get, "https://oauth.reddit.com/search?limit=10&q=Acme&restrict_sr=1&sort=new&subreddit=BuyItForLife")
        .to_return(
          status: 200,
          body: { data: { children: [] } }.to_json
        )

      described_class.recent_posts("Acme", subreddit: "BuyItForLife")
    end

    it "returns [] on non-200 responses" do
      stub_request(:post, "https://www.reddit.com/api/v1/access_token").to_return(
        status: 200,
        body: token_response
      )
      stub_request(:get, /oauth\\.reddit\\.com\\/search/).to_return(status: 503, body: "")

      expect(described_class.recent_posts("Acme")).to eq([])
    end
  end
end
