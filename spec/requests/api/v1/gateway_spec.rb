# spec/requests/api/v1/gateway_spec.rb
require "rails_helper"

RSpec.describe "Api::V1::Gateway", type: :request do
  let(:valid_headers) { auth_headers }

  # ─── WEATHER ────────────────────────────────────────────────────────────────
  describe "POST /api/v1/gateway/weather" do
    let(:url) { "/api/v1/gateway/weather" }

    context "with valid payload" do
      let(:payload) { { data: { city: "lima", temperature: 25, unit: "celsius" } } }

      it "returns status 200" do
        post url, params: payload.to_json, headers: valid_headers
        expect(response).to have_http_status(:ok)
      end

      it "transforms the city to titlecase" do
        post url, params: payload.to_json, headers: valid_headers
        expect(json["data"]["city"]).to eq("Lima")
      end

      it "returns all three temperature units" do
        post url, params: payload.to_json, headers: valid_headers
        temp = json["data"]["temperature"]
        expect(temp).to include("celsius", "fahrenheit", "kelvin")
      end

      it "returns a comfort_level" do
        post url, params: payload.to_json, headers: valid_headers
        expect(json["data"]["comfort_level"]).to eq("warm")
      end

      it "converts fahrenheit to celsius correctly" do
        payload[:data][:temperature] = 32
        payload[:data][:unit] = "fahrenheit"
        post url, params: payload.to_json, headers: valid_headers
        expect(json["data"]["temperature"]["celsius"]).to eq(0.0)
      end
    end

    context "without a token" do
      it "returns 401" do
        post url, params: { data: {} }.to_json, headers: { "Content-Type" => "application/json" }
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "with expired token" do
      it "returns 401" do
        headers = auth_headers(generate_token(exp: 1.hour.ago))
        post url, params: { data: {} }.to_json, headers: headers
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "with invalid data" do
      it "returns 422 when city is missing" do
        post url, params: { data: { temperature: 20 } }.to_json, headers: valid_headers
        expect(response).to have_http_status(:unprocessable_content)
        expect(json["message"]).to include("City")
      end

      it "returns 422 when temperature is not numeric" do
        post url, params: { data: { city: "Lima", temperature: "hot" } }.to_json, headers: valid_headers
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  # ─── STATS ──────────────────────────────────────────────────────────────────

    describe "POST /api/v1/gateway/stats" do
			let(:url)     { "/api/v1/gateway/stats" }
			let(:numbers) { [1, 2, 3, 4, 5, 5, 6] }
			let(:payload) { { data: { numbers: numbers, label: "test_set" } } }

			context "with valid payload" do
				# UN solo before que corre una vez para todos los its de este context
				before { post url, params: payload.to_json, headers: valid_headers }

				it "returns 200"          do expect(response).to have_http_status(:ok) end
				it "returns count"        do expect(json["data"]["count"]).to eq(7) end
				it "returns mean"         do expect(json["data"]["mean"]).to be_within(0.001).of(26.0 / 7) end
				it "returns median"       do expect(json["data"]["median"]).to eq(4) end
				it "returns mode"         do expect(json["data"]["mode"]).to eq([5]) end
				it "returns min"          do expect(json["data"]["min"]).to eq(1) end
				it "returns max"          do expect(json["data"]["max"]).to eq(6) end
				it "returns std_dev"      do expect(json["data"]).to have_key("std_dev") end
				it "returns percentiles"  do expect(json["data"]["percentiles"]).to have_key("p75") end
			end

			context "with invalid payload" do
				it "returns 422 when numbers is empty" do
				post url, params: { data: { numbers: [] } }.to_json, headers: valid_headers
				expect(response).to have_http_status(:unprocessable_content)
				end

				it "returns 422 when numbers contains strings" do
				post url, params: { data: { numbers: [1, "two", 3] } }.to_json, headers: valid_headers
				expect(response).to have_http_status(:unprocessable_content)
				end
			end
    end

  # ─── ANALYZE ────────────────────────────────────────────────────────────────
  describe "POST /api/v1/gateway/analyze" do
		let(:url)     { "/api/v1/gateway/analyze" }
		let(:text)    { "Ruby on Rails is a great framework. It makes development wonderful." }
		let(:payload) { { data: { text: text, transformations: %w[uppercase sentiment word_count] } } }

		context "with valid payload" do
			before { post url, params: payload.to_json, headers: valid_headers }

			it "returns 200"           do expect(response).to have_http_status(:ok) end
			it "returns uppercase"     do expect(json["data"]["uppercase"]).to eq(text.upcase) end
			it "returns sentiment"     do expect(json["data"]["sentiment"]["label"]).to eq("positive") end
			it "returns word_count"    do expect(json["data"]["word_count"]).to be_a(Hash) end
			it "returns word count"    do expect(json["data"]["words"]).to eq(11) end
		end

		context "with invalid transformation" do
			it "returns 422" do
				post url, params: { data: { text: "hello", transformations: ["hack"] } }.to_json, headers: valid_headers
				expect(response).to have_http_status(:unprocessable_content)
				expect(json["message"]).to include("Invalid transformations")
			end
		end
	end

  def json
    JSON.parse(response.body)
  end
end