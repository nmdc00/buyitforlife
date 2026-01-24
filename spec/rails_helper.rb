ENV["RAILS_ENV"] ||= "test"

require File.expand_path("../config/environment", __dir__)
abort("The Rails environment is running in production mode!") if Rails.env.production?
require "rspec/rails"
require "capybara/rspec"

begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => error
  abort error.to_s.strip
end

RSpec.configure do |config|
  config.use_transactional_fixtures = true
  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!

  config.before(:each, type: :system) do
    if ENV["VISUAL_SANITY"] == "1"
      Capybara.register_driver :headless_chrome_custom do |app|
        options = Selenium::WebDriver::Chrome::Options.new
        options.add_argument("--headless=new")
        options.add_argument("--disable-gpu")
        options.add_argument("--no-sandbox")
        options.add_argument("--window-size=1400,900")
        options.binary = ENV.fetch("CHROME_BIN", "/usr/bin/google-chrome")

        service = Selenium::WebDriver::Chrome::Service.new(path: "/usr/bin/chromedriver")
        Capybara::Selenium::Driver.new(app, browser: :chrome, options: options, service: service)
      end

      driven_by :headless_chrome_custom
    else
      driven_by :rack_test
    end
  end
end
