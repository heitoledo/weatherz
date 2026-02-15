# CLAUDE.md

## Project overview

Weatherz is a Rails 8.1.2 application running Ruby 3.4.8 with SQLite3. Uses Hotwire (Turbo + Stimulus), Propshaft for assets, and Importmap for JavaScript.

## Commands

- `bin/setup` — install dependencies and prepare the database
- `bin/dev` — start the development server
- `bin/rails test` — run all tests
- `bin/rails test path/to/test_file.rb` — run a single test file
- `bin/rails test path/to/test_file.rb:LINE` — run a single test by line number
- `bin/rails test:system` — run system tests
- `bin/rubocop` — lint (RuboCop with rubocop-rails-omakase)
- `bin/brakeman` — security scan
- `bin/bundler-audit` — gem vulnerability audit
- `bin/ci` — full CI pipeline (setup, lint, security audits, tests, seed check)
- `bin/rails db:prepare` — prepare database

## Architecture

- **Solid Stack**: Solid Queue (jobs), Solid Cache (caching), Solid Cable (WebSockets) — no Redis
- **Multi-database SQLite**: production uses separate databases for primary, cache, queue, and cable (see `config/database.yml`)
- **Deployment**: Kamal with Thruster (asset caching/compression) via Docker

## Testing

- Minitest with parallel execution (`parallelize(workers: :number_of_processors)`)
- Fixtures in `test/fixtures/*.yml`
- System tests: Capybara + Selenium

## Code style

RuboCop with `rubocop-rails-omakase` (Basecamp/Rails conventions). Run `bin/rubocop` before committing.
