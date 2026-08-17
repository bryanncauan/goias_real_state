require "sidekiq/web"

Rails.application.routes.draw do
  devise_for :users

  authenticate :user, ->(user) { user.admin? } do
    mount Sidekiq::Web => "/sidekiq"
  end

  get "dashboard", to: "dashboard#index", as: :admin_dashboard
  get "broker_dashboard", to: "dashboard#broker", as: :broker_dashboard

  resources :properties do
    collection do
      get :my_properties
    end

    member do
      post :favorite
    end
  end

  namespace :api do
    namespace :v1 do
      resources :properties, only: :index do
        collection do
          get :summary
          get :search
        end
      end
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check

  root "properties#index"
end
