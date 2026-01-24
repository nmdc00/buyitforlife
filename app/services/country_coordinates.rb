class CountryCoordinates
  COORDS = {
    "united states" => { lat: 39.8283, lon: -98.5795 },
    "united states of america" => { lat: 39.8283, lon: -98.5795 },
    "usa" => { lat: 39.8283, lon: -98.5795 },
    "us" => { lat: 39.8283, lon: -98.5795 },
    "canada" => { lat: 56.1304, lon: -106.3468 },
    "mexico" => { lat: 23.6345, lon: -102.5528 },
    "brazil" => { lat: -14.235, lon: -51.9253 },
    "argentina" => { lat: -38.4161, lon: -63.6167 },
    "chile" => { lat: -35.6751, lon: -71.543 },
    "united kingdom" => { lat: 55.3781, lon: -3.436 },
    "uk" => { lat: 55.3781, lon: -3.436 },
    "england" => { lat: 52.3555, lon: -1.1743 },
    "ireland" => { lat: 53.1424, lon: -7.6921 },
    "france" => { lat: 46.2276, lon: 2.2137 },
    "germany" => { lat: 51.1657, lon: 10.4515 },
    "spain" => { lat: 40.4637, lon: -3.7492 },
    "italy" => { lat: 41.8719, lon: 12.5674 },
    "portugal" => { lat: 39.3999, lon: -8.2245 },
    "netherlands" => { lat: 52.1326, lon: 5.2913 },
    "belgium" => { lat: 50.5039, lon: 4.4699 },
    "sweden" => { lat: 60.1282, lon: 18.6435 },
    "norway" => { lat: 60.472, lon: 8.4689 },
    "finland" => { lat: 61.9241, lon: 25.7482 },
    "poland" => { lat: 51.9194, lon: 19.1451 },
    "ukraine" => { lat: 48.3794, lon: 31.1656 },
    "greece" => { lat: 39.0742, lon: 21.8243 },
    "turkey" => { lat: 38.9637, lon: 35.2433 },
    "russia" => { lat: 61.524, lon: 105.3188 },
    "egypt" => { lat: 26.8206, lon: 30.8025 },
    "south africa" => { lat: -30.5595, lon: 22.9375 },
    "nigeria" => { lat: 9.082, lon: 8.6753 },
    "saudi arabia" => { lat: 23.8859, lon: 45.0792 },
    "united arab emirates" => { lat: 23.4241, lon: 53.8478 },
    "uae" => { lat: 23.4241, lon: 53.8478 },
    "israel" => { lat: 31.0461, lon: 34.8516 },
    "india" => { lat: 20.5937, lon: 78.9629 },
    "pakistan" => { lat: 30.3753, lon: 69.3451 },
    "bangladesh" => { lat: 23.685, lon: 90.3563 },
    "china" => { lat: 35.8617, lon: 104.1954 },
    "japan" => { lat: 36.2048, lon: 138.2529 },
    "south korea" => { lat: 35.9078, lon: 127.7669 },
    "korea" => { lat: 35.9078, lon: 127.7669 },
    "thailand" => { lat: 15.87, lon: 100.9925 },
    "vietnam" => { lat: 14.0583, lon: 108.2772 },
    "philippines" => { lat: 12.8797, lon: 121.774 },
    "malaysia" => { lat: 4.2105, lon: 101.9758 },
    "singapore" => { lat: 1.3521, lon: 103.8198 },
    "indonesia" => { lat: -0.7893, lon: 113.9213 },
    "australia" => { lat: -25.2744, lon: 133.7751 },
    "new zealand" => { lat: -40.9006, lon: 174.886 }
  }.freeze

  def self.lookup(country)
    return if country.blank?

    normalized = normalize(country)
    COORDS[normalized] || COORDS[normalized.delete(" ")]
  end

  def self.normalize(country)
    country.to_s.downcase.gsub(/[^a-z0-9]+/, " ").strip
  end
end
