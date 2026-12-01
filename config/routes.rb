# frozen_string_literal: true

Rails.application.routes.draw do
  devise_for :users, controllers: { omniauth_callbacks: "users/omniauth_callbacks", passwords: "users/passwords" }
  get "privacy", to: "pages#privacy"
  get "terms", to: "pages#terms"
  get "up" => "rails/health#show", as: :rails_health_check
  namespace :users do
    resource :google_registration, only: %i[new create]
    resource :study_plan, only: %i[edit update]
  end
  resources :study_plans, only: %i[index show]
  resources :subjects, only: :show do
    resource :grade, only: :update, controller: "subject_grades"
    resource :progress, only: :update, controller: "subject_progresses"
  end
  root "home#index"
end
