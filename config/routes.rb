Rails.application.routes.draw do
  devise_for :users
  resources :budgets

  get "up" => "rails/health#show", as: :rails_health_check

  root "dashboards#show"
end
