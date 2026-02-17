require "rails_helper"

RSpec.describe WeatherService do
  describe "#fetch_forecast" do
    subject(:forecast) { described_class.new.fetch_forecast(lat: lat, lon: lon) }

    let(:lat) { 40.7128 }
    let(:lon) { -74.0060 }

    context "when API responds successfully", :vcr_off do
      around { |example| VCR.turned_off { example.run } }

      let(:response_body) do
        { city: { name: "New York" }, list: [ {
          dt: Time.current.to_i,
          main: { temp_max: 55.0, temp_min: 42.0 },
          weather: [ { description: "clear sky", icon: "01d" } ]
        } ] }.to_json
      end

      before do
        stub_request(:get, /api\.openweathermap\.org\/data\/2\.5\/forecast/)
          .with(query: hash_including(lat: "40.7128", lon: "-74.006"))
          .to_return(status: 200, body: response_body)
      end

      it "returns the city name" do
        expect(forecast[:city]).to eq("New York")
      end

      it "sends lat/lon to the API" do
        forecast
        expect(WebMock).to have_requested(:get, /forecast/).with(query: hash_including(lat: "40.7128", lon: "-74.006"))
      end

      describe "each day", :aggregate_failures do
        it "includes date, high, low, description, and icon" do
          day = forecast[:days].first

          expect(day[:date]).to be_a(Date)
          expect(day[:high]).to be_a(Numeric)
          expect(day[:low]).to be_a(Numeric)
          expect(day[:high]).to be >= day[:low]
          expect(day[:description]).to be_present
          expect(day[:icon]).to be_present
        end
      end
    end

    context "when API returns an error", :vcr_off do
      around { |example| VCR.turned_off { example.run } }

      before do
        stub_request(:get, /api\.openweathermap\.org\/data\/2\.5\/forecast/)
          .to_return(status: 401, body: '{"message":"Invalid API key"}')
      end

      it "raises a WeatherService::Error" do
        expect { forecast }.to raise_error(WeatherService::Error, /401/)
      end
    end

    context "when API returns invalid JSON", :vcr_off do
      around { |example| VCR.turned_off { example.run } }

      before do
        stub_request(:get, /api\.openweathermap\.org\/data\/2\.5\/forecast/)
          .to_return(status: 200, body: "not json")
      end

      it "raises a WeatherService::Error" do
        expect { forecast }.to raise_error(WeatherService::Error, /Invalid JSON/)
      end
    end

    context "when the API is unreachable", :vcr_off do
      around { |example| VCR.turned_off { example.run } }

      before do
        stub_request(:get, /api\.openweathermap\.org\/data\/2\.5\/forecast/)
          .to_timeout
      end

      it "raises a WeatherService::Error" do
        expect { forecast }.to raise_error(WeatherService::Error, /request failed/)
      end
    end
  end

  describe "#initialize" do
    context "when no API key is configured" do
      before do
        allow(ENV).to receive(:[]).and_call_original
        allow(ENV).to receive(:[]).with("OPENWEATHERMAP_API_KEY").and_return(nil)
        allow(Rails.application.credentials).to receive(:dig).with(:openweathermap, :api_key).and_return(nil)
      end

      it "raises a WeatherService::Error" do
        expect { described_class.new }.to raise_error(WeatherService::Error, /not configured/)
      end
    end
  end
end
