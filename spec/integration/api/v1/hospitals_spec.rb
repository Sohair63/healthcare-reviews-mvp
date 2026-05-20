require "swagger_helper"

RSpec.describe "Hospitals API", type: :request do
  path "/api/v1/hospitals/{id}" do
    parameter name: :id, in: :path, type: :integer

    get "Fetch a hospital with units and review stats" do
      tags "Hospitals"
      produces "application/json"
      security [{ UserId: [] }]

      response "200", "hospital found" do
        let(:user) { create(:user) }
        let(:hospital) { create(:hospital) }
        let(:id) { hospital.id }
        let(:"X-User-Id") { user.id }

        schema type: :object, properties: {
          id: { type: :integer },
          name: { type: :string },
          city: { type: :string, nullable: true },
          state: { type: :string, nullable: true },
          units: {
            type: :array,
            items: { type: :object, properties: { id: { type: :integer }, name: { type: :string } } }
          },
          review_count: { type: :integer },
          average_rating: { type: :number, nullable: true }
        }
        run_test!
      end

      response "404", "hospital missing" do
        let(:user) { create(:user) }
        let(:id) { 0 }
        let(:"X-User-Id") { user.id }
        run_test!
      end
    end
  end
end
