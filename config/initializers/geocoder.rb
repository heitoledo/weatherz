Geocoder.configure(
  # Use Nominatim (OpenStreetMap) — free, no API key required
  lookup: :nominatim,
  # Required by Nominatim Terms of Service
  http_headers: { "User-Agent" => "Weatherz Rails App" },
  timeout: 5,
  units: :mi
)

if Rails.env.test?
  Geocoder.configure(lookup: :test, ip_lookup: :test)

  Geocoder::Lookup::Test.set_default_stub(
    [ { "postal_code" => "10001", "state" => "New York", "state_code" => "NY", "country_code" => "us", "coordinates" => [ 40.7128, -74.0060 ] } ]
  )
end
