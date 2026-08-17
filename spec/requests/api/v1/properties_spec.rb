require "rails_helper"

RSpec.describe "API::V1::Properties", type: :request do
  before do
    create_list(:property, 3, status: :available, property_type: :house)
    create(:property, title: "Sala Comercial Central", status: :sold,
                      property_type: :commercial, address_city: "Goiânia")
  end

  describe "GET /api/v1/properties" do
    it "returns a paginated, restricted representation" do
      get api_v1_properties_path, as: :json

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.size).to eq(4)
      expect(response.parsed_body.first.keys).to match_array(
        %w[address_city address_state id price title]
      )
    end
  end

  describe "GET /api/v1/properties/summary" do
    it "returns totals grouped by status and type" do
      get summary_api_v1_properties_path, as: :json

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to include("total" => 4)
      expect(response.parsed_body["by_status"]).to include(
        "available" => 3,
        "sold" => 1
      )
      expect(response.parsed_body["by_type"]).to include(
        "house" => 3,
        "commercial" => 1
      )
    end
  end

  describe "GET /api/v1/properties/search" do
    it "filters properties using allowed Ransack attributes" do
      get search_api_v1_properties_path,
          params: { q: { title_cont: "Comercial", address_city_eq: "Goiânia" } },
          as: :json

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.size).to eq(1)
      expect(response.parsed_body.first["title"]).to eq("Sala Comercial Central")
    end

    it "limits the result to ten properties" do
      create_list(:property, 10)

      get search_api_v1_properties_path, as: :json

      expect(response.parsed_body.size).to eq(10)
    end
  end
end
