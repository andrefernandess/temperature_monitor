Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :sensors, only: [:index, :show, :create, :update, :destroy] do
        resources :temperature_readings, only: [:index, :create], module: :sensors
        resources :temperature_alerts, only: [:index], module: :sensors
        get :latest_reading, on: :member
        get :average, on: :member
      end
    end
  end
end
