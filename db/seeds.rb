buy_it_for_life = Brand.find_or_create_by!(name: "BuyItForLife") do |brand|
  brand.description = "Seed brand for early testing."
end

cast_iron = buy_it_for_life.products.find_or_create_by!(name: "Cast Iron Skillet") do |product|
  product.category = "Cookware"
  product.description = "Known for long-term durability when cared for."
end

source = Source.find_or_create_by!(source_type: "reddit", external_id: "seed-post-1") do |s|
  s.url = "https://www.reddit.com/r/BuyItForLife/"
  s.author = "seed"
  s.created_at_source = Time.current
  s.metadata = { seeded: true }
end

Report.find_or_create_by!(source: source) do |report|
  report.brand = buy_it_for_life
  report.product = cast_iron
  report.title = "Seed report for testing"
  report.body_excerpt = "Example report seeded for local UI testing."
  report.permalink = source.url
  report.reported_at = Time.current
end
