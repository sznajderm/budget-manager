Rails.application.routes.draw do
  devise_for :users
  resources :categories
  resources :budgets do
    resources :transactions, except: [:index, :show]
    resources :imports, only: [:new, :create]
  end

  get "up" => "rails/health#show", as: :rails_health_check

  root "dashboards#show"
end
