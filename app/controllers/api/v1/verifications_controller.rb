module Api
  module V1
    class VerificationsController < ApplicationController
      def create
        result = Verifications::Create.call(
          user: current_user,
          badge: params.require(:badge),
          selfie: params.require(:selfie),
          notes: params[:notes]
        )
        @submission = result.submission
        render :show, status: :created
      end
    end
  end
end
