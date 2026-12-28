Rails.application.routes.draw do
  root "dashboard#index"
  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"
  patch "workspace", to: "sessions#workspace"
  resources :clients, only: [:index, :new, :create, :edit, :update]
  get "invoices/import", to: "invoices#import_form", as: :import_invoices
  post "invoices/import", to: "invoices#import_csv", as: :submit_import_invoices
  resources :invoices, only: [:index, :show, :new, :create] do
    resources :payments, only: [:create]
    post :cancel, on: :member
  end
  resources :reminders, only: [:index] do
    post :generate, on: :collection
  end
  resources :audit_events, only: [:index]
  get "up", to: "rails/health#show", as: :rails_health_check
end
