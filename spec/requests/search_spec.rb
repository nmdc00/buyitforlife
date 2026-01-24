require "rails_helper"
require "cgi"

RSpec.describe "Search", type: :request do
  let!(:brand) { Brand.create!(name: "Acme") }
  let!(:product) { Product.create!(name: "Rocket Skates", brand: brand) }

  describe "GET /search" do
    it "renders product selection after finding a brand" do
      get search_path, params: { brand: "Acme" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Product (optional)")
      expect(response.body).to include(product.name)
    end

    it "returns pins for reports with known countries" do
      Report.create!(brand: brand, product: product, title: "Fail", country: "Canada")

      get search_path, params: { brand: "Acme", product_id: product.id }

      expect(response).to have_http_status(:ok)
      doc = Nokogiri::HTML(response.body)
      canvas = doc.at_css("canvas[data-globe='true']")
      expect(canvas["data-texture-url"]).to include("unnamed-")
      raw_pins = canvas["data-pins"]
      pins = JSON.parse(CGI.unescapeHTML(raw_pins))

      expect(pins.first["country"]).to eq("Canada")
      expect(pins.first["lat"]).to eq(56.1304)
    end

    it "shows a Reddit fallback when no reports exist" do
      allow(RedditSearch).to receive(:recent_posts).and_return([
        {
          title: "Fresh post",
          subreddit: "gadgets",
          created_utc: 1_700_000_000,
          permalink: "https://www.reddit.com/r/gadgets/abc"
        }
      ])

      get search_path, params: { brand: "Acme", product_id: product.id }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Recent Reddit posts")
      expect(response.body).to include("Fresh post")
    end

    it "shows a Reddit fallback when the brand is unknown" do
      allow(RedditSearch).to receive(:recent_posts).and_return([
        {
          title: "Unknown brand post",
          subreddit: "gadgets",
          created_utc: 1_700_000_000,
          permalink: "https://www.reddit.com/r/gadgets/xyz"
        }
      ])

      get search_path, params: { brand: "NonexistentCo" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("No reports for NonexistentCo yet.")
      expect(response.body).to include("Unknown brand post")
    end
  end
end
