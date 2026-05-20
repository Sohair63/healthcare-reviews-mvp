module Api
  module V1
    class ReviewsController < ApplicationController
      def index
        @reviews = Review.includes(:user, :hospital, :role, :unit).recent
        @reviews = @reviews.where(hospital_id: params[:hospital_id]) if params[:hospital_id].present?
        @reviews = @reviews.limit([params.fetch(:limit, 50).to_i, 200].min)
      end

      def create
        result = Reviews::Create.call(user: current_user, attributes: review_params)
        @review = result.review
        render :show, status: :created
      end

      private

      def review_params
        params.require(:review).permit(:hospital_id, :role_id, :unit_id, :rating, :body)
      end
    end
  end
end
