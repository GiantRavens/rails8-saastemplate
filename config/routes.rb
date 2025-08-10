Rails.application.routes.draw do
  require "sidekiq/web"

  namespace :admin do
    resources :users do
      post :impersonate, on: :member
    end
    delete "/stop_impersonating", to: "impersonations#destroy", as: :stop_impersonating
    root to: "dashboard#show"
  end
  devise_for :users, controllers: {
    confirmations: "users/confirmations",
    passwords: "users/passwords",
    registrations: "users/registrations",
    unlocks: "users/unlocks"
  }, path_names: {
    sign_in: "signin",
    sign_out: "signout",
    sign_up: "signup",
    edit: "profile"
  }, path: ""

  # map pages directly
  get "welcome", to: "pages#welcome", as: :welcome
  get "about", to: "pages#about", as: :about
  get "theme", to: "pages#theme", as: :theme

  # media objects
  resources :media_objects, only: [ :index, :show, :create, :destroy ] do
    get :library, on: :collection
    post :rebuild_thumbnails, on: :collection
    post :use_as_avatar, on: :member
  end

  # fall through to root
  root "pages#home"

  # Sidekiq dashboard (app admins only)
  authenticate :user, ->(u) { u.is_appadmin? } do
    mount Sidekiq::Web => "/sidekiq"
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
