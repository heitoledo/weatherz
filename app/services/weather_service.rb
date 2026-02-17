class WeatherService
  BASE_URL = "https://api.openweathermap.org/data/2.5"
  FORECAST_DAYS = 5

  class Error < StandardError; end

  def initialize(api_key: nil, lang: "en")
    @api_key = api_key || Rails.application.credentials.dig(:openweathermap, :api_key) || ENV["OPENWEATHERMAP_API_KEY"]
    raise Error, "OpenWeatherMap API key is not configured" if @api_key.blank?
    @lang = lang
  end

  def fetch_forecast(lat:, lon:)
    data = get("forecast", lat: lat, lon: lon)

    {
      city: data.dig("city", "name"),
      days: parse_days(data)
    }
  end

  private

  def connection
    @connection ||= Faraday.new(url: BASE_URL) do |f|
      f.params[:appid] = @api_key
      f.params[:units] = "imperial"
      f.params[:lang] = @lang
      f.options.open_timeout = 5
      f.options.timeout = 10
    end
  end

  def get(path, params = {})
    response = connection.get(path, params)

    raise Error, "Weather API returned #{response.status}: #{response.reason_phrase}" unless response.success?

    JSON.parse(response.body)
  rescue Faraday::Error => e
    raise Error, "Weather API request failed: #{e.message}"
  rescue JSON::ParserError => e
    raise Error, "Invalid JSON from Weather API: #{e.message}"
  end

  def parse_days(data)
    extended_forecast = data["list"].group_by { |entry| Time.zone.at(entry["dt"]).to_date }.first(FORECAST_DAYS)

    extended_forecast.map do |date, entries|
      {
        date: date,
        high: entries.filter_map { |e| e.dig("main", "temp_max") }.max,
        low: entries.filter_map { |e| e.dig("main", "temp_min") }.min,
        description: entries.first.dig("weather", 0, "description"),
        icon: entries.first.dig("weather", 0, "icon")
      }
    end
  end
end
