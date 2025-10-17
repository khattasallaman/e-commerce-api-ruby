Rails.application.routes.draw do

  namespace :api do
    namespace :v1 do
      # Authentication routes
      post "auth/signup", to: 'auth#signup'
      post "auth/login", to: 'auth#login'
      post "auth/logout", to: 'auth#logout'


      # Product and Category routes
      resources :categories
      resources :products

      # Cart routes
      get "cart", to: "carts#show"
      post "cart/add", to: "carts#add_item"
      put "cart/updates", to: "carts#update"
      delete "cart/remove", to: "carts#remove_item"
      delete "cart/clear", to: "carts#clear"


      # Order routes
      resources :orders, only: [:index, :show, :create, :update]
      put 'orders/:id/cancel', to: "orders#cancel"


      # Payment routes
      post "orders/:order_id/payments", to: "payments#create_payment"
      post "orders/:order_id/payments/confirm", to: "payments#confirm_payment"
    end
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
