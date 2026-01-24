# frozen_string_literal: true

require "net/http"
require "json"
require "set"

module Ingestion
  class RedditIngest
    REDDIT_BASE = "https://oauth.reddit.com"
    MAX_RETRIES = 3
    RETRY_BASE_SECONDS = 2
    DEFAULT_KEYWORDS = [
      "quality dropped",
      "quality decline",
      "used to last",
      "broke in",
      "broke after",
      "failed after",
      "fell apart",
      "not as good",
      "cheapened",
      "flimsy",
      "durability",
      "no longer",
      "lower quality"
    ].freeze

    def initialize(client_id:, client_secret:, user_agent:, refresh_token:, keywords: nil)
      @client_id = client_id
      @client_secret = client_secret
      @user_agent = user_agent
      @refresh_token = refresh_token
      @keywords = normalize_keywords(keywords)
    end

    def ingest(subreddit:, limit: 100, include_comments: false)
      seen_ids = Set.new
      posts = fetch_listing("/r/#{subreddit}/new", limit: limit)
      posts.each do |post|
        next unless seen_ids.add?(post["id"])
        next unless matches_keywords?(post["title"], post["selftext"])

        persist_post(post)
      end

      return unless include_comments

      posts.each do |post|
        next unless matches_keywords?(post["title"], post["selftext"])

        comments = fetch_comments(post.fetch("permalink"), limit: 50)
        comments.each do |comment|
          next unless matches_keywords?(comment["body"], post["title"])

          persist_comment(comment, post)
        end
      end
    end

    private

    def access_token
      @access_token ||= begin
        uri = URI("https://www.reddit.com/api/v1/access_token")
        req = Net::HTTP::Post.new(uri)
        req.basic_auth(@client_id, @client_secret)
        req.set_form_data(
          "grant_type" => "refresh_token",
          "refresh_token" => @refresh_token
        )
        req["User-Agent"] = @user_agent

        res = request_with_retry(uri, req)
        body = JSON.parse(res.body)
        body.fetch("access_token")
      end
    end

    def fetch_listing(path, limit: 100)
      uri = URI("#{REDDIT_BASE}#{path}")
      uri.query = URI.encode_www_form(limit: limit)
      res = oauth_get(uri)
      data = JSON.parse(res.body)
      data.dig("data", "children").to_a.map { |child| child["data"] }
    end

    def fetch_comments(permalink, limit: 50)
      uri = URI("#{REDDIT_BASE}#{permalink}")
      uri.query = URI.encode_www_form(limit: limit)
      res = oauth_get(uri)
      payload = JSON.parse(res.body)
      listing = payload[1]
      return [] unless listing

      listing.dig("data", "children").to_a.map { |child| child["data"] }.select { |c| c["body"] }
    end

    def oauth_get(uri)
      req = Net::HTTP::Get.new(uri)
      req["User-Agent"] = @user_agent
      req["Authorization"] = "bearer #{access_token}"
      res = request_with_retry(uri, req)
      if res.code.to_i == 401
        @access_token = nil
        req["Authorization"] = "bearer #{access_token}"
        res = request_with_retry(uri, req)
      end
      res
    end

    def request_with_retry(uri, req)
      attempts = 0
      loop do
        attempts += 1
        begin
          res = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
            http.open_timeout = 5
            http.read_timeout = 10
            http.request(req)
          end
        rescue Net::ReadTimeout, Net::OpenTimeout
          raise if attempts > MAX_RETRIES

          sleep(RETRY_BASE_SECONDS * attempts)
          next
        end

        return res unless res.code.to_i == 429
        raise "Rate limit exceeded after retries" if attempts > MAX_RETRIES

        wait_seconds = res["x-ratelimit-reset"].to_i
        wait_seconds = [wait_seconds, RETRY_BASE_SECONDS * attempts].max
        sleep(wait_seconds)
      end
    end

    def persist_post(post)
      source = Source.find_or_create_by!(source_type: "reddit", external_id: post.fetch("id")) do |s|
        s.url = "https://www.reddit.com#{post.fetch("permalink")}" if post["permalink"]
        s.author = post["author"]
        s.created_at_source = Time.at(post.fetch("created_utc")) if post["created_utc"]
        s.metadata = {
          subreddit: post["subreddit"],
          score: post["score"],
          num_comments: post["num_comments"]
        }
      end

      brand = Brand.find_or_create_by!(name: post.fetch("subreddit"))

      Report.find_or_create_by!(source: source) do |report|
        report.brand = brand
        report.title = post["title"]
        report.body_excerpt = post["selftext"]&.slice(0, 500)
        report.permalink = source.url
        report.reported_at = Time.at(post.fetch("created_utc")) if post["created_utc"]
        report.raw_data = post
      end
    end

    def persist_comment(comment, post)
      source = Source.find_or_create_by!(source_type: "reddit", external_id: comment.fetch("id")) do |s|
        s.url = "https://www.reddit.com#{post.fetch("permalink")}" if post["permalink"]
        s.author = comment["author"]
        s.created_at_source = Time.at(comment.fetch("created_utc")) if comment["created_utc"]
        s.metadata = { subreddit: post["subreddit"], post_id: post["id"] }
      end

      brand = Brand.find_or_create_by!(name: post.fetch("subreddit"))

      Report.find_or_create_by!(source: source) do |report|
        report.brand = brand
        report.title = "Comment on #{post["title"]}"
        report.body_excerpt = comment["body"]&.slice(0, 500)
        report.permalink = source.url
        report.reported_at = Time.at(comment.fetch("created_utc")) if comment["created_utc"]
        report.raw_data = comment
      end
    end

    def normalize_keywords(keywords)
      cleaned = Array(keywords).map { |kw| kw.to_s.strip.downcase }.reject(&:empty?)
      return DEFAULT_KEYWORDS if cleaned.empty?

      cleaned
    end

    def matches_keywords?(*texts)
      haystack = texts.compact.join(" ").downcase
      return false if haystack.empty?

      @keywords.any? { |kw| haystack.include?(kw) }
    end
  end
end
