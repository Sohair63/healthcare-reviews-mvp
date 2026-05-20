Rails.application.routes.draw do
  mount Rswag::Ui::Engine => "/api-docs"
  mount Rswag::Api::Engine => "/api-docs"

  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      resources :hospitals, only: [:show]
      resources :reviews, only: [:create, :index]
      resources :verifications, only: [:create]
      resources :users, only: [] do
        patch :verification, on: :member
      end
    end
  end
end
