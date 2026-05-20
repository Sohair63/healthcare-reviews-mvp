require "swagger_helper"

RSpec.describe "Users API", type: :request do
  path "/api/v1/users/{id}/verification" do
    parameter name: :id, in: :path, type: :integer

    patch "Update a user's verification status (admin)" do
      tags "Users"
      consumes "application/json"
      produces "application/json"
      security [{ UserId: [], Admin: [] }]
      parameter name: :body, in: :body, schema: {
        type: :object,
        required: %w[verification_status],
        properties: {
          verification_status: { type: :string, enum: %w[pending verified rejected] },
          submission_id: { type: :integer, nullable: true }
        }
      }

      response "200", "status updated" do
        let(:admin) { create(:user) }
        let(:target) { create(:user) }
        let(:id) { target.id }
        let(:"X-User-Id") { admin.id }
        let(:"X-Admin") { "1" }
        let(:body) { { verification_status: "verified" } }

        schema type: :object, properties: {
          user_id: { type: :integer },
          verification_status: { type: :string },
          verified_at: { type: :string, format: "date-time", nullable: true }
        }
        run_test!
      end

      response "403", "not an admin" do
        let(:admin) { create(:user) }
        let(:target) { create(:user) }
        let(:id) { target.id }
        let(:"X-User-Id") { admin.id }
        let(:"X-Admin") { nil }
        let(:body) { { verification_status: "verified" } }
        run_test!
      end
    end
  end
end
