require "rails_helper"

RSpec.configure do |config|
  config.openapi_root = Rails.root.join("swagger").to_s

  config.openapi_specs = {
    "v1/swagger.yaml" => {
      openapi: "3.0.1",
      info: {
        title: "Healthcare Reviews API",
        version: "v1",
        description: "MVP API for clinician-submitted hospital reviews and identity verification."
      },
      paths: {},
      servers: [
        { url: "http://localhost:{port}", variables: { port: { default: "3000" } } }
      ],
      components: {
        securitySchemes: {
          UserId: { type: :apiKey, name: "X-User-Id", in: :header },
          Admin:  { type: :apiKey, name: "X-Admin",   in: :header }
        },
        schemas: {
          Review: {
            type: :object,
            properties: {
              id: { type: :integer },
              rating: { type: :integer, minimum: 1, maximum: 5 },
              body: { type: :string, nullable: true },
              hospital_id: { type: :integer },
              role_id: { type: :integer },
              unit_id: { type: :integer, nullable: true },
              verified: { type: :boolean },
              created_at: { type: :string, format: "date-time" },
              submitter: {
                type: :object,
                properties: {
                  id: { type: :integer },
                  verification_status: { type: :string, enum: %w[pending verified rejected] }
                }
              }
            }
          },
          VerificationSubmission: {
            type: :object,
            properties: {
              id: { type: :integer },
              user_id: { type: :integer },
              status: { type: :string, enum: %w[submitted approved rejected] },
              badge_url: { type: :string },
              selfie_url: { type: :string },
              created_at: { type: :string, format: "date-time" }
            }
          },
          Error: {
            type: :object,
            properties: { error: { type: :string }, errors: { type: :object } }
          }
        }
      }
    }
  }

  config.openapi_format = :yaml
end
