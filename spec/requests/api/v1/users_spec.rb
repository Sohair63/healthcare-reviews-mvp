require "rails_helper"

RSpec.describe "Api::V1::Users" do
  let(:admin) { create(:user) }
  let(:user)  { create(:user) }
  let(:admin_headers) { { "X-User-Id" => admin.id, "X-Admin" => "1" } }

  describe "PATCH /api/v1/users/:id/verification" do
    it "marks the user verified" do
      patch "/api/v1/users/#{user.id}/verification",
        params: { verification_status: "verified" }, headers: admin_headers
      expect(response).to have_http_status(:ok)
      expect(user.reload).to be_verified
    end

    it "is forbidden without the admin header" do
      patch "/api/v1/users/#{user.id}/verification",
        params: { verification_status: "verified" }, headers: { "X-User-Id" => admin.id }
      expect(response).to have_http_status(:forbidden)
    end

    it "reverts to pending and clears verified_at" do
      user.update!(verification_status: :verified, verified_at: Time.current)
      patch "/api/v1/users/#{user.id}/verification",
        params: { verification_status: "pending" }, headers: admin_headers
      expect(response).to have_http_status(:ok)
      expect(user.reload.verification_status).to eq("pending")
      expect(user.verified_at).to be_nil
    end
  end
end
