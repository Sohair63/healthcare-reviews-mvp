module Api
  module V1
    class UsersController < ApplicationController
      before_action :require_admin!, only: :verification

      def verification
        @user = User.find(params[:id])
        result = Users::UpdateVerificationStatus.call(
          user: @user,
          status: params.require(:verification_status),
          reviewer: current_user,
          submission_id: params[:submission_id]
        )

        if result.success?
          render :verification
        else
          render json: { error: result.error }, status: :unprocessable_content
        end
      end
    end
  end
end
