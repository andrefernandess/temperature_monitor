require 'karafka/web'

Rails.application.routes.draw do
  # Karafka Web UI Dashboard
  mount Karafka::Web::App, at: '/karafka'
  mount LetterOpenerWeb::Engine, at: '/letter_opener' if Rails.env.development?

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
