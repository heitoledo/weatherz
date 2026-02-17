class ForecastsController < ApplicationController
  def index
    return unless params[:address].present?

    @address = params[:address].strip
    result = resolve_location(@address)

    return @error = t("forecasts.errors.location_not_found") if result.nil?

    @zip_code = result.postal_code
    @state = result.state_code
    lat, lon = result.coordinates

    lang = I18n.locale.to_s.split("-").first
    cache_key = "forecast/#{lat}/#{lon}/#{lang}"
    @cached = Rails.cache.exist?(cache_key)
    @forecast = Rails.cache.fetch(cache_key, expires_in: 30.minutes) { WeatherService.new(lang: lang).fetch_forecast(lat: lat, lon: lon) }
  rescue WeatherService::Error => e
    @error = t("forecasts.errors.weather_unavailable", message: e.message)
  rescue Geocoder::Error => e
    @error = t("forecasts.errors.geocoding_error", message: e.message)
  end

  private

  def resolve_location(address)
    result = Geocoder.search(address).first
    return nil unless result&.coordinates&.any?

    result
  end
end
