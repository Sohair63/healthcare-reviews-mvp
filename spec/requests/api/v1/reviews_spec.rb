require "rails_helper"

RSpec.describe "Api::V1::Reviews" do
  let(:hospital) { create(:hospital) }
  let(:role) { create(:role) }
  let(:unit) { create(:unit, hospital: hospital) }
  let(:user) { create(:user, role: role, hospital: hospital) }
  let(:auth) { { "X-User-Id" => user.id } }

  describe "POST /api/v1/reviews" do
    let(:payload) { { review: { hospital_id: hospital.id, role_id: role.id, unit_id: unit.id, rating: 5, body: "great" } } }

    it "creates a review" do
      expect { post "/api/v1/reviews", params: payload, headers: auth }.to change(Review, :count).by(1)
      expect(response).to have_http_status(:created)
      expect(response.parsed_body["rating"]).to eq(5)
      expect(response.parsed_body["verified"]).to be(false)
    end

    it "requires authentication" do
      post "/api/v1/reviews", params: payload
      expect(response).to have_http_status(:unauthorized)
    end

    it "rejects invalid ratings" do
      post "/api/v1/reviews", params: { review: payload[:review].merge(rating: 9) }, headers: auth
      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "GET /api/v1/reviews" do
    it "reflects the submitter's current verification status on each review" do
      pending_user  = create(:user, role: role, hospital: hospital)
      verified_user = create(:user, :verified, role: role, hospital: hospital)
      create(:review, user: pending_user,  hospital: hospital, role: role, unit: unit, rating: 3)
      create(:review, user: verified_user, hospital: hospital, role: role, unit: unit, rating: 5)

      get "/api/v1/reviews", headers: auth
      reviews = response.parsed_body["reviews"].index_by { |r| r["rating"] }

      expect(reviews[5]["verified"]).to be(true)
      expect(reviews[3]["verified"]).to be(false)
    end
  end
end
