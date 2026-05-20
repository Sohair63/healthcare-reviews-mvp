module Api
  module V1
    class HospitalsController < ApplicationController
      def show
        @hospital = Hospital.includes(:units).find(params[:id])
      end
    end
  end
end
