require "rails_helper"

RSpec.describe "Api::V1::Hospitals" do
  let(:user) { create(:user) }
  let(:auth) { { "X-User-Id" => user.id } }

  describe "GET /api/v1/hospitals/:id" do
    let(:hospital) { create(:hospital) }
    let!(:unit) { create(:unit, hospital: hospital) }

    it "returns the hospital with units and aggregated review stats" do
      create(:review, hospital: hospital, unit: unit, rating: 4)
      create(:review, hospital: hospital, unit: unit, rating: 2)

      get "/api/v1/hospitals/#{hospital.id}", headers: auth

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body["id"]).to eq(hospital.id)
      expect(body["units"].first["id"]).to eq(unit.id)
      expect(body["review_count"]).to eq(2)
      expect(body["average_rating"]).to eq(3.0)
    end

    it "returns 404 for an unknown hospital" do
      get "/api/v1/hospitals/0", headers: auth
      expect(response).to have_http_status(:not_found)
    end

    it "requires authentication" do
      get "/api/v1/hospitals/#{hospital.id}"
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
