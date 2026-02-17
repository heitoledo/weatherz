require "rails_helper"

RSpec.describe ForecastsController, type: :request do
  describe "GET /" do
    let(:forecast_response) do
      { city: { name: "New York" }, list: [ {
        dt: Time.current.to_i,
        main: { temp_max: 55.0, temp_min: 42.0 },
        weather: [ { description: "clear sky", icon: "01d" } ]
      } ] }.to_json
    end

    context "without address" do
      before { get root_path }

      it "renders successfully" do
        expect(response).to have_http_status(:success)
      end

      it "displays the search form" do
        expect(response.body).to include('name="address"')
      end

      it "displays the submit button" do
        expect(response.body).to include("Get Forecast")
      end

      it "displays the language switcher" do
        expect(response.body).to include("Português")
      end
    end

    context "with a valid address" do
      before do
        stub_request(:get, /api\.openweathermap\.org\/data\/2\.5\/forecast/)
          .to_return(status: 200, body: forecast_response)
        get root_path, params: { address: "10001" }
      end

      it "renders successfully" do
        expect(response).to have_http_status(:success)
      end

      it "displays the city name" do
        expect(response.body).to include("New York")
      end

      it "displays today's forecast" do
        expect(response.body).to include("Today")
      end
    end

    context "with a blank address" do
      before { get root_path, params: { address: "" } }

      it "renders successfully" do
        expect(response).to have_http_status(:success)
      end

      it "does not display forecast results" do
        expect(response.body).not_to include("Today")
      end
    end

    context "with an unresolvable address" do
      before do
        Geocoder::Lookup::Test.add_stub("xyznonexistent", [])
        get root_path, params: { address: "xyznonexistent" }
      end

      it "renders successfully" do
        expect(response).to have_http_status(:success)
      end

      it "displays a location error" do
        expect(response.body).to include("Could not find a location")
      end
    end

    context "when the result is cached" do
      before do
        stub_request(:get, /api\.openweathermap\.org\/data\/2\.5\/forecast/)
          .to_return(status: 200, body: forecast_response)
      end

      it "shows cache indicator on second request" do
        get root_path, params: { address: "10001" }
        expect(response.body).not_to include("Cached result")

        get root_path, params: { address: "10001" }
        expect(response.body).to include("Cached result")
      end
    end

    context "when the API returns an error" do
      before do
        stub_request(:get, /api\.openweathermap\.org\/data\/2\.5\/forecast/)
          .to_return(status: 500, body: '{"message":"Internal error"}')
        get root_path, params: { address: "10001" }
      end

      it "renders successfully" do
        expect(response).to have_http_status(:success)
      end

      it "displays an error message" do
        expect(response.body).to include("Weather data unavailable")
      end
    end

    context "with locale=pt-BR" do
      before { get root_path, params: { locale: "pt-BR" } }

      it "renders the page in Portuguese" do
        expect(response.body).to include("Insira um endereço para ver a previsão do tempo")
      end

      it "displays the Portuguese submit button" do
        expect(response.body).to include("Ver Previsão")
      end

      it "shows the English language switcher" do
        expect(response.body).to include("English")
      end
    end

    context "with locale=pt-BR and a valid address" do
      before do
        stub_request(:get, /api\.openweathermap\.org\/data\/2\.5\/forecast/)
          .to_return(status: 200, body: forecast_response)
        get root_path, params: { address: "10001", locale: "pt-BR" }
      end

      it "displays 'Hoje' instead of 'Today'" do
        expect(response.body).to include("Hoje")
      end
    end

    context "with an invalid locale" do
      before { get root_path, params: { locale: "xx" } }

      it "falls back to English" do
        expect(response.body).to include("Enter an address to get the current forecast")
      end
    end
  end
end
