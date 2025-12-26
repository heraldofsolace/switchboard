Rails.application.routes.draw do
  root "home#index"
  devise_for :users,
  controllers: {
    sessions: "users/sessions",
    registrations: "users/registrations",
    passwords: "users/passwords",
    confirmations: "users/confirmations"
  }

  namespace :api do
    namespace :v1 do
      post "flags/evaluate", to: "flags#evaluate"
    end
  end

  # config/routes.rb
  namespace :admin do
    resources :projects, only: [ :index, :show, :new, :create ] do
      resources :environments, only: [ :new, :create, :destroy ] do
        resources :feature_flags, only: [ :index, :show, :new, :create, :update ] do
          post :simulate, on: :member
        end
        resources :environment_api_keys, only: [ :index, :new, :create, :show ] do
          patch :revoke, on: :member
        end
      end
    end

    resources :projects, only: [] do
      resources :environments, only: [] do
        resources :environment_feature_flags, only: [] do
          resources :flag_rules, only: [ :create, :update, :destroy ]
        end
      end
    end
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
