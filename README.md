# Weatherz

A weather forecast app built with Rails 8.1.2 and Ruby 3.4.8. Enter an address, city, or zip code to get a 5-day forecast powered by the OpenWeatherMap API.

## Features

- 5-day weather forecast by address, city, or zip code
- Geocoding via Nominatim (no API key required)
- 30-minute caching per location
- Fahrenheit/Celsius toggle
- Internationalization (English and Brazilian Portuguese)

## Tech Stack

- **Framework**: Rails 8.1.2 / Ruby 3.4.8
- **Database**: SQLite3 (multi-database in production)
- **Frontend**: Hotwire (Turbo + Stimulus), Bootstrap 5, Propshaft, Importmap
- **Solid Stack**: Solid Queue, Solid Cache, Solid Cable (no Redis)
- **Deployment**: Kamal with Thruster via Docker
- **Weather data**: OpenWeatherMap API via `WeatherService`
- **Geocoding**: Geocoder gem with Nominatim

## Setup

```sh
bin/setup
```

Set your OpenWeatherMap API key via Rails credentials or the `OPENWEATHERMAP_API_KEY` environment variable.

## Development

```sh
bin/dev
```

## Testing

```sh
bundle exec rspec
```

RSpec with VCR cassettes for HTTP interactions and WebMock for error scenarios.

## Linting & Security

```sh
bin/rubocop        # RuboCop (rubocop-rails-omakase)
bin/brakeman       # Security scan
bin/bundler-audit  # Gem vulnerability audit
bin/ci             # Full CI pipeline
```
