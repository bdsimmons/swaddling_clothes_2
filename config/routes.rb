Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token

  root "dashboard#index"

  resources :clients do
    resources :children, shallow: true
    resources :visits, only: [ :new, :create ]
  end

  resources :visits, only: [ :show, :edit, :update, :destroy ] do
    resources :visit_items, only: [ :create, :update, :destroy ]
  end

  # Admin-only routes
  resources :categories
  resources :items
  resources :users
  resources :reports, only: [ :index ]

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  # PWA routes
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end
