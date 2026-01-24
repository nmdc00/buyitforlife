require "net/http"
require "json"

class RedditSearch
  BASE_URL = "https://oauth.reddit.com/search".freeze
  TOKEN_URL = "https://www.reddit.com/api/v1/access_token".freeze
  MAX_RETRIES = 3
  RETRY_BASE_SECONDS = 2

  def self.recent_posts(query, limit: 10, subreddit: nil)
    return [] if query.blank?
    return [] unless credentials_present?

    uri = URI(BASE_URL)
    params = {
      q: query,
      sort: "new",
      limit: limit
    }
    if subreddit.present?
      params[:subreddit] = subreddit
      params[:restrict_sr] = 1
    end
    uri.query = URI.encode_www_form(params)

    response = oauth_get(uri)

    return [] unless response.is_a?(Net::HTTPSuccess)

    posts = parse_posts(response.body)
    posts.sort_by { |post| post[:created_utc].to_i }.reverse
  rescue JSON::ParserError, SocketError, Timeout::Error, Errno::ECONNRESET, Errno::ETIMEDOUT
    []
  end

  def self.parse_posts(body)
    payload = JSON.parse(body)
    children = payload.dig("data", "children") || []
    children.filter_map do |child|
      data = child["data"] || {}
      next if data["title"].blank? || data["permalink"].blank?

      {
        title: data["title"],
        subreddit: data["subreddit"],
        created_utc: data["created_utc"],
        score: data["score"],
        comments: data["num_comments"],
        permalink: "https://www.reddit.com#{data["permalink"]}"
      }
    end
  end

  def self.oauth_get(uri)
    request = Net::HTTP::Get.new(uri)
    request["User-Agent"] = user_agent
    request["Authorization"] = "bearer #{access_token}"
    response = request_with_retry(uri, request)
    if response.code.to_i == 401
      @access_token = nil
      request["Authorization"] = "bearer #{access_token}"
      response = request_with_retry(uri, request)
    end
    response
  end

  def self.request_with_retry(uri, request)
    attempts = 0
    loop do
      attempts += 1
      begin
        response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
          http.open_timeout = 5
          http.read_timeout = 10
          http.request(request)
        end
      rescue Net::ReadTimeout, Net::OpenTimeout
        raise if attempts > MAX_RETRIES

        sleep(RETRY_BASE_SECONDS * attempts)
        next
      end

      return response unless response.code.to_i == 429
      raise "Rate limit exceeded after retries" if attempts > MAX_RETRIES

      wait_seconds = response["x-ratelimit-reset"].to_i
      wait_seconds = [wait_seconds, RETRY_BASE_SECONDS * attempts].max
      sleep(wait_seconds)
    end
  end

  def self.access_token
    @access_token ||= begin
      uri = URI(TOKEN_URL)
      request = Net::HTTP::Post.new(uri)
      request.basic_auth(client_id, client_secret)
      request.set_form_data(
        "grant_type" => "refresh_token",
        "refresh_token" => refresh_token
      )
      request["User-Agent"] = user_agent

      response = request_with_retry(uri, request)
      body = JSON.parse(response.body)
      body.fetch("access_token")
    end
  end

  def self.user_agent
    ENV.fetch("REDDIT_USER_AGENT", "ProductQualityDb/0.1 (search-only)")
  end

  def self.client_id
    ENV["REDDIT_CLIENT_ID"]
  end

  def self.client_secret
    ENV["REDDIT_CLIENT_SECRET"]
  end

  def self.refresh_token
    ENV["REDDIT_REFRESH_TOKEN"]
  end

  def self.credentials_present?
    client_id.present? && client_secret.present? && refresh_token.present? && user_agent.present?
  end

  private_class_method :parse_posts, :oauth_get, :request_with_retry, :access_token, :user_agent,
    :client_id, :client_secret, :refresh_token, :credentials_present?
end
