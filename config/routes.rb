# config/routes.rb
Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      
      # Authentication routes
      post '/login', to: 'auth#login'
      post '/register', to: 'auth#register'
      post '/verify', to: 'auth#verify'
      post 'request_code', to: 'auth#request_code'
      post 'login_with_code', to: 'auth#login_with_code'
      get '/me', to: 'auth#me'
      
      # Skip authentication for public endpoints
      resources :products, only: [:index, :show]
      resources :categories, only: [:index]
      
      # Require authentication for cart and orders
      resources :cart_items, only: [:index, :create, :update, :destroy]
      resources :orders, only: [:index, :show, :create]
      
    end
  end
  
  root "application#index"
  get "/*path", to: "application#index", format: false
end
