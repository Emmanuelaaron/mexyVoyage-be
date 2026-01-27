Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # API routes
  namespace :api do
    namespace :v1 do
      # Authentication routes
      devise_for :users, controllers: {
        registrations: 'api/v1/registrations',
        sessions: 'api/v1/sessions'
      }, path: 'users', path_names: {
        sign_in: 'sign_in',
        sign_out: 'sign_out',
        sign_up: 'sign_up'
      }

      # User profile routes
      resource :user, only: [:show, :update], controller: 'users'
    end
  end
end
