module Authenticatable
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_user!
  end

  private

  def authenticate_user!
    @current_user = User.find_by(id: request.headers["X-User-Id"])
    render json: { error: "unauthorized" }, status: :unauthorized unless @current_user
  end

  def current_user
    @current_user
  end

  def require_admin!
    return if request.headers["X-Admin"] == "1"
    render json: { error: "forbidden" }, status: :forbidden
  end
end
