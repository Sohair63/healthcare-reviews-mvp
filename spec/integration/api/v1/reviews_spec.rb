require "swagger_helper"

RSpec.describe "Reviews API", type: :request do
  path "/api/v1/reviews" do
    get "List reviews" do
      tags "Reviews"
      produces "application/json"
      security [{ UserId: [] }]
      parameter name: :hospital_id, in: :query, type: :integer, required: false
      parameter name: :limit, in: :query, type: :integer, required: false

      response "200", "reviews returned" do
        let(:user) { create(:user) }
        let(:"X-User-Id") { user.id }
        let(:hospital_id) { nil }
        let(:limit) { nil }

        before { create(:review) }

        schema type: :object, properties: {
          reviews: { type: :array, items: { "$ref" => "#/components/schemas/Review" } }
        }

        run_test!
      end

      response "401", "unauthenticated" do
        let(:"X-User-Id") { nil }
        let(:hospital_id) { nil }
        let(:limit) { nil }
        run_test!
      end
    end

    post "Create a review" do
      tags "Reviews"
      consumes "application/json"
      produces "application/json"
      security [{ UserId: [] }]
      parameter name: :review, in: :body, schema: {
        type: :object,
        required: %w[review],
        properties: {
          review: {
            type: :object,
            required: %w[hospital_id role_id rating],
            properties: {
              hospital_id: { type: :integer },
              role_id: { type: :integer },
              unit_id: { type: :integer, nullable: true },
              rating: { type: :integer, minimum: 1, maximum: 5 },
              body: { type: :string, nullable: true }
            }
          }
        }
      }

      response "201", "review created" do
        let(:user) { create(:user) }
        let(:hospital) { create(:hospital) }
        let(:role) { create(:role) }
        let(:"X-User-Id") { user.id }
        let(:review) { { review: { hospital_id: hospital.id, role_id: role.id, rating: 4 } } }

        schema "$ref" => "#/components/schemas/Review"
        run_test!
      end

      response "422", "invalid rating" do
        let(:user) { create(:user) }
        let(:hospital) { create(:hospital) }
        let(:role) { create(:role) }
        let(:"X-User-Id") { user.id }
        let(:review) { { review: { hospital_id: hospital.id, role_id: role.id, rating: 11 } } }

        schema "$ref" => "#/components/schemas/Error"
        run_test!
      end
    end
  end
end
