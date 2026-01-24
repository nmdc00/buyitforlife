require "rails_helper"

RSpec.describe "Visual sanity", type: :system do
  it "captures the landing and search pages", if: ENV["VISUAL_SANITY"] == "1" do
    brand = Brand.create!(name: "Acme")
    product = Product.create!(name: "Rocket Skates", brand: brand)
    Report.create!(brand: brand, product: product, title: "Fail", country: "Canada")

    visit root_path
    save_screenshot(Rails.root.join("tmp", "screenshots", "landing.png"), full: true)

    visit search_path(brand: "Acme", product_id: product.id)
    save_screenshot(Rails.root.join("tmp", "screenshots", "search.png"), full: true)
  end

  it "skips without VISUAL_SANITY=1" do
    skip "Set VISUAL_SANITY=1 to run the visual sanity check."
  end
end
