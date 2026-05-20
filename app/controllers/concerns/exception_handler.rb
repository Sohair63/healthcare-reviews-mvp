module ExceptionHandler
  extend ActiveSupport::Concern

  included do
    rescue_from ActiveRecord::RecordNotFound do |e|
      render json: { error: "not_found", message: e.message }, status: :not_found
    end

    rescue_from ActiveRecord::RecordInvalid do |e|
      render json: { error: "invalid", errors: e.record.errors.as_json }, status: :unprocessable_content
    end

    rescue_from ActionController::ParameterMissing do |e|
      render json: { error: "missing_parameter", param: e.param }, status: :bad_request
    end
  end
end
