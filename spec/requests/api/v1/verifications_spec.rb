require "rails_helper"

RSpec.describe "Api::V1::Verifications" do
  let(:user) { create(:user) }
  let(:auth) { { "X-User-Id" => user.id } }

  def upload(name)
    Rack::Test::UploadedFile.new(StringIO.new("bytes"), "image/png", original_filename: name)
  end

  it "creates a verification submission with badge + selfie" do
    expect {
      post "/api/v1/verifications",
        params: { badge: upload("badge.png"), selfie: upload("selfie.png"), notes: "first" },
        headers: auth
    }.to change(VerificationSubmission, :count).by(1)

    expect(response).to have_http_status(:created)
    expect(response.parsed_body["status"]).to eq("submitted")
  end

  it "leaves the user pending until an admin acts" do
    post "/api/v1/verifications",
      params: { badge: upload("b.png"), selfie: upload("s.png") },
      headers: auth
    expect(user.reload).not_to be_verified
  end
end
