Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Application routes
  get "dashboard", to: "dashboard#index"
  resources :income_sources, except: [:show]
  
  # Expense management
  get "expenses", to: "category_expenses#index"
  patch "expenses", to: "category_expenses#update"
  resources :expense_categories, except: [:show]
  
  # Asset management
  resources :assets, except: [:show], path: 'portfolio' do
    member do
      patch :update_field
    end
    collection do
      get 'category_defaults/:category_id', to: 'assets#category_defaults', as: :category_defaults
    end
  end
  resources :asset_categories, except: [:show], path: 'portfolio/categories'
  get "portfolio/allocation", to: "allocation#index"
  
  # Wealth development
  get "wealth-development", to: "wealth_development#index"
  
  # Liability management
  resources :liabilities, except: [:show]
  resources :liability_categories, except: [:show]
  
  # User settings
  get "settings", to: "settings#index"
  patch "settings", to: "settings#update"
  
  # Defines the root path route ("/")
  root "home#index"
end
