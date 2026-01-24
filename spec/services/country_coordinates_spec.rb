require "rails_helper"

RSpec.describe CountryCoordinates do
  describe ".lookup" do
    it "normalizes country names" do
      coords = described_class.lookup(" United States ")
      expect(coords[:lat]).to eq(39.8283)
    end

    it "handles common aliases" do
      coords = described_class.lookup("U.S.")
      expect(coords[:lon]).to eq(-98.5795)
    end

    it "returns nil for unknown countries" do
      expect(described_class.lookup("Atlantis")).to be_nil
    end
  end
end
