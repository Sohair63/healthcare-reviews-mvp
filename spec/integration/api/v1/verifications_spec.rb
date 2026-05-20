require "swagger_helper"

RSpec.describe "Verifications API", type: :request do
  path "/api/v1/verifications" do
    post "Submit a verification (badge + selfie)" do
      tags "Verifications"
      consumes "multipart/form-data"
      produces "application/json"
      security [{ UserId: [] }]
      parameter name: :badge,  in: :formData, type: :file, required: true
      parameter name: :selfie, in: :formData, type: :file, required: true
      parameter name: :notes,  in: :formData, type: :string, required: false

      response "201", "submission accepted" do
        let(:user) { create(:user) }
        let(:"X-User-Id") { user.id }
        let(:badge)  { Rack::Test::UploadedFile.new(StringIO.new("b"), "image/png", original_filename: "b.png") }
        let(:selfie) { Rack::Test::UploadedFile.new(StringIO.new("s"), "image/png", original_filename: "s.png") }
        let(:notes)  { "first attempt" }

        schema "$ref" => "#/components/schemas/VerificationSubmission"
        run_test!
      end
    end
  end
end
