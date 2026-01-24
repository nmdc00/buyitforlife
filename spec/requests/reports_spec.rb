require "rails_helper"

RSpec.describe "Reports", type: :request do
  let!(:brand) { Brand.create!(name: "Acme") }

  describe "POST /reports" do
    it "saves country and does not require a photo" do
      expect do
        post reports_path, params: {
          report: {
            brand_id: brand.id,
            title: "Broken widget",
            body_excerpt: "Stopped working after a week.",
            country: "Canada"
          }
        }
      end.to change(Report, :count).by(1)

      report = Report.last
      expect(report.country).to eq("Canada")
      expect(report.evidences.count).to eq(0)
      expect(response).to redirect_to(report_path(report))
    end

    it "creates a photo evidence entry when photo_url is provided" do
      expect do
        post reports_path, params: {
          report: {
            brand_id: brand.id,
            title: "Battery leak",
            photo_url: "https://example.com/photo.jpg"
          }
        }
      end.to change(Evidence, :count).by(1)

      evidence = Evidence.last
      expect(evidence.kind).to eq("photo")
      expect(evidence.url).to eq("https://example.com/photo.jpg")
    end
  end
end
