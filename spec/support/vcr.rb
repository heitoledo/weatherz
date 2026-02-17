require "vcr"

VCR.configure do |config|
  config.cassette_library_dir = "spec/cassettes"
  config.hook_into :webmock
  config.configure_rspec_metadata!
  config.filter_sensitive_data("<OPENWEATHERMAP_API_KEY>") do
    ENV["OPENWEATHERMAP_API_KEY"] || Rails.application.credentials.dig(:openweathermap, :api_key) || ""
  end
  config.default_cassette_options = { record: :new_episodes, match_requests_on: [ :method, :host, :path, :query ] }
end
