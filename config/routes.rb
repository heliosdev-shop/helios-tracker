HeliosTracker::Engine.routes.draw do
  namespace :api do
    resources :all_users, only: [:index]
    resources :all_visits, only: [:index]
    resources :blocked_emails, only: [:index]
  end
end
