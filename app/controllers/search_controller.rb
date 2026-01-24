class SearchController < ApplicationController
  def index
    @brands = Brand.order(:name)
    @brand_query = params[:brand].to_s.strip
    @product_id = params[:product_id].to_s.strip

    @brand = find_brand(@brand_query)
    @products = @brand&.products&.order(:name)
    @product = find_product(@products, @product_id)
    @brand_display_name = @brand&.name || @brand_query

    if @brand
      scoped_reports = @brand.reports
      scoped_reports = scoped_reports.where(product_id: @product.id) if @product
      @reports = scoped_reports.order(reported_at: :desc).limit(100)
      prepare_country_pins(@reports)
      @reddit_posts = fetch_reddit_posts if @reports.none?
      @reddit_posts ||= []
    elsif @brand_query.present?
      @reports = Report.none
      @country_pins = []
      @unknown_countries = []
      @reddit_posts = fetch_reddit_posts(@brand_query)
    else
      @reports = Report.none
      @country_pins = []
      @unknown_countries = []
      @reddit_posts = []
    end
  end

  private

  def find_brand(query)
    return if query.blank?

    normalized = query.downcase
    Brand.where("lower(name) = ?", normalized).first ||
      Brand.where("lower(name) LIKE ?", "%#{normalized}%").first
  end

  def find_product(products, product_id)
    return if products.blank? || product_id.blank?

    products.find_by(id: product_id)
  end

  def prepare_country_pins(reports)
    @country_pins = []
    @unknown_countries = []

    reports.where.not(country: [ nil, "" ]).group(:country).count.each do |country, count|
      coords = CountryCoordinates.lookup(country)
      if coords
        @country_pins << {
          country: country,
          count: count,
          lat: coords[:lat],
          lon: coords[:lon]
        }
      else
        @unknown_countries << { country: country, count: count }
      end
    end
  end

  def fetch_reddit_posts(query = nil)
    query ||= [@brand&.name, @product&.name].compact.join(" ")
    RedditSearch.recent_posts(query, limit: 8, subreddit: "BuyItForLife")
  end
end
